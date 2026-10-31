"""Compile/run offline fixed-pipeline branch assertions. No board access."""
from pathlib import Path
import argparse,hashlib,json,subprocess
ROOT=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--zig',type=Path,required=True);ap.add_argument('--r16',action='store_true');a=ap.parse_args()
    b=ROOT/('build/r16_fixed_native' if a.r16 else 'build/r15_fixed_native');b.mkdir(parents=True,exist_ok=True)
    out=ROOT/('evidence/validation/r16_identity_fast_20261024' if a.r16 else 'evidence/validation/r15_fixed_identity_20261024');out.mkdir(parents=True,exist_ok=True)
    assert not (out/'native_unit.json').exists(),'Use new version; never overwrite frozen evidence'
    sources=[ROOT/'tests/fixed_pipeline_unit.c',ROOT/'firmware/kernels.c',ROOT/'firmware/pipeline_fixed.c',ROOT/'firmware/bface.h',ROOT/'firmware/accel.h',Path(__file__)]
    hashes={p.relative_to(ROOT).as_posix():sha(p) for p in sources}
    commands=[[str(a.zig),'cc','-O2','-fno-strict-aliasing','-DBF_FIXED_ONLY=1','-Dbf_net=bf_unused_net','-c',str(ROOT/'firmware/kernels.c'),'-o',str(b/'unit_kernels.o')],
              [str(a.zig),'cc','-O2','-fno-strict-aliasing','-DBF_FIXED_ONLY=1',str(ROOT/'tests/fixed_pipeline_unit.c'),str(ROOT/'firmware/pipeline_fixed.c'),str(b/'unit_kernels.o'),'-o',str(b/'pipeline_unit.exe')],
              [str(b/'pipeline_unit.exe')]]
    logs=[]
    for cmd in commands:
        p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True);logs.append(p.stdout+p.stderr);p.check_returncode()
    assert 'FIXED_PIPELINE_UNIT_PASS' in logs[-1]
    assert hashes=={p.relative_to(ROOT).as_posix():sha(p) for p in sources}
    (out/'pipeline_unit.log').write_text('\n'.join(logs),encoding='utf-8')
    (out/'native_unit.json').write_text(json.dumps(dict(passed=True,scope='NATIVE_BRANCH_ASSERTIONS_TEST_STUB_NOT_INFERENCE_OR_BOARD',sources=hashes,commands=commands,binary_sha256=sha(b/'pipeline_unit.exe')),indent=2)+'\n',encoding='utf-8')
    print(logs[-1])
if __name__=='__main__':main()
