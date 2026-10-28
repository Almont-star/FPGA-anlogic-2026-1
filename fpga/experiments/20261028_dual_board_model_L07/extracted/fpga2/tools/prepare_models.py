#!/usr/bin/env python3
"""Run on Linux, offline CPU only; writes only within this new B-board tree."""
from __future__ import annotations
import argparse
import csv
import json
import math
import struct
import subprocess
import sys
from pathlib import Path
from collections import Counter
import numpy as np
from PIL import Image,ImageOps
from model_pack import compile_net,Native,verify_integer,pack_bundle,identity_scores,measures,sha
from bundle import ABI
from image_io import prepare_image

ROOT=Path(__file__).resolve().parents[1]
RUN='exp7_aug_noise/20261021_160502_e9dd71f1'
EXPECTED={'identity':'e162882816d29f5e758639e75b23c2546bd4f5cd7f46e01c3abef2788af435b8',
          'detector':'1fd704ff6cf85aeb5806d7cc5ad53246e0601346aeb12d02a0fbe99ac745ae65'}
def rgb(path,size):
    with Image.open(path) as im:
        im=ImageOps.exif_transpose(im).convert('RGB');w,h=im.size;s=min(w,h);x=(w-s)//2;y=(h-s)//2
        return np.asarray(im.crop((x,y,x+s,y+s)).resize((size,size),Image.Resampling.BILINEAR))
def record_frame(r,size=384):
    p=r.get('frame') or r.get('path') or r.get('image')
    if not p:raise ValueError('record has no decoded image: '+str(r)[:500])
    if size!=384:raise ValueError('full-frame transport is fixed at 384')
    return np.asarray(prepare_image(p)[1])
