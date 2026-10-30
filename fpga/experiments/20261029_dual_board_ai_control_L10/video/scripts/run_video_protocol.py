"""Icarus checks for the L06 VIDEO transport/result/display contract."""
from pathlib import Path
import hashlib,json,subprocess,datetime
ROOT=Path(__file__).resolve().parents[1]
import argparse
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--out', type=Path, default=ROOT/'tests/results/protocol_v4')
args=parser.parse_args()
OUT=args.out.resolve()
OUT.mkdir(parents=True,exist_ok=True)
TESTS=['tb_video_result_v4','tb_video_transaction_v4','tb_video_overlay_v4','tb_video_golden_v4','tb_video_retention_L08','tb_video_coherence_L08']
def generate_golden():
    vectors=json.loads((ROOT.parent/'tests/result_v4_vectors.json').read_text())
    template=(ROOT/'tests/tb_video_golden_v4.v').read_text()
    header=template[:template.index(' initial begin\n')]
    cases=[]
    for name,vector in vectors.items():
        result=vector['result']; raw=bytes.fromhex(vector['hex'])
        # Events have a dedicated independent no-release test in result_v4.
        if raw[7]!=1: continue
        cases += ['  // Independent Python codec vector: '+name,
                  '  rst=0;repeat(3)@(negedge clk);rst=1;repeat(3)@(negedge clk);']
        cases += [f"  p[{i}]=8'h{v:02x};" for i,v in enumerate(raw)]
        cases += [f"  expect_id=32'h{result['frame_id']:08x};expect_crc=32'h{result['pixel_crc']:08x};accept=1;@(negedge clk);accept=0;",
                  '  send;repeat(4)@(negedge clk);']
        fields={'st':'state','ident':'identity','warning':'warning','x':'x','y':'y','w':'width','h':'height','detect':'detection','margin':'margin','ms':'inference_ms','fid':'frame_id'}
        conditions=['count!=1']+[f'{port}!={result[field]}' for port,field in fields.items()]
        conditions += [f"score!==16'h{result['score']&65535:04x}"]
        cases += ['  if('+'||'.join(conditions)+')$fatal(1,"golden '+name+'");']
    tail=template[template.index('  // Every single-bit corruption'):]
    target=OUT/'tb_video_golden_v4.v'
    target.write_text(header+' initial begin\n'+'\n'.join(cases)+'\n'+tail)
    return target
golden=generate_golden()
inputs=[*sorted((ROOT/'rtl').glob('*.v')),*(ROOT/'tests'/(n+'.v') for n in TESTS),golden,Path(__file__),ROOT.parent/'tests/result_v4_vectors.json']
def hashes():return {str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs}
before=hashes();report={'started_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'inputs':before,'tests':[]}
for name in TESTS:
    bench=golden if name=='tb_video_golden_v4' else ROOT/'tests'/(name+'.v')
    response=OUT/(name+'.f');response.write_text('\n'.join(p.as_posix() for p in [bench,*sorted((ROOT/'rtl').glob('*.v'))])+'\n')
    commands=[['C:/iverilog/bin/iverilog.exe','-g2012','-Wall','-Wno-timescale','-s',name,'-o',str(OUT/(name+'.vvp')),'-c',str(response)],['C:/iverilog/bin/vvp.exe',str(OUT/(name+'.vvp'))]]
    passed=True
    for k,command in enumerate(commands):
        run=subprocess.run(command,capture_output=True,text=True,timeout=180)
        text=run.stdout+run.stderr;(OUT/(name+('.compile' if k==0 else '.run')+'.log')).write_text(text)
        if run.returncode or(k==1 and ('PASS '+name) not in text):passed=False;break
    report['tests'].append({'name':name,'passed':passed,'commands':commands});print(name,passed,flush=True)
report['inputs_unchanged']=hashes()==before;report['passed']=len(report['tests'])==len(TESTS) and all(t['passed'] for t in report['tests']) and report['inputs_unchanged']
(OUT/'summary.json').write_text(json.dumps(report,indent=2))
if not report['passed']:raise SystemExit(1)
