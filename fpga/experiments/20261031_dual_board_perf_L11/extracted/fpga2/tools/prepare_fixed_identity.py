"""Offline enrollment/fixture preparation ONLY; no port, training or model fallback.
Weights are copied bit-for-bit from identity.qnet. --demo uses regression photos,
NOT independent accuracy data. Real enrollment should use 3+ qualified photos/ID.
"""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess,sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'host'))
from fixed_image import prepare_fixed_image
from fixed_bundle import check_fixed_bundle
from bundle import bundle_crc
EXTS={'.jpg','.jpeg','.png','.bmp','.webp','.tif','.tiff'}
IDENTITIES={'ai_test':1,'wangyao':2,'zhoujinhao':3}
WARN=['wangyao','zhoujinhao']
SOURCE=ROOT/'models/deploy/exp7_int8_v1'
def sha(data):return hashlib.sha256(data).hexdigest()
def make_bundle(net,gallery,tau,delta):
    if not 2<=len(gallery)<=32:raise ValueError('2..32 templates required')
    if not 0<=tau<=1 or not 0<=delta<=2:raise ValueError('tau must be [0,1], delta [0,2]')
    h=[0]*32;h[:9]=[0x31424642,3,0,0,0,128,128+len(net),len(gallery),(1<<2)|(1<<3)]
    h[9:11]=[round(tau*32767),round(delta*32767)]
    h[15:19]=[round(.95*32767),round(.95*32767),1,1]
    data=bytearray(struct.pack('<32I',*h)+net)
    for identity,vector in gallery:
        if len(vector)!=256:raise ValueError('128 Q15 elements required')
        data+=struct.pack('<I',identity)+vector
    struct.pack_into('<I',data,8,len(data));struct.pack_into('<I',data,12,bundle_crc(data))
    check_fixed_bundle(data);return bytes(data)
def build_native(zig,out):
    out.mkdir(parents=True,exist_ok=True);exe=out/'fixed_native.exe'
    cmd=[str(zig),'cc','-O2','-fno-strict-aliasing','-DBF_FIXED_ONLY=1','-iquote',str(ROOT/'firmware'),
         str(ROOT/'tests/fixed_native.c'),str(ROOT/'firmware/kernels.c'),str(ROOT/'firmware/pipeline_fixed.c'),'-o',str(exe)]
    p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True)
    (out/'compile.log').write_text(p.stdout+p.stderr,encoding='utf-8');p.check_returncode()
    (out/'build.json').write_text(json.dumps(dict(command=cmd,sha256=sha(exe.read_bytes()),
        sources={str(x.relative_to(ROOT)).replace('\\','/'):sha(x.read_bytes()) for x in
                 [ROOT/'tests/fixed_native.c',ROOT/'firmware/kernels.c',ROOT/'firmware/pipeline_fixed.c',ROOT/'firmware/bface.h']}),indent=2),encoding='utf-8')
    return exe
def run_native(exe,bundle,rgb,out,embedding=False):
    cmd=[str(exe),str(bundle),str(rgb),str(out)]
    if embedding:cmd.append(str(out.with_suffix('.embedding')))
    p=subprocess.run(cmd,capture_output=True,text=True)
    if p.returncode:raise RuntimeError('Offline integer reference failed: '+p.stdout+p.stderr)
    return list(struct.unpack('<32I',out.read_bytes()))
