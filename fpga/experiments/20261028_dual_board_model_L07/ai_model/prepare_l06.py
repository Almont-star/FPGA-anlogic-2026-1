"""Offline, integer-only enrollment from archive regression photos. Never connects to hardware.
Images are not independent accuracy data. Network weights are copied without change.
"""
from pathlib import Path
import argparse,ctypes as C,hashlib,json,struct,zlib
import numpy as np
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'extracted/fpga2/models/deploy/exp7_int8_v1'
OUT=ROOT/'ai_model'
def sha(b):return hashlib.sha256(b).hexdigest()
def bundle_crc(b):return zlib.crc32(b[16:],zlib.crc32(b[:12]))
def build(gallery):
 det=(SOURCE/'detector.qnet').read_bytes();identity=(SOURCE/'identity.qnet').read_bytes()
 h=[0]*32;h[:19]=[0x31424642,4,0,0,128,128+len(det),128+len(det)+len(identity),len(gallery),12,19660,1638,7536,96,29,40,18022,18022,2,1]
 b=bytearray(struct.pack('<32I',*h)+det+identity)
 for who,v in gallery:b+=struct.pack('<I128h',who,*v)
 struct.pack_into('<I',b,8,len(b));struct.pack_into('<I',b,12,bundle_crc(b));return bytes(b)
def library():
 lib=C.CDLL(str(OUT/'l06_native.dll'))
 lib.bf_validate.argtypes=[C.c_void_p,C.c_uint32];lib.bf_validate.restype=C.c_int
 lib.l06_native_embedding.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p];lib.l06_native_embedding.restype=C.c_int
 lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p]
 return lib
def run(lib,b,rgb):
 bb=C.create_string_buffer(b);image=np.ascontiguousarray(rgb,dtype=np.uint8)
 arena=C.create_string_buffer(32*1024*1024);scratch=C.create_string_buffer(112*112*3);r=(C.c_uint32*32)();v=(C.c_int16*128)()
 code=lib.l06_native_embedding(bb,image.ctypes.data,arena,scratch,r,v)
 return code,list(r),list(v)
def main():
 lib=library();old=(SOURCE/'model.bfb').read_bytes();h=struct.unpack_from('<32I',old)
 initial=[(struct.unpack_from('<I',old,h[6]+260*i)[0],list(struct.unpack_from('<128h',old,h[6]+260*i+4))) for i in range(h[7])]
 provisional=build(initial);assert lib.bf_validate(provisional,len(provisional))==0
 galleries=[];sources=[]
 for name,who in [('ai_test',1),('wangyao',2),('zhoujinhao',3)]:
  path=SOURCE/'board_vectors'/('registered_'+name+'.png');rgb=np.asarray(Image.open(path).convert('RGB'))
  assert rgb.shape==(384,384,3)
  wire=np.asarray(Image.fromarray(rgb[84:300]).resize((160,90),Image.Resampling.BILINEAR));frame=np.empty((384,384,3),dtype=np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data)
  code,words,v=run(lib,provisional,frame);print(name,'code',code,'state',words[1],'quality',words[25],flush=True)
  if code:raise RuntimeError('Enrollment candidate rejected '+name+': '+str(words))
  galleries.append((who,v));sources.append({'identity':name,'id':who,'source':str(path.relative_to(ROOT)),'source_sha256':sha(path.read_bytes()),'crop_ltrb':[0,84,384,300],'wire_rgb_sha256':sha(wire.tobytes()),'preparation':'center16:9 crop, Pillow bilinear16090, firmware integer384 letterbox','aligned_crc32':words[30],'embedding_crc32':words[31],'scope':'archive regression photo, not independent evaluation'})
 b=build(galleries);assert lib.bf_validate(b,len(b))==0;(OUT/'model.bfb').write_bytes(b)
 meta={'abi':4,'status':'INTEGER_CANDIDATE_NOT_BOARD_VALIDATED','sha256':sha(b),'bytes':len(b),'crc32':bundle_crc(b),'identity_tau_q15':19660,'identity_delta_q15':1638,'face_tau_q15':7536,'min_face':96,'min_eye':29,'min_lap':40,'max_dark_q15':18022,'max_bright_q15':18022,'warnings':[2,3],'template_count':len(galleries),'sources':sources,'detector_sha256':sha((SOURCE/'detector.qnet').read_bytes()),'identity_sha256':sha((SOURCE/'identity.qnet').read_bytes()),'limitations':['Enrollment photos are the supplied regression fixtures; no independent accuracy claim','One template per identity, reenrolled through exact wire16090->384 detector alignment chain; center viewport is simulated, not camera capture','Camera wire160x90 loses small-face detail; board acceptance pending']}
 (OUT/'model.json').write_text(json.dumps(meta,indent=2)+'\n')
 cases=[]
 for path in sorted((SOURCE/'board_vectors').glob('*.png')):
  rgb=np.asarray(Image.open(path).convert('RGB'));code,words,_=run(lib,b,rgb)
  cases.append({'name':path.stem,'kind':'original384_regression','code':code,'words':words});print(path.stem,words[1],words[3],words[2],flush=True)
 for name,color in [('black',(0,0,0)),('white',(255,255,255)),('gray',(128,128,128))]:
  wire=np.full((90,160,3),color,dtype=np.uint8);frame=np.empty((384,384,3),dtype=np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data)
  code,words,_=run(lib,b,frame);cases.append({'name':name,'kind':'wire160x90_regression','code':code,'words':words});print(name,words[1],words[3],flush=True)
 (ROOT/'tests/ai_model_integer.json').write_text(json.dumps({'model_sha256':sha(b),'scope':'native integer regression, not RTL or board proof','cases':cases},indent=2)+'\n')
if __name__=='__main__':main()
