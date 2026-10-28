"""r16 actual RTL/full RV32 validation. Offline only, immutable evidence tags.

Uses the unchanged r15 ABI3 model and frozen expected words. DDR is behavioral;
--bridge includes the real CDC RTL, not the vendor DDR controller or board.
"""
from pathlib import Path
import argparse,hashlib,json,os,re,subprocess
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r16_identity_fast_20261024'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--stage',choices=['fullchain','soc'],required=True)
    ap.add_argument('--cases',nargs='+',default=['registered_wangyao'])
    ap.add_argument('--bridge',action='store_true');ap.add_argument('--upload-rgb',action='store_true')
    ap.add_argument('--reuse-build',action='store_true');ap.add_argument('--latency',type=int,default=8)
    ap.add_argument('--tag',required=True);ap.add_argument('--zig',type=Path,required=True)
    ap.add_argument('--revision',choices=['r16','r17'],default='r16')
    a=ap.parse_args()
    if not re.fullmatch('[A-Za-z0-9_-]+',a.tag):ap.error('Unsafe evidence tag')
    out=(ROOT/'evidence/validation/r17_board_parity_20261024' if a.revision=='r17' else OUT)/a.tag;out.mkdir(parents=True,exist_ok=False)
    firmware=ROOT/('build/r17_identity_parity/firmware.hex' if a.revision=='r17' else 'build/r16_identity_fast/firmware.hex')
    vt=ROOT/'build/validation_tools/verilator_5_040/ucrt64';vh=vt/'share/verilator/include'
    env=dict(os.environ,VERILATOR_ROOT=str(vt/'share/verilator'))
    env['PATH']=str(vt/'bin')+';C:/Windows/System32;C:/Windows'
    pkg=ROOT/'models/deploy/r15_fixed_demo_v1';inputs=pkg/'board_vectors'
    if a.stage=='fullchain':
        rtl=[ROOT/'fpga/rtl'/x for x in ['bf_cnn_accel.v','bf_accel_mem.v','bf_requant_pipe.v']]
        cpp=ROOT/'tools/validation/r13_full_chain.cpp';top='bf_cnn_accel'
        src=[*rtl,cpp,*[ROOT/'firmware'/x for x in ['kernels.c','pipeline_fixed.c','bface.h','accel.h']]]
        src += [ROOT/'evidence/history/pre_r16_opt_20261024/firmware'/x for x in ['kernels.c','pipeline_fixed.c','bface.h','accel.h']]
        genflags=['-GMAX_K=512']
    else:
        rtl=[*sorted((ROOT/'fpga/rtl').glob('*.v')),ROOT/'third_party/picorv32/picorv32.v']
        top='bface_soc_bridge' if a.bridge else 'bface_soc'
        if a.bridge:rtl.append(ROOT/'fpga/sim/bface_soc_bridge.v')
        cpp=ROOT/'tools/validation/r13_soc_full.cpp'
        src=[*rtl,cpp,firmware,ROOT/'tools/validation/r14_bridge_backend.hpp']
        genflags=['-GFIRMWARE="'+firmware.as_posix()+'"']
    src += [Path(__file__),pkg/'model.bfb',inputs/'manifest.json']
    for case in a.cases:src += [inputs/(case+'.rgb'),inputs/(case+'.words')]
    hashes={p.relative_to(ROOT).as_posix():sha(p) for p in src}
    compile_hashes={k:v for k,v in hashes.items() if not k.startswith('models/')}
    signature=hashlib.sha256((json.dumps(compile_hashes,sort_keys=True)+top).encode()).hexdigest()[:12]
    build=ROOT/'build/validation_r16'/a.stage/signature;build.mkdir(parents=True,exist_ok=True)
    obj=build/'obj_dir';commands=[]
    def run(cmd,log,timeout=2400):
        cmd=[str(x) for x in cmd];commands.append(cmd);print('RUN',cmd[:6],flush=True)
        with (out/log).open('w',encoding='utf-8') as f:
            p=subprocess.run(cmd,cwd=ROOT,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
        if p.returncode:raise RuntimeError('Failed '+str(out/log)+' exit '+str(p.returncode))
    exe=build/'simulation.exe';bm=build/'binary_manifest.json'
    if a.reuse_build:
        m=json.loads(bm.read_text());assert m['sources']==compile_hashes and m['sha256']==sha(exe),'Stale binary'
    else:
        run([vt/'bin/verilator_bin.exe','--cc','--top-module',top,'--Mdir',obj,'-Wno-fatal',*genflags,*rtl],'generate.log')
        extra=[]
        if a.stage=='fullchain':
            # Frozen pre-r16 pipeline is the independent preprocessing oracle;
            # new preprocessing is tested separately native + actual RV32.
            frozen=ROOT/'evidence/history/pre_r16_opt_20261024/firmware'
            for source,name,define in [('kernels.c','reference','-Dbf_net=bf_reference_net'),('pipeline_fixed.c','pipeline','')]:
                cmd=[a.zig,'cc','-O2','-std=c11','-fno-strict-aliasing','-DBF_FIXED_ONLY=1']
                if define:cmd.append(define)
                run(cmd+['-c',frozen/source,'-o',build/(name+'.o')],'compile_'+name+'.log')
                extra.append(build/(name+'.o'))
        flags=['-O2','-include','string.h','-std=c++17','-DVL_NO_SYSTEMC','-DVERILATOR','-DBF_FIXED_ONLY=1','-DBF_BRAM_WORDS=6144',
               '-I'+str(obj),'-I'+str(vh),'-I'+str(vh/'vltstd')]
        if a.bridge:flags.append('-DBF_WITH_BRIDGE')
        run([a.zig,'c++',*flags,*sorted(obj.glob('*.cpp')),vh/'verilated.cpp',vh/'verilated_threads.cpp',cpp,*extra,'-o',exe],'compile.log')
        bm.write_text(json.dumps(dict(sources=compile_hashes,sha256=sha(exe)),indent=2),encoding='utf-8')
    if a.stage=='fullchain':run([exe,pkg/'model.bfb',inputs,out,str(a.latency),*a.cases],'run.log')
    else:
        for case in a.cases:
            cmd=[exe,pkg/'model.bfb',inputs/(case+'.rgb'),inputs/(case+'.words'),out/(case+'.json')]
            if a.upload_rgb:cmd.append('upload_rgb')
            run(cmd,case+'.log',3600)
    assert hashes=={p.relative_to(ROOT).as_posix():sha(p) for p in src},'Source/input drift'
    (out/'manifest.json').write_text(json.dumps(dict(passed=True,stage=a.stage,bridge=a.bridge,upload_rgb=a.upload_rgb,
        scope='BEHAVIORAL_MEMORY_NOT_PHYSICAL_DDR_OR_BOARD',cnn_max_k=512,bram_words=6144,debug_report=False,
        sources=hashes,commands=commands,cases=a.cases,executable_sha256=sha(exe)),indent=2)+'\n',encoding='utf-8')
    print(out,flush=True)
if __name__=='__main__':main()