def search(frame):
    x=frame.astype(np.uint16)
    return ((x[0::2,0::2]+x[0::2,1::2]+x[1::2,0::2]+x[1::2,1::2]+2)//4).astype(np.uint8)
def select(records,split,limit):
    out=[r for r in records if r['split']==split]
    # Interleave positive/negative groups before an explicitly recorded limit.
    a=[r for r in out if r.get('has_face',r.get('authorized',False))];b=[r for r in out if r not in a]
    out=[]
    for i in range(max(len(a),len(b))):
        if i<len(a):out.append(a[i])
        if i<len(b):out.append(b[i])
    return out[:limit] if limit else out
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--server-root',type=Path,default=Path('/mnt/mydrive/users/wangyao/fpga'))
    ap.add_argument('--calibration-limit',type=int,default=64);ap.add_argument('--presence-eval-limit',type=int,default=180)
    ap.add_argument('--skip-full-cascade',action='store_true',help='Explicit smoke-only option; never deployment acceptance')
    args=ap.parse_args();out=ROOT/'models/deploy/exp7_int8_v1';out.mkdir(parents=True,exist_ok=True)
    report=ROOT/'evidence/integer';report.mkdir(parents=True,exist_ok=True)
    paths={'identity':args.server_root/'experiments'/RUN/'export/identity_fp32.onnx',
           'detector':args.server_root/'experiments_detector'/RUN/'export/mfn_detid_detection_warmstart_fp32.onnx'}
    before={k:sha(p) for k,p in paths.items()}
    if before!=EXPECTED:raise ValueError('Model hashes changed; refusing to silently deploy another run: '+str(before))
    idmanifest=json.loads((args.server_root/'datasets/identity_protocol/ceb315f0025f9f78/manifest.json').read_text())
    detmanifest=json.loads((args.server_root/'datasets/face_presence/937b22433b0c4fc8/manifest.json').read_text())
    ir=idmanifest['records'];dr=detmanifest['records'];policy=json.loads((ROOT/'config/alert_policy.json').read_text())
    idcal=[r for r in ir if r['split']=='calibration' and r.get('face') and r['evaluation_state']=='ok'][:args.calibration_limit]
    detcal=select(dr,'calibration',args.calibration_limit)
    print('CALIBRATION',len(detcal),len(idcal),flush=True)
    for name,rows in [('detector',detcal),('identity',idcal)]:
        p=out/(name+'.qnet');meta=out/(name+'_network.json')
        # Reuse only complete export with the same source AND calibration limit.
        if p.exists() and meta.exists():
            m=json.loads(meta.read_text())
            if m['source_sha256']==before[name] and m.get('requested_calibration_limit')==args.calibration_limit and m.get('calibration_preprocessing')=='letterbox384_box192_v2':
                print('REUSE',name,flush=True);continue
        print('COMPILE',name,flush=True)
        images=[search(record_frame(r)) for r in rows] if name=='detector' else [rgb(r['face'],112) for r in rows]
        blob,m,_=compile_net(paths[name],images,detector=name=='detector');m['requested_calibration_limit']=args.calibration_limit;m['calibration_preprocessing']='letterbox384_box192_v2'
        p.write_bytes(blob);meta.write_text(json.dumps(m,indent=2)+'\n')
    build=ROOT/'build';build.mkdir(exist_ok=True);lib=build/'libbface.so'
    subprocess.run(['gcc','-std=c11','-O3','-fPIC','-shared','-fno-strict-aliasing','-I'+str(ROOT/'firmware'),str(ROOT/'firmware/kernels.c'),str(ROOT/'firmware/pipeline.c'),'-o',str(lib)],check=True)
    native=Native(lib);det=(out/'detector.qnet').read_bytes();identity=(out/'identity.qnet').read_bytes()
    for name,blob,probe in [('detector',det,search(record_frame(detcal[0]))),('identity',identity,rgb(idcal[0]['face'],112))]:
        print('VERIFY_INTEGER',name,flush=True);meta=json.loads((out/(name+'_network.json')).read_text())
        result=verify_integer(native,blob,meta,probe);(report/(name+'_layer_parity.json')).write_text(json.dumps(result,indent=2)+'\n')
    # Recompute all gallery vectors with the final integer identity network.
    source_meta=json.loads(paths['identity'].with_name('model_metadata.json').read_text());gallery=[];gallery_sources=[]
    for name,identity_id in policy['identity_ids'].items():
        rows=[r for r in ir if r['identity']==name and r['split']=='enroll' and r['evaluation_state']=='ok']
        preferred=source_meta['gallery_sources']
        rows=sorted(rows,key=lambda r:(preferred.index(r['source']) if r['source'] in preferred else 999,r['source']))[:3]
        if len(rows)<1:raise ValueError('no eligible enrollment for '+name)
        for r in rows:
            vec,_=native.infer(identity,rgb(r['face'],112));gallery.append((identity_id,vec));gallery_sources.append({'identity':name,'source':r['source']})
    calibration=[]
    for r in ir:
        if r['split']!='calibration' or r['evaluation_state']!='ok':continue
        v,_=native.infer(identity,rgb(r['face'],112));who,s,margin=identity_scores(v,gallery)
        truth=policy['identity_ids'].get(r['identity'],0);calibration.append((truth,who,s,margin))
    if not any(x[0]==0 for x in calibration) or not any(x[0]!=0 for x in calibration):raise ValueError('threshold calibration needs known AND unknown')
    candidates=sorted({max(-32767,min(32767,x[2]+1)) for x in calibration}|{32767})
    best=None
    for tau in candidates:
        false=sum(t==0 and s>=tau for t,w,s,m in calibration)
        wrong=sum(t!=0 and w!=t and s>=tau for t,w,s,m in calibration)
        correct=sum(t!=0 and w==t and s>=tau for t,w,s,m in calibration)
        key=(-false,-wrong,correct,-tau)
        if best is None or key>best[0]:best=(key,tau)
    tau=best[1];bundle=pack_bundle(det,identity,gallery,policy,tau,0)
    native.lib.bf_validate.argtypes=[__import__('ctypes').c_void_p,__import__('ctypes').c_uint32]
    buf=__import__('ctypes').create_string_buffer(bundle)
    if native.lib.bf_validate(buf,len(bundle)):raise ValueError('bundle C validation failed')
    (out/'model.bfb').write_bytes(bundle)
    metrics=[];details=[]
    def metric(task,truth,pred,classes):
        row={'task':task,'samples':len(truth),**measures(truth,pred,classes)};metrics.append(row);print('METRICS',json.dumps(row),flush=True)
    vr=[r for r in ir if r['split']=='validation' and r['evaluation_state']=='ok'];truth=[];pred=[]
    for r in vr:
        v,_=native.infer(identity,rgb(r['face'],112));who,s,m=identity_scores(v,gallery);truth.append(policy['identity_ids'].get(r['identity'],0));pred.append(who if s>=tau else 0)
    metric('identity_aligned_INT8',truth,pred,[0,1,2,3])
    from collections import Counter
    if not args.skip_full_cascade:
        truth=[];pred=[]
        for i,r in enumerate(vr):
            words,code=native.pipeline(bundle,record_frame(r));truth.append(policy['identity_ids'].get(r['identity'],0));pred.append(words[3] if words[1]==1 else 0 if words[1]==2 else -1)
            details.append({'source':r['source'],'truth':truth[-1],'state':words[1],'identity':words[3],'warning':words[2],'face_score_q15':words[4],'quality_flags':words[25],'error':code})
            if i%10==0:print('CASCADE',i,len(vr),flush=True)
        metric('full_cascade_INT8_all_attempts',truth,pred,[0,1,2,3])
    truth=[];pred=[];presence=select(dr,'validation',args.presence_eval_limit)
    for i,r in enumerate(presence):
        words,code=native.pipeline(bundle,record_frame(r));truth.append(int(r['has_face']));pred.append(int(words[1]!=0) if words[1]!=4 else -1)
        if i%30==0:print('PRESENCE',i,len(presence),flush=True)
    # Presence measures are positive-face measures, not macro with the empty class.
    metric('face_presence_INT8_subset' if args.presence_eval_limit else 'face_presence_INT8_full',truth,pred,[1])
    with (report/'evaluation.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=['task','samples','precision','recall','specificity','accuracy','f1']);writer.writeheader();writer.writerows(metrics)
    (report/'cascade_predictions.json').write_text(json.dumps(details,ensure_ascii=False,indent=2)+'\n')
    metadata={'abi':ABI,'status':'EXPERIMENTAL_INTEGER_REFERENCE_NOT_BOARD_VALIDATED','experiment':RUN,'source_models':before,
      'model_file':'model.bfb','model_sha256':sha(out/'model.bfb'),'bundle_crc32':struct.unpack_from('<I',bundle,12)[0],
      'bundle_crc_scope':'all bytes except own field [12:16]; includes header/policy',
      'model_bytes':len(bundle),'model_preprocessing':'EXIF transpose, whole image letterbox RGB384 (black pad, Pillow bilinear); board 2x2 box192; source-to-canonical least-squares Q4/Q8; exact Q16 bilinear112; RGB/127.5-1',
      'identity_ids':policy['identity_ids'],'warning_identities':policy['warning_identities'],'gallery_sources':gallery_sources,
      'gallery_status':'INTEGER_NETWORK_TEMPLATES_FROM_EXISTING_ALIGNED_ENROLLMENT; cascade registration consistency NOT established',
      'tau_q15':tau,'delta_q15':0,'face_tau_q15':round(.23*32767),'threshold_scope':'small aligned calibration sessions; NOT final camera calibration',
      'calibration_limit':args.calibration_limit,'presence_eval_limit':args.presence_eval_limit,
      'cascade_state_counts':dict(Counter(x['state'] for x in details)),'metrics':metrics,
      'remaining':['RTL instruction/system validation','TD/signoff','real B-board DDR/UART/full model acceptance','camera samples and independent sessions','cascade enrollment + thresholds']}
    (out/'deployment.json').write_text(json.dumps(metadata,ensure_ascii=False,indent=2)+'\n')
    if {k:sha(p) for k,p in paths.items()}!=before:raise RuntimeError('protected source changed')
    print('DONE',out,flush=True)
if __name__=='__main__':main()
