"""Build/run independent full-chain RTL simulation. No board/TD/bit generation."""
import argparse,subprocess,os,json,hashlib,time,datetime,re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--build',action='store_true');ap.add_argument('--latency',type=int,default=8);ap.add_argument('--cases',nargs='+',default=['registered_ai_test']);ap.add_argument('--tag',default='fullchain_'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'));ap.add_argument('--evidence-root',default='evidence/validation/r14_timing_release_20261023');a=ap.parse_args()
 assert re.fullmatch(r'[A-Za-z0-9_-]+',a.tag), 'invalid evidence tag'
 out=ROOT/a.evidence_root/a.tag;out.mkdir(parents=True,exist_ok=False)
 build=ROOT/'build/validation_r13_fullchain';build.mkdir(parents=True,exist_ok=True)
 vt=ROOT/'build/validation_tools/verilator_5_040/ucrt64';vh=vt/'share/verilator/include'
 zig=Path('C:/Users/Administrator/Documents/Codex/2026-10-23/b-2026-10-23-b-fpga/work/tools/zig/ziglang/zig.exe')
 env=dict(os.environ,VERILATOR_ROOT=str(vt/'share/verilator'))
 env['PATH']=str(vt/'bin')+';C:/Windows/System32;C:/Windows'
 rtl=[ROOT/'fpga/rtl'/x for x in ['bf_cnn_accel.v','bf_accel_mem.v','bf_requant_pipe.v']]
 src=[*rtl,ROOT/'tools/validation/r13_full_chain.cpp',ROOT/'firmware/pipeline.c',ROOT/'evidence/history/pre_r13_accelerator_20261023/firmware/kernels.c']
 hashes={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in src}
 commands=[]
 def run(cmd,log,timeout=600):
  cmd=[str(x) for x in cmd];commands.append(cmd);print('RUN',cmd[:7],flush=True)
  with (out/log).open('w',encoding='utf-8') as f:
   p=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
  if p.returncode:raise RuntimeError(str(cmd[:3])+' failed; '+str(out/log)+' exit='+str(p.returncode))
 if a.build:
  run([vt/'bin/verilator_bin.exe','--cc','--top-module','bf_cnn_accel','--Mdir',build/'obj_dir','-Wno-fatal',*rtl],'verilator_generate.log')
  ref=ROOT/'evidence/history/pre_r13_accelerator_20261023/firmware'
  run([zig,'cc','-O2','-std=c11','-fno-strict-aliasing','-I'+str(ref),'-Dbf_net=bf_reference_net','-c',ref/'kernels.c','-o',build/'reference.o'],'compile_reference.log')
  run([zig,'cc','-O2','-std=c11','-fno-strict-aliasing','-I'+str(ROOT/'firmware'),'-c',ROOT/'firmware/pipeline.c','-o',build/'pipeline.o'],'compile_pipeline.log')
  files=sorted((build/'obj_dir').glob('*.cpp'))
  flags=['-O2','-include','string.h','-std=c++17','-DVL_NO_SYSTEMC','-DVERILATOR','-I'+str(build/'obj_dir'),'-I'+str(vh),'-I'+str(vh/'vltstd')]
  run([zig,'c++',*flags,*files,vh/'verilated.cpp',vh/'verilated_threads.cpp',ROOT/'tools/validation/r13_full_chain.cpp',build/'reference.o',build/'pipeline.o','-o',build/'full_chain.exe'],'compile_verilated.log',1200)
 run([build/'full_chain.exe',ROOT/'models/deploy/exp7_int8_v1/model.bfb',build/'inputs',out,str(a.latency),*a.cases],'run.log',2400)
 assert hashes=={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in src}
 (out/'manifest.json').write_text(json.dumps(dict(scope='FULL_CNN_RTL_BEHAVIORAL_DDR_NATIVE_C_POSTPROCESS_NOT_RV32_OR_BOARD',cases=a.cases,latency=a.latency,sources=hashes,commands=commands,passed=True),indent=2),encoding='utf-8')
 print(out,flush=True)
if __name__=='__main__':main()
