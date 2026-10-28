"""Offline tooling smoke only, not a camera accuracy experiment or board test."""
from pathlib import Path
import argparse,datetime,hashlib,json,shutil,subprocess,sys
ROOT=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--zig',type=Path,required=True);a=ap.parse_args()
    stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ')
    work=ROOT/'build/r15_tools_smoke'/stamp;work.mkdir(parents=True,exist_ok=False);commands=[]
    def run(cmd,log,success=True):
        cmd=[str(x) for x in cmd];p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True,encoding='utf-8',errors='replace')
        (work/log).write_text(p.stdout+p.stderr,encoding='utf-8');commands.append(dict(command=cmd,returncode=p.returncode,expected_success=success))
        assert (p.returncode==0)==success,(cmd,work/log)
    src=ROOT/'models/deploy/exp7_int8_v1/board_vectors'
    for name in ['wangyao','zhoujinhao']:
        d=work/'enroll'/name;d.mkdir(parents=True);shutil.copy2(src/('registered_'+name+'.png'),d/'sample.png')
    package=work/'package'
    run([sys.executable,ROOT/'tools/prepare_fixed_identity.py','--zig',a.zig,'--enroll-dir',work/'enroll','--out',package],'enrollment.log')
    meta=json.loads((package/'deployment.json').read_text(encoding='utf-8'));assert meta['identity_ids']=={'wangyao':2,'zhoujinhao':3}
    assert len(meta['gallery_sources'])==2 and len(json.loads((package/'board_vectors/manifest.json').read_text())['cases'])==5
    inputs=work/'inputs';inputs.mkdir()
    for name in ['unknown','no_face']:shutil.copy2(src/(name+'.png'),inputs/(name+'.png'))
    labels=work/'labels.csv';labels.write_text('file,has_face,identity\nunknown.png,1,unknown\nno_face.png,0,\n',encoding='utf-8')
    run([sys.executable,ROOT/'tools/evaluate_fixed_offline.py','--model',package/'model.bfb','--input-dir',inputs,'--labels',labels,'--out',work/'evaluation'],'evaluation.log')
    r=json.loads((work/'evaluation/recommendation.json').read_text(encoding='utf-8'));assert r['recommended'] is None and r['positive']==0
    shutil.copy2(src/'registered_wangyao.png',inputs/'leaked.png');labels.write_text('file,has_face,identity\nleaked.png,1,wangyao\n',encoding='utf-8')
    run([sys.executable,ROOT/'tools/evaluate_fixed_offline.py','--model',package/'model.bfb','--input-dir',inputs,'--labels',labels,'--out',work/'must_fail_leak'],'leak_rejection.log',False)
    assert 'leaked' in (work/'leak_rejection.log').read_text(encoding='utf-8')
    run([sys.executable,ROOT/'host/fixed_board_test.py','--help'],'host_help.log')
    report=dict(passed=True,scope='OFFLINE_TOOLING_SMOKE_NOT_ACCURACY_NOT_BOARD',work=str(work),commands=commands,
        cases=['optional_nonwarning_identity_absent','exact_integer_enrollment','custom_package_golden_generation',
               'negative_only_calibration_returns_no_recommendation','exact_enrollment_leak_rejected','host_help_without_port_access'],
        sources={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in [Path(__file__),ROOT/'tools/prepare_fixed_identity.py',ROOT/'tools/evaluate_fixed_offline.py',ROOT/'host/fixed_evaluation.py',ROOT/'host/fixed_image.py',ROOT/'host/fixed_board_test.py']})
    out=ROOT/'evidence/validation/r15_fixed_identity_20261024/tools_smoke.json';assert not out.exists()
    out.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8');print(out)
if __name__=='__main__':main()
