"""r15 full CNN or actual RV32 simulation. No board access, no TD.
Fullchain: every tensor vs C oracle. SoC: real firmware/UART/cache/arbiter/CNN,
optional real CDC bridge and full RGB upload. Model memory is preloaded.
"""
from pathlib import Path
import argparse,datetime,hashlib,json,os,re,subprocess
ROOT=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--stage',choices=['fullchain','soc'],required=True)
    ap.add_argument('--cases',nargs='+',default=['registered_wangyao']);ap.add_argument('--bridge',action='store_true')
    ap.add_argument('--upload-rgb',action='store_true');ap.add_argument('--reuse-build',action='store_true')
    ap.add_argument('--latency',type=int,default=8);ap.add_argument('--tag',required=True);ap.add_argument('--zig',type=Path,required=True)
    a=ap.parse_args()
    if not re.fullmatch('[A-Za-z0-9_-]+',a.tag):raise ValueError('Unsafe evidence tag')
    out=ROOT/'evidence/validation/r15_fixed_identity_20261024'/a.tag;out.mkdir(parents=True,exist_ok=False)
    vt=ROOT/'build/validation_tools/verilator_5_040/ucrt64';vh=vt/'share/verilator/include'
    env=dict(os.environ,VERILATOR_ROOT=str(vt/'share/verilator'));env['PATH']=str(vt/'bin')+';C:/Windows/System32;C:/Windows'
    pkg=ROOT/'models/deploy/r15_fixed_demo_v1';inputs=pkg/'board_vectors'
    if a.stage=='fullchain':
        rtl=[ROOT/'fpga/rtl'/x for x in ['bf_cnn_accel.v','bf_accel_mem.v','bf_requant_pipe.v']]
        cpp=ROOT/'tools/validation/r13_full_chain.cpp';top='bf_cnn_accel'
        src=[*rtl,cpp,*[ROOT/'firmware'/x for x in ['kernels.c','pipeline_fixed.c','bface.h','accel.h']]]
    else:
        rtl=[*sorted((ROOT/'fpga/rtl').glob('*.v')),ROOT/'third_party/picorv32/picorv32.v']
        top='bface_soc_bridge' if a.bridge else 'bface_soc'
        if a.bridge:rtl.append(ROOT/'fpga/sim/bface_soc_bridge.v')
        cpp=ROOT/'tools/validation/r13_soc_full.cpp'
        src=[*rtl,cpp,ROOT/'build/r15_fixed_identity/firmware.hex',ROOT/'tools/validation/r14_bridge_backend.hpp']
    src += [Path(__file__),pkg/'model.bfb',inputs/'manifest.json']
    for case in a.cases:src += [inputs/(case+'.rgb'),inputs/(case+'.words')]
    hashes={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in src}
    # Build signature excludes case inputs: the same tested binary handles every case.
    compile_hashes={k:v for k,v in hashes.items() if not k.startswith('models/')}
    signature=sha_text(json.dumps(compile_hashes,sort_keys=True)+top)
    build=ROOT/'build/validation_r15'/a.stage/signature;build.mkdir(parents=True,exist_ok=True);obj=build/'obj_dir'
    commands=[]
    def run(cmd,log,timeout=2400):
        cmd=[str(x) for x in cmd];commands.append(cmd);print('RUN',cmd[:6],flush=True)
        with (out/log).open('w',encoding='utf-8') as f:p=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
        if p.returncode:raise RuntimeError('Failed '+str(out/log)+' exit '+str(p.returncode))
    exe=build/'simulation.exe';bm=build/'binary_manifest.json'
    if a.reuse_build:
        m=json.loads(bm.read_text());assert m['sources']==compile_hashes and m['sha256']==sha(exe),'Stale binary'
    else:
        gen=[vt/'bin/verilator_bin.exe','--cc','--top-module',top,'--Mdir',obj,'-Wno-fatal']
        if a.stage=='soc':gen+=['-GFIRMWARE="'+(ROOT/'build/r15_fixed_identity/firmware.hex').as_posix()+'"']
        run(gen+rtl,'generate.log')
        extra=[]
        if a.stage=='fullchain':
            for source,name,define in [('kernels.c','reference','-Dbf_net=bf_reference_net'),('pipeline_fixed.c','pipeline','')]:
                cmd=[a.zig,'cc','-O2','-std=c11','-fno-strict-aliasing','-DBF_FIXED_ONLY=1']
                if define:cmd.append(define)
                run(cmd+['-c',ROOT/'firmware'/source,'-o',build/(name+'.o')],'compile_'+name+'.log');extra.append(build/(name+'.o'))
        flags=['-O2','-include','string.h','-std=c++17','-DVL_NO_SYSTEMC','-DVERILATOR','-DBF_FIXED_ONLY=1','-I'+str(obj),'-I'+str(vh),'-I'+str(vh/'vltstd')]
        if a.bridge:flags.append('-DBF_WITH_BRIDGE')
        run([a.zig,'c++',*flags,*sorted(obj.glob('*.cpp')),vh/'verilated.cpp',vh/'verilated_threads.cpp',cpp,*extra,'-o',exe],'compile.log')
        bm.write_text(json.dumps(dict(sources=compile_hashes,sha256=sha(exe)),indent=2),encoding='utf-8')
    if a.stage=='fullchain':run([exe,pkg/'model.bfb',inputs,out,str(a.latency),*a.cases],'run.log')
    else:
        for case in a.cases:
            cmd=[exe,pkg/'model.bfb',inputs/(case+'.rgb'),inputs/(case+'.words'),out/(case+'.json')]
            if a.upload_rgb:cmd.append('upload_rgb')
            run(cmd,case+'.log',3600)
    assert hashes=={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in src},'Source/input drift'
    (out/'manifest.json').write_text(json.dumps(dict(passed=True,stage=a.stage,bridge=a.bridge,upload_rgb=a.upload_rgb,
        scope='BEHAVIORAL_MEMORY_NOT_PHYSICAL_DDR_OR_BOARD',sources=hashes,commands=commands,cases=a.cases,
        executable_sha256=sha(exe)),indent=2)+'\n',encoding='utf-8');print(out,flush=True)
def sha_text(s):return hashlib.sha256(s.encode()).hexdigest()[:12]
if __name__=='__main__':main()
