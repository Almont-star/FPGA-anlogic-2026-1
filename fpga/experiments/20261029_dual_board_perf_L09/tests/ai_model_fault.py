"""Inject accelerator errors at the native boundary of production pipeline.c.
This tests error propagation, not RTL, main.c MMIO, or elapsed-time hardware.
"""
from pathlib import Path
import argparse,ctypes as C,hashlib,json,subprocess,sys
import numpy as np
ROOT=Path(__file__).resolve().parents[1];FW=ROOT/'extracted/fpga2/firmware'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--gcc',default='gcc');a=ap.parse_args()
 sources=[FW/'kernels.c',FW/'pipeline.c',FW/'l06_image.c',ROOT/'ai_model/native_fault.c']
 dll=ROOT/'ai_model/l06_fault.dll';command=[a.gcc,'-shared','-O3','-fno-strict-aliasing','-DL06_NATIVE_ORACLE=1','-I'+str(FW),*[str(s) for s in sources],'-o',str(dll)]
 subprocess.run(command,check=True)
 lib=C.CDLL(str(dll));lib.bf_run.argtypes=[C.c_void_p]*6;lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p];lib.l06_inject_failure.argtypes=[C.c_uint32,C.c_int];lib.l06_network_calls.restype=C.c_uint32
 bundle=(ROOT/'ai_model/model.bfb').read_bytes();wire=np.load(ROOT/'ai_model/wire_registered_ai_test_center.npy');frame=np.empty((384,384,3),np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data);cases=[]
 for at,code in [(0,0),(1,-103),(1,-104),(2,-103),(2,-104)]:
  lib.l06_inject_failure(at,code);arena=C.create_string_buffer(32*1024*1024);scratch=C.create_string_buffer(112*112*3);r=(C.c_uint32*32)();rc=lib.bf_run(bundle,frame.ctypes.data,arena,scratch,r,None)
  if at:assert rc==-1 and r[1]==4 and r[2]==0xffffffff and r[3]==0 and r[24]==9+at and lib.l06_network_calls()==at
  else:assert rc==0 and r[1]==1 and r[3]==1
  cases.append({'fail_network_call':at,'injected_code':code,'return':rc,'state':r[1],'identity':r[3],'reason':r[24],'network_calls':lib.l06_network_calls()})
 report={'status':'PASS','scope':'PRODUCTION_PIPELINE_ERROR_PROPAGATION_WITH_NATIVE_BOUNDARY_INJECTION_ONLY','model_sha256':sha(ROOT/'ai_model/model.bfb'),'dll_sha256':sha(dll),'sources':{str(p.relative_to(ROOT)):sha(p) for p in sources+[ROOT/'ai_model/native_cnn.c']},'cases':cases,'not_covered':['main.c disable RX and fault notices','actual accelerator timeout duration','production firmware + hardware CNN joint simulation']}
 (ROOT/'tests/ai_model_fault.json').write_text(json.dumps(report,indent=2)+'\n');print('PASS',len(cases),'pipeline fault/baseline scenarios')
if __name__=='__main__':main()
