"""Independent Torch float64 integer convolution versus every native C layer."""
from pathlib import Path
import ctypes as C,hashlib,json,struct,sys
import numpy as np
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'extracted/fpga2/tools'))
from model_pack import Native,verify_integer
SOURCE=ROOT/'extracted/fpga2/models/deploy/exp7_int8_v1';lib=C.CDLL(str(ROOT/'ai_model/l06_native.dll'));lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p];lib.bf_run.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p]
def main():
 bundle=(ROOT/'ai_model/model.bfb').read_bytes();native=Native(ROOT/'ai_model/l06_native.dll');cases=[]
 for name in ['no_face','registered_ai_test','registered_wangyao','registered_zhoujinhao','unknown']:
  wire=np.load(ROOT/'ai_model'/('wire_'+name+'_center.npy'));frame=np.empty((384,384,3),dtype=np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data)
  arena=C.create_string_buffer(32*1024*1024);scratch=C.create_string_buffer(112*112*3);words=(C.c_uint32*32)();assert lib.bf_run(bundle,frame.ctypes.data,arena,scratch,words,None)==0
  det=((frame.astype(np.uint16).reshape(192,2,192,2,3).sum(axis=(1,3))+2)//4).astype(np.uint8)
  targets=[('detector',det)]
  if words[1] in (1,2):targets.append(('identity',np.frombuffer(scratch,dtype=np.uint8).reshape(112,112,3).copy()))
  for network,rgb in targets:
   net=(SOURCE/(network+'.qnet')).read_bytes();meta=json.loads((SOURCE/(network+'_network.json')).read_text());reference=verify_integer(native,net,meta,rgb)
   case={'fixture':name,'network':network,'input_sha256':hashlib.sha256(rgb.tobytes()).hexdigest(),**reference};cases.append(case);print(name,network,reference['layers'],'PASS',flush=True)
 report={'status':'PASS','scope':'OFFLINE_CPU_INTEGER_REFERENCE_NOT_RTL','model_sha256':hashlib.sha256(bundle).hexdigest(),'network_runs':len(cases),'layer_comparisons':sum(c['layers'] for c in cases),'cases':cases}
 (ROOT/'tests/ai_model_layers.json').write_text(json.dumps(report,indent=2)+'\n');print('PASS',report['layer_comparisons'],'layer comparisons')
if __name__=='__main__':main()
