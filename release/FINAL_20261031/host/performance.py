"""Read-only LPF1 query (0x0B), collection and offline software A/B/A review.
No image/model upload, flash command, reset, or threshold change is performed.
"""
from pathlib import Path
import argparse,csv,hashlib,json,statistics,struct,sys,time
from datetime import datetime
from math import isfinite
from model_flash import Client,PacedSerial,WinSerial
STAGES=('read_crc','det_preprocess','det_network','post_crop_quality','id_network','embedding','match')
def decode(raw):
    if len(raw)!=80:raise ValueError('LPF1 requires exactly 80 bytes')
    w=struct.unpack('<20I',raw)
    if not any(w):return None
    if w[:3]!=(0x3146504c,1,80) or w[6]!=50000000 or w[3]&~7 or w[18] or w[19]:raise ValueError('Unknown performance ABI')
    if not w[3]&1:raise ValueError('Incomplete record')
    if w[5]>6 or bool(w[3]&2)!=(w[5]>=4):raise ValueError('Invalid result state/flags')
    stages=dict(zip(STAGES,w[8:15]));total=w[15]|w[16]<<32
    if sum(stages.values())>total:raise ValueError('Stage cycle sum exceeds total')
    return {'version':1,'frame_id':w[4],'generation':w[7],'state':w[5],'complete':True,'fault':bool(w[3]&2),'fused':bool(w[3]&4),'clock_hz':w[6],'cycles':{**stages,'ai_total':total,'return_transport':w[17]},'raw_hex':raw.hex()}
def percentile(values,p=.95):
    ordered=sorted(values);x=(len(ordered)-1)*p;i=int(x);j=min(i+1,len(ordered)-1)
    return ordered[i]+(ordered[j]-ordered[i])*(x-i)
def summary(records):
    if not records:raise ValueError('No complete samples')
    if len({r['fused'] for r in records})!=1:raise ValueError('Do not mix reference and fused paths')
    keys=list(records[0]['cycles'])
    return {'samples':len(records),'fault_samples':sum(r['fault'] for r in records),'states':{str(s):sum(r['state']==s for r in records) for s in sorted({r['state'] for r in records})},'fused':records[0]['fused'],'p95_method':'linear interpolation at (n-1)*0.95','timings_ms':{k:{'median':statistics.median(r['cycles'][k]*1000/r['clock_hz'] for r in records),'p95':percentile([r['cycles'][k]*1000/r['clock_hz'] for r in records])} for k in keys}}
def load(path):
    records=[];seen=set()
    for line in Path(path).read_text().splitlines():
        item=json.loads(line);record=decode(bytes.fromhex(item['raw_hex']))
        if record is None:continue
        key=(record['generation'],record['frame_id'])
        if key in seen:raise ValueError('Duplicate sample in raw file')
        seen.add(key);records.append(record)
    return records
PHASES=('baseline_before','candidate','baseline_after')
BUILD_ARTIFACTS=('model','firmware','ai_bit','video_bit')
BUILD_EVIDENCE=('firmware_build','sta_signoff','input_manifest')
VIDEO_FIELDS=('frame_id','capture_cycles','tx_cycles','wait_cycles','interval_cycles','flags')
ENV_FIELDS=('ai_board','video_board','power','lighting','camera','sampling')

def sha256(data):
    return hashlib.sha256(data).hexdigest()

def _issue(errors,code,**details):
    errors.append({'code':code,**details})

def _integer(value):
    if isinstance(value,bool):raise ValueError('Boolean is not a counter')
    if isinstance(value,int):return value
    if isinstance(value,str):return int(value,0)
    raise ValueError('Expected an integer')

def _hash(value):
    return isinstance(value,str) and len(value)==64 and all(c in '0123456789abcdef' for c in value)

def _text(value):
    return isinstance(value,str) and bool(value.strip())

