"""L07 actual wire preprocessor and full pipeline; offline inputs only."""
from pathlib import Path
import ctypes as C, hashlib, json, struct, zlib
import numpy as np
from PIL import Image
R=Path(__file__).resolve().parents[1]
lib=C.CDLL(str(R/'ai_model/l06_native.dll'))
lib.l07_fixed_roi.argtypes=[C.c_void_p,C.c_void_p]
lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p]
lib.bf_validate.argtypes=[C.c_void_p,C.c_uint32]
lib.bf_run_wire_verified.argtypes=[C.c_void_p]*7+[C.c_uint32]
lib.bf_embedding_q15.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p]
rng=np.random.default_rng(20261028);roi_cases=[]
for i in range(260):
 wire=rng.integers(0,256,(90,160,3),dtype=np.uint8)
 if i==0:wire.fill(0)
 if i==1:wire.fill(255)
 if i==2:wire=np.indices((90,160,3)).sum(axis=0).astype(np.uint8)
 if i==3:wire=((np.indices((90,160,3)).sum(axis=0)%2)*255).astype(np.uint8)
 actual=np.empty((112,112,3),np.uint8);lib.l07_fixed_roi(wire.ctypes.data,actual.ctypes.data)
 expected=np.asarray(Image.fromarray(wire).crop((46,11,114,79)).resize((112,112),Image.Resampling.BILINEAR))
 if not np.array_equal(actual,expected):raise AssertionError(('Pillow mismatch',i,int(np.max(np.abs(actual.astype(int)-expected.astype(int))))))
 roi_cases.append(hashlib.sha256(actual.tobytes()).hexdigest())
print('PASS Pillow exact ROI: 260 images / 9784320 bytes',flush=True)
b=(R/'ai_model/model.bfb').read_bytes();bb=C.create_string_buffer(b);assert lib.bf_validate(bb,len(b))==0
id_off=struct.unpack_from('<I',b,20)[0];cases=[]
for path in sorted((R/'ai_model').glob('wire_*.npy')):
 wire=np.ascontiguousarray(np.load(path),dtype=np.uint8);frame=np.empty((384,384,3),np.uint8)
 lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data)
 arena=C.create_string_buffer(32*1024*1024);scratch=C.create_string_buffer(112*112*3);words=(C.c_uint32*32)();embedding=(C.c_int16*128)()
 code=lib.bf_run_wire_verified(bb,wire.ctypes.data,frame.ctypes.data,arena,scratch,words,None,zlib.crc32(wire.tobytes()))
 assert code==0,(path,code,list(words))
 v=None
 if words[1] in (1,2):
  assert lib.bf_embedding_q15(C.addressof(bb)+id_off,arena,embedding)==0;v=list(embedding)
 name=path.stem[5:];print(name,'state',words[1],'id',words[3],'quality',words[25],flush=True)
 cases.append({'name':name,'code':code,'words':list(words),'embedding':v,'wire_sha256':hashlib.sha256(wire.tobytes()).hexdigest()})
report={'passed':True,'scope':'Actual wire pipeline CPU oracle, synthetic viewport fixtures; not camera accuracy or hardware proof','model_sha256':hashlib.sha256(b).hexdigest(),'native_build':json.loads((R/'ai_model/native_build.json').read_text()),'roi_pillow_exact_images':260,'roi_output_hashes':roi_cases,'cases':cases}
(R/'tests/ai_model_wire.json').write_text(json.dumps(report,indent=2)+'\n')
