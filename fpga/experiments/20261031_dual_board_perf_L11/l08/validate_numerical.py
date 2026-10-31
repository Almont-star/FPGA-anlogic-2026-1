"""L08 bit-exact preprocessor + complete wire inference comparison. No board IO."""
from pathlib import Path
import ctypes as C, hashlib,json,struct,zlib,time
import numpy as np
R=Path(__file__).resolve().parents[1];out=R/'tests/l08';out.mkdir(exist_ok=True)
libs=[C.CDLL(str(R/'ai_model'/n)) for n in ('l06_native.dll','l08_fused.dll')]
for lib in libs:
 for f,n in [('l06_letterbox',2),('l08_detector_input',2),('l08_detector_reference',2),('l07_fixed_roi',2),('bf_embedding_q15',3)]:getattr(lib,f).argtypes=[C.c_void_p]*n
 lib.bf_run_wire_verified.argtypes=[C.c_void_p]*7+[C.c_uint32]
rng=np.random.default_rng(20261029);digests=[];wires=[]
for i in range(300):
 w=rng.integers(0,256,(90,160,3),dtype=np.uint8)
 if i==0:w.fill(0)
 if i==1:w.fill(255)
 if i==2:w=((np.indices(w.shape).sum(axis=0)%2)*255).astype('uint8')
 if i==3:w=np.broadcast_to(np.arange(160,dtype='uint8')[None,:,None],w.shape).copy()
 if i==4:w.fill(0);w[0]=255;w[-1]=255;w[:,0]=255;w[:,-1]=255
 wires.append((f'synthetic_{i}',w))
wires += [(p.stem,np.ascontiguousarray(np.load(p),dtype='uint8')) for p in sorted((R/'ai_model').glob('wire_*.npy'))]
for name,w in wires:
 frame=np.empty((384,384,3),'uint8');a=np.empty((192,192,3),'int8');b=np.empty_like(a)
 libs[0].l06_letterbox(w.ctypes.data,frame.ctypes.data);libs[0].l08_detector_reference(frame.ctypes.data,a.ctypes.data);libs[1].l08_detector_input(w.ctypes.data,b.ctypes.data)
 assert np.array_equal(a,b),name
 digests.append({'name':name,'detector_sha256':hashlib.sha256(a.tobytes()).hexdigest()})
print('PASS detector byte exact',len(wires),flush=True)
bundle=(R/'ai_model/model.bfb').read_bytes();buf=C.create_string_buffer(bundle);id_off=struct.unpack_from('<I',bundle,20)[0];cases=[]
baseline=Path(json.loads((R/'BASELINE_L07.json').read_text())['baseline'])/'tests/ai_model_wire.json'
golden={x['name']:x for x in json.loads(baseline.read_text())['cases']}
for name,w in wires[300:]:
 frame=np.empty((384,384,3),'uint8');libs[0].l06_letterbox(w.ctypes.data,frame.ctypes.data);results=[]
 for lib in libs:
  arena=C.create_string_buffer(32*1024*1024);crop=C.create_string_buffer(112*112*3);words=(C.c_uint32*32)();embedding=(C.c_int16*128)()
  ret=lib.bf_run_wire_verified(buf,w.ctypes.data,frame.ctypes.data,arena,crop,words,None,zlib.crc32(w.tobytes()));assert ret==0
  emb=None
  if words[1] in (1,2):assert lib.bf_embedding_q15(C.addressof(buf)+id_off,arena,embedding)==0;emb=list(embedding)
  results.append((list(words),crop.raw,emb))
 assert results[0]==results[1],name
 old=golden[name[5:]]
 assert results[0][0]==old['words'] and results[0][2]==old['embedding'],('L07 regression',name)
 cases.append({'name':name,'words':results[0][0],'crop_sha256':hashlib.sha256(results[0][1]).hexdigest(),'embedding':results[0][2]});print('PASS full pipeline',name,flush=True)
report={'passed':True,'scope':'OFFLINE_NUMERICAL_ONLY_NOT_SPEED_OR_BOARD','detector_cases':digests,'pipeline_cases':cases,'model_sha256':hashlib.sha256(bundle).hexdigest(),'baseline_golden':str(baseline),'baseline_golden_sha256':hashlib.sha256(baseline.read_bytes()).hexdigest(),'source_sha256':{str(p.relative_to(R)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [Path(__file__),*sorted((R/'extracted/fpga2/firmware').glob('*.[ch]')),*sorted((R/'ai_model').glob('wire_*.npy'))]},'dll_sha256':{n:hashlib.sha256((R/'ai_model'/n).read_bytes()).hexdigest() for n in ('l06_native.dll','l08_fused.dll')}}
(out/'numerical.json').write_text(json.dumps(report,indent=2)+'\n')