def _exact_stats(values):
    ordered=sorted(values);n=len(ordered)
    i,remainder=divmod(19*(n-1),20);j=min(i+1,n-1)
    return {'median_x2':ordered[(n-1)//2]+ordered[n//2],
            'p95_x20':ordered[i]*(20-remainder)+ordered[j]*remainder}

def _timestamp(value):
    stamp=datetime.fromisoformat(value.replace('Z','+00:00'))
    if stamp.utcoffset() is None:raise ValueError('Timezone required')
    return stamp

def inspect_build(path,data=None):
    """Follow actual compiler -> frozen TD inputs -> STA bit evidence."""
    path=Path(path).resolve();errors=[]
    report={'errors':errors,'artifact_hashes':{},'artifact_paths':{}}
    try:
        blob=path.read_bytes() if data is None else data
        build=json.loads(blob)
        if not isinstance(build,dict):raise ValueError('Build manifest must be an object')
        report['manifest_sha256']=sha256(blob)
    except (OSError,ValueError,TypeError) as exc:
        _issue(errors,'build_manifest_unreadable',detail=str(exc));return report
    report['binding']=build
    if build.get('schema')!='l09.performance.build.v1':_issue(errors,'build_manifest_schema')
    if build.get('software_type') not in ('reference','software_candidate') or not _text(build.get('software_label')):
        _issue(errors,'build_software_identity')
    specs=build.get('artifacts',{});contents={}
    if not isinstance(specs,dict):specs={}
    for name in (*BUILD_ARTIFACTS,*BUILD_EVIDENCE):
        spec=specs.get(name)
        if not isinstance(spec,dict) or not _text(spec.get('path')) or not _hash(spec.get('sha256')):
            _issue(errors,'build_artifact_binding_missing',artifact=name);continue
        target=(path.parent/spec['path']).resolve()
        report['artifact_paths'][name]=str(target)
        if name=='firmware' and target.suffix.lower()!='.hex':_issue(errors,'build_firmware_must_be_hex')
        try:content=target.read_bytes()
        except OSError as exc:
            _issue(errors,'build_artifact_unreadable',artifact=name,detail=str(exc));continue
        report['artifact_hashes'][name]=sha256(content);contents[name]=content
        if sha256(content)!=spec['sha256']:_issue(errors,'build_artifact_hash_mismatch',artifact=name)
    parsed={}
    for name in BUILD_EVIDENCE:
        if name not in contents:continue
        try:
            parsed[name]=json.loads(contents[name])
            if not isinstance(parsed[name],dict):raise ValueError('Evidence must be an object')
        except (ValueError,TypeError) as exc:
            parsed.pop(name,None);_issue(errors,'build_evidence_invalid',artifact=name,detail=str(exc))
    if set(parsed)!=set(BUILD_EVIDENCE):return report
    compiler=parsed['firmware_build'];sta=parsed['sta_signoff'];inputs=parsed['input_manifest']
    hashes=report['artifact_hashes'];paths=report['artifact_paths']
    fused=compiler.get('fused_preprocess')
    if type(fused) is not bool:_issue(errors,'build_fused_flag_invalid')
    else:report['fused_preprocess']=fused
    if not _hash(compiler.get('firmware_hex_sha256')) or compiler['firmware_hex_sha256']!=hashes.get('firmware'):
        _issue(errors,'build_firmware_mismatch')
    if sta.get('passed') is not True:_issue(errors,'build_sta_not_passed')
    if not _hash(sta.get('bit_sha256')) or sta['bit_sha256']!=hashes.get('ai_bit'):_issue(errors,'build_bit_mismatch')
    if Path(paths['sta_signoff']).parent!=Path(paths['input_manifest']).parent:
        _issue(errors,'build_sta_input_directory_mismatch')
    if not _text(sta.get('bit')):_issue(errors,'build_sta_bit_path_missing')
    else:
        bit=(Path(paths['sta_signoff']).parent/sta['bit']).resolve()
        try:
            if sha256(bit.read_bytes())!=hashes.get('ai_bit'):_issue(errors,'build_sta_bit_file_mismatch')
        except OSError as exc:_issue(errors,'build_sta_bit_unreadable',detail=str(exc))
    sources=inputs.get('sources',{})
    if not isinstance(sources,dict):sources={}
    for key,artifact in (('build/core/firmware.hex','firmware'),('build/core/build.json','firmware_build')):
        if not _hash(sources.get(key)) or sources[key]!=hashes.get(artifact):
            _issue(errors,'build_frozen_input_mismatch',source=key)
        frozen=Path(paths['input_manifest']).parent/'inputs'/key
        try:
            if sha256(frozen.read_bytes())!=hashes.get(artifact):_issue(errors,'build_frozen_file_mismatch',source=key)
        except OSError as exc:_issue(errors,'build_frozen_file_unreadable',source=key,detail=str(exc))
    capacity=inputs.get('cnn_capacity',{})
    if not isinstance(capacity,dict) or capacity.get('model_sha256')!=hashes.get('model'):
        _issue(errors,'build_model_mismatch')
    report['valid']=not errors
    return report

def make_build_manifest(path,software_type,software_label,artifacts):
    sealed={'schema':'l09.performance.build.v1','software_type':software_type,
            'software_label':software_label,'artifacts':{}}
    for name,target in artifacts.items():
        target=Path(target).resolve()
        sealed['artifacts'][name]={'path':str(target),'sha256':sha256(target.read_bytes())}
    data=(json.dumps(sealed,indent=2)+'\n').encode()
    report=inspect_build(path,data)
    result={'status':'notqualified','qualified':False,'build':report}
    if report['errors']:return result
    with Path(path).open('x',encoding='utf-8') as stream:stream.write(data.decode())
    result.update(status='sealed',build_manifest={'path':str(Path(path).resolve()),'sha256':sha256(data)})
    return result

def inspect_run(path):
    """Verify a sealed external run manifest. Invalid evidence stays in the report."""
    path=Path(path).resolve()
    report={'manifest':str(path),'errors':[],'artifact_hashes':{},'observations':{}}
    errors=report['errors']
    try:
        blob=path.read_bytes();manifest=json.loads(blob)
        report['manifest_sha256']=sha256(blob)
        if not isinstance(manifest,dict):raise ValueError('Manifest must be an object')
    except (OSError,ValueError,TypeError) as exc:
        _issue(errors,'manifest_unreadable',detail=str(exc));return report
    report['binding']=manifest
    if manifest.get('schema')!='l09.performance.run.v1':_issue(errors,'manifest_schema')
    for field in ('run_id','optimized_stage','software_label'):
        if not _text(manifest.get(field)):_issue(errors,'manifest_field',field=field)
    if manifest.get('optimized_stage') not in STAGES:_issue(errors,'optimized_stage')
    phase=manifest.get('phase');kind=manifest.get('software_type')
    report.update(run_id=manifest.get('run_id'),phase=phase,software_type=kind)
    if phase not in PHASES:_issue(errors,'phase')
    if kind not in ('reference','software_candidate'):_issue(errors,'software_type')
    if (phase=='candidate')!=(kind=='software_candidate'):_issue(errors,'phase_software_type')
    scenario=manifest.get('scenario',{})
    if not isinstance(scenario,dict):scenario={}
    if not all(_text(scenario.get(k)) for k in ('name','identity')) or not _hash(scenario.get('fixture_sha256')):
        _issue(errors,'scenario_binding')
    expected=scenario.get('expected_state')
    if type(expected) is not int or expected not in range(4):_issue(errors,'expected_state')
    environment=manifest.get('environment',{})
    if not isinstance(environment,dict) or not all(_text(environment.get(k)) for k in ENV_FIELDS):
        _issue(errors,'environment_binding')
    try:
        if _timestamp(manifest['ended_at'])<=_timestamp(manifest['started_at']):raise ValueError('Run ended before it started')
    except (KeyError,ValueError,TypeError,AttributeError) as exc:
        _issue(errors,'run_time',detail=str(exc))
    if type(manifest.get('warmup')) is not int or manifest['warmup']!=5:_issue(errors,'warmup_must_be_five')
    events=manifest.get('run_events',{})
    if not isinstance(events,dict):events={}
    for name in ('resets','scene_changes','link_errors','retries'):
        count=events.get(name)
        if type(count) is not int or count<0:_issue(errors,'event_count_missing',event=name)
        elif count:_issue(errors,'run_event',event=name,count=count)
    artifacts=manifest.get('artifacts',{})
    if not isinstance(artifacts,dict):artifacts={}
    contents={};paths={}
    for name in (*BUILD_ARTIFACTS,'build_manifest','raw','video_csv'):
        spec=artifacts.get(name)
        if not isinstance(spec,dict) or not _text(spec.get('path')) or not _hash(spec.get('sha256')):
            _issue(errors,'artifact_binding_missing',artifact=name);continue
        artifact_path=(path.parent/spec['path']).resolve();paths[name]=str(artifact_path)
        try:data=artifact_path.read_bytes()
        except OSError as exc:
            _issue(errors,'artifact_unreadable',artifact=name,detail=str(exc));continue
        actual=sha256(data);report['artifact_hashes'][name]=actual
        if actual!=spec['sha256']:_issue(errors,'artifact_hash_mismatch',artifact=name)
        contents[name]=data
    report['artifact_paths']=paths
    expected_fused=None
    if 'build_manifest' in contents:
        build=inspect_build(paths['build_manifest'],contents['build_manifest'])
        report['build']=build;errors.extend(build['errors'])
        expected_fused=build.get('fused_preprocess')
        for field in ('software_type','software_label'):
            if build.get('binding',{}).get(field)!=manifest.get(field):_issue(errors,'run_build_identity_mismatch',field=field)
        for name in BUILD_ARTIFACTS:
            if name not in build['artifact_hashes'] or build['artifact_hashes'][name]!=report['artifact_hashes'].get(name):
                _issue(errors,'run_build_artifact_mismatch',artifact=name)
    records=[];by_frame={};seen={};previous=None;empty=duplicates=invalid=0
    if 'raw' in contents:
        try:lines=contents['raw'].decode('utf-8-sig').splitlines()
        except UnicodeError as exc:
            _issue(errors,'raw_encoding',detail=str(exc));lines=[]
        for line_no,line in enumerate(lines,1):
            try:
                item=json.loads(line)
                if not isinstance(item,dict):raise ValueError('Observation must be an object')
                record=decode(bytes.fromhex(item['raw_hex']))
            except (ValueError,TypeError,KeyError) as exc:
                invalid+=1;_issue(errors,'raw_record_invalid',line=line_no,detail=str(exc));continue
            for field,value in (('run_id',manifest.get('run_id')),('scenario',scenario.get('name')),('identity',scenario.get('identity'))):
                if item.get(field)!=value:_issue(errors,'raw_context_mismatch',line=line_no,field=field)
            if record is None:
                empty+=1
                if previous is not None:_issue(errors,'reset_suspected_empty',line=line_no)
                continue
            key=(record['generation'],record['frame_id'])
            if expected_fused is not None and record['fused']!=expected_fused:
                _issue(errors,'lpf_build_fused_mismatch',line=line_no)
            if key in seen:
                duplicates+=1
                if record['raw_hex']!=seen[key]:_issue(errors,'duplicate_conflict',line=line_no)
                elif previous!=key:_issue(errors,'reset_or_reordered_replay',line=line_no)
                continue
            seen[key]=record['raw_hex']
            if record['generation']==0:_issue(errors,'zero_generation',line=line_no)
            if previous is not None:
                if key[0]!=previous[0]+1:_issue(errors,'generation_discontinuity',line=line_no,previous=previous[0],current=key[0])
                if key[1]<=previous[1]:_issue(errors,'frame_counter_reset_or_wrap',line=line_no)
            previous=key
            role='warmup' if len(records)<5 else 'sample'
            if item.get('sample_role')!=role:_issue(errors,'sample_role_mismatch',line=line_no,expected=role)
            if record['state']!=expected:_issue(errors,'state_mismatch',line=line_no,state=record['state'],expected=expected)
            if record['fault']:_issue(errors,'ai_fault',line=line_no,state=record['state'])
            if record['frame_id'] in by_frame:_issue(errors,'ambiguous_frame_id',line=line_no)
            by_frame[record['frame_id']]=record;records.append(record)
    measured=records[5:]
    report['observations']={'unique':len(records),'warmup':min(5,len(records)),'samples':len(measured),'duplicates':duplicates,'empty':empty,'invalid':invalid}
    report['measured_frame_ids']=[r['frame_id'] for r in measured]
    if len(records)<5:_issue(errors,'warmup_missing',found=len(records))
    if len(measured)<30:_issue(errors,'insufficient_samples',found=len(measured),required=30)
    if len({r['state'] for r in records})>1:_issue(errors,'mixed_states')
    if len({r['fused'] for r in records})>1:_issue(errors,'mixed_implementation_flags')
    stage=manifest.get('optimized_stage')
    if stage in STAGES and any(r['cycles'][stage]==0 or r['cycles']['ai_total']==0 for r in measured):
        _issue(errors,'unmeasured_optimized_stage')
    if measured:
        try:
            report['ai']=summary(measured)
            report['ai']['statistics_cycles']={k:_exact_stats([r['cycles'][k] for r in measured]) for k in measured[0]['cycles']}
        except ValueError as exc:_issue(errors,'ai_summary',detail=str(exc))
    video={};video_rows=0
    if 'video_csv' in contents:
        try:
            reader=csv.DictReader(contents['video_csv'].decode('utf-8-sig').splitlines(),strict=True)
            if not reader.fieldnames or not set(VIDEO_FIELDS)<=set(reader.fieldnames) or len(set(reader.fieldnames))!=len(reader.fieldnames):raise ValueError('Missing or duplicate video columns')
            for row_no,row in enumerate(reader,2):
                video_rows+=1
                try:
                    values={k:_integer(row[k]) for k in VIDEO_FIELDS}
                    if any(v<0 or v>0xffffffff for v in values.values()):raise ValueError('Video uint32 out of range')
                except (ValueError,TypeError,KeyError) as exc:
                    _issue(errors,'video_record_invalid',row=row_no,detail=str(exc));continue
                fid=values['frame_id'];flags=values['flags']
                if fid in video:_issue(errors,'duplicate_video_frame',row=row_no,frame_id=fid)
                video[fid]=values
                if fid not in by_frame:_issue(errors,'video_frame_unlinked',row=row_no,frame_id=fid)
                for field,value in (('run_id',manifest.get('run_id')),('scenario',scenario.get('name')),('identity',scenario.get('identity'))):
                    if field in row and row[field]!=value:_issue(errors,'video_context_mismatch',row=row_no,field=field)
                if 'state' in row:
                    try:
                        if _integer(row['state'])!=expected:_issue(errors,'video_state_mismatch',row=row_no)
                    except (ValueError,TypeError):_issue(errors,'video_state_invalid',row=row_no)
                if flags&~7 or not flags&1:_issue(errors,'video_incomplete_or_unknown_flags',row=row_no,flags=flags)
                if flags&4:_issue(errors,'video_retry',row=row_no)
                if any(values[k]==0xffffffff for k in VIDEO_FIELDS[1:-1]):_issue(errors,'video_counter_saturated',row=row_no)
                if fid in report['measured_frame_ids'] and (not flags&2 or values['interval_cycles']==0):
                    _issue(errors,'video_interval_invalid',row=row_no)
        except (UnicodeError,ValueError,csv.Error,TypeError) as exc:
            _issue(errors,'video_invalid',detail=str(exc))
    linked=[video[r['frame_id']] for r in measured if r['frame_id'] in video]
    missing=[r['frame_id'] for r in measured if r['frame_id'] not in video]
    report['video']={'rows':video_rows,'linked_samples':len(linked),'missing_frame_ids':missing}
    if missing:_issue(errors,'video_frames_missing',frame_ids=missing)
    if linked:
        report['video']['timings_ms']={k:{'median':statistics.median(r[k+'_cycles']/50000 for r in linked),'p95':percentile([r[k+'_cycles']/50000 for r in linked])} for k in ('capture','tx','wait','interval')}
        report['video']['statistics_cycles']={k:_exact_stats([r[k+'_cycles'] for r in linked]) for k in ('capture','tx','wait','interval')}
    report['valid']=not errors
    return report

def _bindings(runs,errors):
    bindings=[r.get('binding',{}) for r in runs]
    for field in ('scenario','environment','optimized_stage'):
        if any(b.get(field)!=bindings[0].get(field) for b in bindings[1:]):_issue(errors,'runs_binding_mismatch',field=field)
    for artifact in ('model','video_bit'):
        hashes=[r['artifact_hashes'].get(artifact) for r in runs]
        if None in hashes or len(set(hashes))!=1:_issue(errors,'build_mismatch',artifact=artifact)
    ids=[b.get('run_id') for b in bindings]
    if any(not _text(x) for x in ids) or len(set(x for x in ids if isinstance(x,str)))!=len(ids):_issue(errors,'run_ids_not_unique')
    try:
        if any(_timestamp(a['ended_at'])>_timestamp(b['started_at']) for a,b in zip(bindings,bindings[1:])):
            _issue(errors,'run_order_or_overlap')
    except (ValueError,TypeError,KeyError,AttributeError):_issue(errors,'run_order_unverifiable')
    for artifact in ('raw','video_csv'):
        hashes=[r['artifact_hashes'].get(artifact) for r in runs]
        if len({h for h in hashes if h is not None})!=len(hashes):_issue(errors,'reused_run_artifact',artifact=artifact)

def compare_software(reference,candidate,reference_raw=None,candidate_raw=None):
    runs=[inspect_run(reference),inspect_run(candidate)];errors=[]
    _bindings(runs,errors)
    for run,phase,raw in zip(runs,PHASES[:2],(reference_raw,candidate_raw)):
        if run.get('phase')!=phase:_issue(errors,'phase_order',expected=phase)
        if raw is not None and str(Path(raw).resolve())!=run.get('artifact_paths',{}).get('raw'):_issue(errors,'cli_raw_binding_mismatch',phase=phase)
    result={'status':'comparison_only','qualified':False,'scope':'scenario_performance_only','runs':runs,'errors':errors,'note':'A/B/A is required for qualification; fused is diagnostic, not software identity.'}
    if errors or any(r['errors'] for r in runs):result['status']='notqualified'
    if all('ai' in r for r in runs):
        stage=runs[0].get('binding',{}).get('optimized_stage')
        keys=[k for k in (stage,'ai_total') if isinstance(k,str) and k in runs[0]['ai']['timings_ms']]
        result['median_change_ms']={k:runs[0]['ai']['timings_ms'][k]['median']-runs[1]['ai']['timings_ms'][k]['median'] for k in keys}
        if all('timings_ms' in r['video'] for r in runs):
            result['median_change_ms']['video_upd']=runs[0]['video']['timings_ms']['interval']['median']-runs[1]['video']['timings_ms']['interval']['median']
    return result

def qualify_aba(before,candidate,after):
    runs=[inspect_run(p) for p in (before,candidate,after)];errors=[]
    _bindings(runs,errors)
    for run,phase in zip(runs,PHASES):
        if run.get('phase')!=phase:_issue(errors,'phase_order',expected=phase)
    for artifact in ('firmware','ai_bit'):
        if runs[0]['artifact_hashes'].get(artifact)!=runs[2]['artifact_hashes'].get(artifact):
            _issue(errors,'baseline_build_changed',artifact=artifact)
    if runs[0].get('binding',{}).get('software_label')!=runs[2].get('binding',{}).get('software_label'):
        _issue(errors,'baseline_software_label_changed')
    if runs[0]['artifact_hashes'].get('firmware')==runs[1]['artifact_hashes'].get('firmware'):
        _issue(errors,'candidate_firmware_unchanged')
    if runs[0]['artifact_hashes'].get('ai_bit')==runs[1]['artifact_hashes'].get('ai_bit'):
        _issue(errors,'candidate_ai_bit_unchanged')
    result={'status':'notqualified','qualified':False,'scope':'scenario_performance_only','runs':runs,'errors':errors,'gates':{},'accuracy_qualification':False}
    if errors or any(r['errors'] for r in runs):return result
    stage=runs[0]['binding']['optimized_stage']
    for name in (stage,'ai_total','video_upd'):
        values=[r['video']['timings_ms']['interval'] if name=='video_upd' else r['ai']['timings_ms'][name] for r in runs]
        a,b,c=values
        exact=[r['video']['statistics_cycles']['interval'] if name=='video_upd' else r['ai']['statistics_cycles'][name] for r in runs]
        x,y,z=exact;variation=abs(x['median_x2']-z['median_x2'])
        gains=[x['median_x2']-y['median_x2'],z['median_x2']-y['median_x2']]
        median_pass=all(gain>variation for gain in gains)
        limit=max(x['p95_x20'],z['p95_x20']);p95_pass=y['p95_x20']<=limit
        result['gates'][name]={'baseline_before':a,'candidate':b,'baseline_after':c,'baseline_variation_ms':variation/100000,'improvement_vs_each_baseline_ms':[v/100000 for v in gains],'median_pass':median_pass,'p95_limit_ms':limit/1000000,'p95_pass':p95_pass,'pass':median_pass and p95_pass}
    result['qualified']=all(g['pass'] for g in result['gates'].values())
    result['status']='qualified' if result['qualified'] else 'notqualified'
    return result

def collect_records(client,stream,samples,warmup,deadline,context=None):
    seen=set();collected=[];warm=0;observations=duplicates=empty=0
    end=time.monotonic()+deadline
    while len(collected)<samples:
        if time.monotonic()>end:raise TimeoutError('Collection incomplete; partial JSONL retained')
        raw=client.transact(0x0b,timeout=45)
        observations+=1
        # Audit mode saves every response before parsing, including zeros/bad ABI.
        envelope={'raw_hex':raw.hex(),**(context or {})}
        try:r=decode(raw)
        except ValueError:
            if context:stream.write(json.dumps(envelope)+'\n');stream.flush()
            raise
        if r is None:
            empty+=1;envelope['sample_role']='empty'
        else:
            key=(r['generation'],r['frame_id'])
            if key in seen:duplicates+=1;envelope['sample_role']='duplicate'
            else:
                seen.add(key)
                if warm<warmup:warm+=1;envelope['sample_role']='warmup'
                else:
                    collected.append(r);envelope['sample_role']='sample'
                    print(f"{len(collected)}/{samples} frame={r['frame_id']} state={r['state']}",file=sys.stderr,flush=True)
        if context:stream.write(json.dumps(envelope)+'\n');stream.flush()
        elif r is not None and envelope['sample_role']=='sample':stream.write(json.dumps(r)+'\n');stream.flush()
        time.sleep(.2)
    result=summary(collected)
    result['collection']={'observations':observations,'duplicates':duplicates,'empty':empty,'warmup':warm,'audit_raw':bool(context)}
    return result

def main(argv=None):
    p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest='command',required=True)
    q=sub.add_parser('query');q.add_argument('--port',required=True)
    q=sub.add_parser('collect');q.add_argument('--port',required=True);q.add_argument('--out',type=Path,required=True);q.add_argument('--samples',type=int,default=30);q.add_argument('--warmup',type=int,default=5);q.add_argument('--deadline',type=float,default=1200)
    q.add_argument('--run-id');q.add_argument('--scenario');q.add_argument('--identity')
    q=sub.add_parser('summarize');q.add_argument('raw',type=Path)
    q=sub.add_parser('compare');q.add_argument('reference',type=Path);q.add_argument('candidate',type=Path)
    q.add_argument('--kind',choices=('legacy_fused','software'),default='legacy_fused');q.add_argument('--reference-manifest',type=Path);q.add_argument('--candidate-manifest',type=Path)
    q=sub.add_parser('aba');q.add_argument('before',type=Path);q.add_argument('candidate',type=Path);q.add_argument('after',type=Path);q.add_argument('--out',type=Path)
    q=sub.add_parser('make-build-manifest');q.add_argument('--software-type',choices=('reference','software_candidate'),required=True);q.add_argument('--software-label',required=True)
    for name in (*BUILD_ARTIFACTS,*BUILD_EVIDENCE):q.add_argument('--'+name.replace('_','-'),required=True,type=Path)
    q.add_argument('--out',required=True,type=Path)
    q=sub.add_parser('video');q.add_argument('csv',type=Path,help='frame_id,capture_cycles,tx_cycles,wait_cycles,interval_cycles,flags; decimal or 0x-prefixed hex, 50MHz')
    a=p.parse_args(argv)
    if a.command=='make-build-manifest':
        result=make_build_manifest(a.out,a.software_type,a.software_label,{name:getattr(a,name) for name in (*BUILD_ARTIFACTS,*BUILD_EVIDENCE)})
    elif a.command=='aba':
        result=qualify_aba(a.before,a.candidate,a.after)
        if a.out:a.out.write_text(json.dumps(result,indent=2)+'\n',encoding='utf-8')
    elif a.command=='compare' and a.kind=='software':
        if not a.reference_manifest or not a.candidate_manifest:p.error('Software comparison requires both manifests')
        result=compare_software(a.reference_manifest,a.candidate_manifest,a.reference,a.candidate)
    elif a.command=='compare' and (a.reference_manifest or a.candidate_manifest):
        p.error('Use --kind software with manifests')
    elif a.command=='video':
        import csv
        rows=list(csv.DictReader(a.csv.open(newline='')));clean=[r for r in rows if int(r['flags'],0)&3==3 and not int(r['flags'],0)&4];keys=('capture','tx','wait','interval')
        if not clean:raise ValueError('No complete, interval-valid, retry-free video samples')
        if len({int(r['frame_id'],0) for r in clean})!=len(clean):raise ValueError('Duplicate video frame')
        result={'samples':len(clean),'excluded':len(rows)-len(clean),'excluded_rows':[{'row':i+2,'frame_id':r.get('frame_id'),'flags':r.get('flags')} for i,r in enumerate(rows) if r not in clean],'qualification':False,'clock_hz':50000000,'capture_definition':'snapshot release to next frame buffer ready; not exposure','units':'ms','timings':{k:{'median':statistics.median(int(r[k+'_cycles'],0)/50000 for r in clean),'p95':percentile([int(r[k+'_cycles'],0)/50000 for r in clean])} for k in keys}}
    elif a.command=='summarize':result=summary(load(a.raw))
    elif a.command=='compare':
        x,y=load(a.reference),load(a.candidate)
        if any(r['fused'] for r in x) or not all(r['fused'] for r in y):raise ValueError('Expected reference then fused records')
        if len(x)<30 or len(y)<30 or any(r['fault'] for r in x+y):raise ValueError('Need at least 30 non-fault samples per matched scenario')
        if {r['state'] for r in x}!={r['state'] for r in y}:raise ValueError('Scenario result states differ')
        sx,sy=summary(x),summary(y);result={'reference':sx,'candidate':sy,'automatic_qualification':False,'note':'Confirm identical fixture/model/build/hardware, prewarm, and non-timing equality; no speed gate is inferred from noisy timings alone.'}
    else:
        context=None
        if a.command=='collect':
            if a.samples<1 or a.warmup<0 or not isfinite(a.deadline) or a.deadline<=0:p.error('Invalid collection counts/deadline')
            metadata=(a.run_id,a.scenario,a.identity)
            if any(x is not None for x in metadata):
                if not all(_text(x) for x in metadata):p.error('--run-id, --scenario and --identity must be supplied together')
                if a.warmup!=5 or a.samples<30:p.error('Audited collection requires warmup=5 and samples>=30')
                context=dict(zip(('run_id','scenario','identity'),metadata))
        serial=PacedSerial(WinSerial(a.port));client=Client(serial)
        try:
            if a.command=='query':result=decode(client.transact(0x0b,timeout=45))
            else:
                with a.out.open('x',encoding='utf-8') as stream:
                    result=collect_records(client,stream,a.samples,a.warmup,a.deadline,context)
        finally:serial.close()
    print(json.dumps(result,indent=2))
    return 2 if isinstance(result,dict) and result.get('status')=='notqualified' else 0
if __name__=='__main__':raise SystemExit(main())