def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--zig',type=Path,required=True)
    group=ap.add_mutually_exclusive_group(required=True);group.add_argument('--demo',action='store_true');group.add_argument('--enroll-dir',type=Path)
    ap.add_argument('--out',type=Path,default=ROOT/'models/deploy/r15_fixed_demo_v1')
    ap.add_argument('--roi-fraction',type=float,default=.75,help='Center square side/min(image width,height); identical during inference')
    ap.add_argument('--tau',type=float,default=.60,help='PROVISIONAL cosine threshold, not camera-calibrated')
    ap.add_argument('--delta',type=float,default=.05,help='Different-ID margin, provisional')
    ap.add_argument('--templates-per-id',type=int,default=3)
    a=ap.parse_args()
    if not 0<=a.tau<=1 or not 0<=a.delta<=2 or not 1<=a.templates_per_id<=10 or not 0<a.roi_fraction<=1:ap.error('Invalid thresholds/crop/template count')
    if a.out.exists():raise FileExistsError('Use a NEW output directory; preserve historical packages')
    exe=build_native(a.zig,ROOT/'build/r15_fixed_native')
    net=(SOURCE/'identity.qnet').read_bytes();old=(SOURCE/'model.bfb').read_bytes();oh=struct.unpack_from('<32I',old)
    bootstrap=[(struct.unpack_from('<I',old,oh[6]+260*i)[0],old[oh[6]+260*i+4:oh[6]+260*(i+1)]) for i in range(oh[7])]
    a.out.mkdir(parents=True);work=a.out/'offline';work.mkdir();seeds=[];gallery=[]
    boot=work/'bootstrap_not_deployed.bfb';boot.write_bytes(make_bundle(net,bootstrap,a.tau,a.delta))
    for name,i in IDENTITIES.items():
        files=[SOURCE/'board_vectors'/('registered_'+name+'.png')] if a.demo else sorted(p for p in (a.enroll_dir/name).glob('*') if p.suffix.lower() in EXTS)
        if not files:
            if name not in WARN:continue # optional registered, non-warning control identity
            raise ValueError('No enrollment photos for warning identity '+name)
        seen=set();selected=[]
        for p in files:
            h=sha(p.read_bytes())
            if h in seen:continue
            seen.add(h);selected.append(p)
        for k,p in enumerate(selected[:a.templates_per_id]):
            _,wire,t=prepare_fixed_image(p,a.roi_fraction);tag=name+'_'+str(k+1);raw=work/(tag+'.rgb');raw.write_bytes(wire.tobytes());wire.save(work/(tag+'.png'))
            words=work/(tag+'.words');run_native(exe,boot,raw,words,True)
            vector=words.with_suffix('.embedding').read_bytes();gallery.append((i,vector))
            seeds.append(dict(identity=name,source=str(p.resolve()),source_sha256=sha(p.read_bytes()),preprocessing=t,embedding_sha256=sha(vector)))
    data=make_bundle(net,gallery,a.tau,a.delta);(a.out/'model.bfb').write_bytes(data)
    subprocess.run([str(exe),str(a.out/'model.bfb'),'--validate'],check=True)
    active_ids={name:i for name,i in IDENTITIES.items() if any(s['identity']==name for s in seeds)}
    meta=dict(abi=3,status='FIXED_ROI_DEMO_NOT_CAMERA_CALIBRATED' if a.demo else 'FIXED_ROI_ENROLLED_THRESHOLD_NOT_CALIBRATED',
        model_sha256=sha(data),model_bytes=len(data),bundle_crc32=check_fixed_bundle(data),identity_ids=active_ids,warning_identities=WARN,
        identity_network_sha256=sha(net),identity_weights_changed=False,detector_included=False,
        roi_fraction=a.roi_fraction,preprocess_profile=1,tau_q15=round(a.tau*32767),delta_q15=round(a.delta*32767),
        gallery_sources=seeds,gallery_status='REGENERATED_WITH_EXACT_FIXED_CROP_INTEGER_NETWORK',
        quality='Only >95% near-black/near-white exposure reject; no face/blur/noise detection',
        limitations=['NO automatic face detection/box/landmark/alignment','Background may match; unknown includes no face',
                     'Thresholds provisional; enroll/test from separate sessions','Demo enrollment images are regression fixtures, NOT an accuracy test'])
    (a.out/'deployment.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    vectors=a.out/'board_vectors';vectors.mkdir();cases=[]
    # Always use the same fixed crop, including negative backgrounds. Never use a detector to prepare fixtures.
    paths={p.stem:p for p in sorted((SOURCE/'board_vectors').glob('*.png'))}
    if not a.demo:paths={'enrolled_'+name:Path(next(s['source'] for s in seeds if s['identity']==name)) for name in active_ids}
    from PIL import Image
    for name,color in [('black_exposure',(0,0,0)),('white_exposure',(255,255,255)),('flat_background',(128,128,128))]:
        p=work/(name+'.png');Image.new('RGB',(384,384),color).save(p);paths[name]=p
    for name,p in paths.items():
        original,wire,t=prepare_fixed_image(p,a.roi_fraction)
        original.save(vectors/(name+'.png'));raw=vectors/(name+'.rgb');raw.write_bytes(wire.tobytes())
        words=run_native(exe,a.out/'model.bfb',raw,vectors/(name+'.words'))
        cases.append(dict(file=name+'.png',tag=name,words=words,wire_rgb_sha256=sha(wire.tobytes()),state=words[1],identity_id=words[3],warning=words[2]))
    (vectors/'manifest.json').write_text(json.dumps(dict(scope='NUMERICAL_REGRESSION_NOT_ACCURACY',model_sha256=sha(data),roi_fraction=a.roi_fraction,cases=cases),indent=2)+'\n',encoding='utf-8')
    print(json.dumps(dict(package=str(a.out.resolve()),templates=len(gallery),cases=len(cases),status=meta['status']),indent=2))
if __name__=='__main__':main()
