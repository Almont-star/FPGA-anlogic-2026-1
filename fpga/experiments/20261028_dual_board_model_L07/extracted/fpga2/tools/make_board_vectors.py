#!/usr/bin/env python3
"""Prepare portable REAL-model acceptance vectors on the Linux server.

These are integration vectors, some from enrollment: NOT an accuracy test set.
The board-connected host only compares returned bytes with this offline file.
"""
import argparse
import ctypes
import hashlib
import json
import subprocess
from pathlib import Path

from PIL import Image
from model_pack import Native,sha
from prepare_models import record_frame,ROOT
from bundle import check_bundle


def main():
    ap=argparse.ArgumentParser();ap.add_argument('--server-root',type=Path,default=Path('/mnt/mydrive/users/wangyao/fpga'))
    args=ap.parse_args();deploy=ROOT/'models/deploy/exp7_int8_v1';out=deploy/'board_vectors';out.mkdir(exist_ok=True)
    model=(deploy/'model.bfb').read_bytes();check_bundle(model)
    lib=ROOT/'build/libbface_vectors.so'
    subprocess.run(['gcc','-std=c11','-O3','-shared','-fPIC','-fno-strict-aliasing','-Ifirmware',
                    'firmware/kernels.c','firmware/pipeline.c','-o',str(lib)],cwd=ROOT,check=True)
    native=Native(lib);buf=ctypes.create_string_buffer(model)
    if native.lib.bf_validate(buf,len(model)):raise ValueError('native bundle validation failed')
    ir=json.loads((args.server_root/'datasets/identity_protocol/ceb315f0025f9f78/manifest.json').read_text())['records']
    dr=json.loads((args.server_root/'datasets/face_presence/937b22433b0c4fc8/manifest.json').read_text())['records']
    needed={'no_face','unknown','quality_insufficient','registered_ai_test','registered_wangyao','registered_zhoujinhao'}
    states={0:'no_face',1:'registered',2:'unknown',3:'quality_insufficient',4:'system_error'}
    names={1:'ai_test',2:'wangyao',3:'zhoujinhao'}
    candidates=([r for r in dr if r['split']=='validation' and not r['has_face']][:15]
      +[r for r in ir if r['split']=='validation' and r['evaluation_state']=='ok']
      +[r for r in ir if r['split']=='enroll' and r['identity'] in names.values() and r['evaluation_state']=='ok'])
    cases=[]
    for r in candidates:
        frame=record_frame(r);words,code=native.pipeline(model,frame)
        if code or words[1]==4:raise RuntimeError('integer vector pipeline error')
        state=states[words[1]];tag=state if state!='registered' else 'registered_'+names[words[3]]
        has_face=r.get('has_face',bool(r.get('identity')))
        truth={v:k for k,v in names.items()}.get(r.get('identity'),0)
        if state=='registered' and words[3]!=truth:continue
        if state=='unknown' and (not has_face or truth):continue
        if state=='no_face' and has_face:continue
        if state=='quality_insufficient' and not has_face:continue
        if tag not in needed:continue
        file=tag+'.png';Image.fromarray(frame).save(out/file)
        cases.append({'file':file,'source':r.get('source',r.get('frame',r.get('path'))),'split':r['split'],
                      'truth_has_face':bool(has_face),'truth_identity':r.get('identity','') if has_face else '',
                      'state':state,'identity':names.get(words[3]),'words':words,
                      'wire_rgb_sha256':hashlib.sha256(frame.tobytes()).hexdigest()})
        needed.remove(tag);print('VECTOR',tag,flush=True)
        if not needed:break
    manifest={'scope':'OFFLINE_C_INTEGER_INTEGRATION_VECTORS_NOT_ACCURACY; enrollment may be included',
              'model_sha256':sha(deploy/'model.bfb'),'cases':cases,'missing_desired_cases':sorted(needed),
              'firmware_sources':{p.name:sha(p) for p in (ROOT/'firmware').glob('*.c')}}
    (out/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    print('DONE',len(cases),'missing',sorted(needed),flush=True)
if __name__=='__main__':main()
