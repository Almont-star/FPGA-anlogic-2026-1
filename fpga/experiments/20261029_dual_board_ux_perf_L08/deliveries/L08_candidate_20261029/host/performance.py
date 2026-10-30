"""Read-only L08 performance query (0x0B), collection and offline summaries.
No image/model upload, flash command, reset, or threshold change is performed.
"""
from pathlib import Path
import argparse,json,math,statistics,struct,time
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
def main():
    p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest='command',required=True)
    q=sub.add_parser('query');q.add_argument('--port',required=True)
    q=sub.add_parser('collect');q.add_argument('--port',required=True);q.add_argument('--out',type=Path,required=True);q.add_argument('--samples',type=int,default=30);q.add_argument('--warmup',type=int,default=5);q.add_argument('--deadline',type=float,default=1200)
    q=sub.add_parser('summarize');q.add_argument('raw',type=Path)
    q=sub.add_parser('compare');q.add_argument('reference',type=Path);q.add_argument('candidate',type=Path)
    q=sub.add_parser('video');q.add_argument('csv',type=Path,help='frame_id,capture_cycles,tx_cycles,wait_cycles,interval_cycles,flags; decimal or 0x-prefixed hex, 50MHz')
    a=p.parse_args()
    if a.command=='video':
        import csv
        rows=list(csv.DictReader(a.csv.open(newline='')));clean=[r for r in rows if int(r['flags'],0)&3==3 and not int(r['flags'],0)&4];keys=('capture','tx','wait','interval')
        if not clean:raise ValueError('No complete, interval-valid, retry-free video samples')
        if len({int(r['frame_id'],0) for r in clean})!=len(clean):raise ValueError('Duplicate video frame')
        result={'samples':len(clean),'excluded':len(rows)-len(clean),'clock_hz':50000000,'capture_definition':'snapshot release to next frame buffer ready; not exposure','units':'ms','timings':{k:{'median':statistics.median(int(r[k+'_cycles'],0)/50000 for r in clean),'p95':percentile([int(r[k+'_cycles'],0)/50000 for r in clean])} for k in keys}}
    elif a.command=='summarize':result=summary(load(a.raw))
    elif a.command=='compare':
        x,y=load(a.reference),load(a.candidate)
        if any(r['fused'] for r in x) or not all(r['fused'] for r in y):raise ValueError('Expected reference then fused records')
        if len(x)<30 or len(y)<30 or any(r['fault'] for r in x+y):raise ValueError('Need at least 30 non-fault samples per matched scenario')
        if {r['state'] for r in x}!={r['state'] for r in y}:raise ValueError('Scenario result states differ')
        sx,sy=summary(x),summary(y);result={'reference':sx,'candidate':sy,'automatic_qualification':False,'note':'Confirm identical fixture/model/build/hardware, prewarm, and non-timing equality; no speed gate is inferred from noisy timings alone.'}
    else:
        serial=PacedSerial(WinSerial(a.port));client=Client(serial)
        try:
            if a.command=='query':result=decode(client.transact(0x0b,timeout=45))
            else:
                if a.samples<1 or a.warmup<0:raise ValueError('Invalid sample count')
                seen=set();collected=[];warm=0;deadline=time.monotonic()+a.deadline
                with a.out.open('x',encoding='utf-8') as stream:
                    while len(collected)<a.samples:
                        if time.monotonic()>deadline:raise TimeoutError('Collection incomplete; partial JSONL retained')
                        r=decode(client.transact(0x0b,timeout=45))
                        if r and (r['generation'],r['frame_id']) not in seen:
                            seen.add((r['generation'],r['frame_id']))
                            if warm<a.warmup:warm+=1
                            else:stream.write(json.dumps(r)+'\n');stream.flush();collected.append(r);print(f"{len(collected)}/{a.samples} frame={r['frame_id']} state={r['state']}",flush=True)
                        time.sleep(.2)
                result=summary(collected)
        finally:serial.close()
    print(json.dumps(result,indent=2))
if __name__=='__main__':main()
