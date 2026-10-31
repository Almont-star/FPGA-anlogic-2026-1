"""Actual RV32 r13 full-model simulation, DDR preloaded; no physical access."""
from pathlib import Path
import os,subprocess,hashlib,json,argparse,datetime,re
ROOT=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--case',default='registered_ai_test',choices=['no_face','quality_insufficient','unknown','registered_ai_test','registered_wangyao','registered_zhoujinhao']);ap.add_argument('--tag',default='full_soc_'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'));ap.add_argument('--evidence-root',default='evidence/validation/r14_timing_release_20261023');ap.add_argument('--bridge',action='store_true');ap.add_argument('--reuse-build',action='store_true');args=ap.parse_args()
assert re.fullmatch(r'[A-Za-z0-9_-]+',args.tag), 'invalid evidence tag'
out=ROOT/args.evidence_root/args.tag;out.mkdir(parents=True,exist_ok=False)
vt=ROOT/'build/validation_tools/verilator_5_040/ucrt64';vh=vt/'share/verilator/include'
zig=Path('C:/Users/Administrator/Documents/Codex/2026-10-23/b-2026-10-23-b-fpga/work/tools/zig/ziglang/zig.exe')
env=dict(os.environ,VERILATOR_ROOT=str(vt/'share/verilator'));env['PATH']=str(vt/'bin')+';C:/Windows/System32;C:/Windows'
src=[*list((ROOT/'fpga/rtl').glob('*.v')),ROOT/'third_party/picorv32/picorv32.v',ROOT/'build/r13_accelerator/firmware.hex',ROOT/'tools/validation/r13_soc_full.cpp']
if args.bridge:src += [ROOT/'fpga/sim/bface_soc_bridge.v',ROOT/'tools/validation/r14_bridge_backend.hpp']
hashes={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in src}
# Never overwrite a Windows executable that another validation process is using.
# Content-address the generated build; --reuse-build still checks all hashes.
signature=hashlib.sha256(json.dumps(hashes,sort_keys=True).encode()).hexdigest()[:12]
b=ROOT/('build/validation_r14_soc_bridge' if args.bridge else 'build/validation_r13_soc')/signature;b.mkdir(parents=True,exist_ok=True)
commands=[]
def run(cmd,log,timeout=600):
 cmd=[str(x) for x in cmd];commands.append(cmd);print('RUN',cmd[:6],flush=True)
 with (out/log).open('w',encoding='utf-8') as f:p=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
 assert not p.returncode,(p.returncode,str(out/log))
rtl=[x for x in src if x.suffix=='.v']
if args.reuse_build:
 m=json.loads((b/'binary_manifest.json').read_text());assert m['sources']==hashes and m['binary_sha256']==hashlib.sha256((b/'soc_full.exe').read_bytes()).hexdigest(),'stale simulation binary'
else:
 run([vt/'bin/verilator_bin.exe','--cc','--top-module','bface_soc_bridge' if args.bridge else 'bface_soc','--Mdir',b/'obj_dir','-Wno-fatal',*rtl],'generate.log')
 flags=['-O2','-include','string.h','-std=c++17','-DVL_NO_SYSTEMC','-DVERILATOR','-I'+str(b/'obj_dir'),'-I'+str(vh),'-I'+str(vh/'vltstd')]+(['-DBF_WITH_BRIDGE'] if args.bridge else [])
 run([zig,'c++',*flags,*sorted((b/'obj_dir').glob('*.cpp')),vh/'verilated.cpp',vh/'verilated_threads.cpp',ROOT/'tools/validation/r13_soc_full.cpp','-o',b/'soc_full.exe'],'compile.log',1200)
 (b/'binary_manifest.json').write_text(json.dumps(dict(sources=hashes,binary_sha256=hashlib.sha256((b/'soc_full.exe').read_bytes()).hexdigest()),indent=2))
inputs=ROOT/'build/validation_r13_fullchain/inputs'
run([b/'soc_full.exe',ROOT/'models/deploy/exp7_int8_v1/model.bfb',inputs/(args.case+'.rgb'),inputs/(args.case+'.words'),out/'result.json'],'run.log',3600)
assert hashes=={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in src}
(out/'manifest.json').write_text(json.dumps(dict(passed=True,sources=hashes,commands=commands),indent=2),encoding='utf-8')
print(out,flush=True)
