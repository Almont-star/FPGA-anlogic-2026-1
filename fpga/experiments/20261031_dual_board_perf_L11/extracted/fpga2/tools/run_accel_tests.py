"""Local Icarus regression. No TD, JTAG, UART, remote inference, or bit generation."""
from pathlib import Path
import argparse,concurrent.futures,datetime,hashlib,json,os,subprocess,time
ROOT=Path(__file__).resolve().parents[1]
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--iverilog-home',required=True);ap.add_argument('--jobs',type=int,default=4);ap.add_argument('--case',default='');ap.add_argument('--case-timeout',type=float,default=1800);ap.add_argument('--max-k',type=int,choices=[512,2048],default=2048);args=ap.parse_args()
    home=Path(args.iverilog_home);iv=home/'bin/iverilog.exe';vvp=home/'bin/vvp.exe'
    tag=datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ')
    out=ROOT/'evidence/accel'/(tag+'_k'+str(args.max_k));out.mkdir(parents=True,exist_ok=False)
    build=ROOT/'build/r13_accelerator';rtl=['bf_cnn_accel.v','bf_accel_mem.v','bf_requant_pipe.v'];inputs=[ROOT/'fpga/rtl'/n for n in rtl]+[ROOT/'fpga/sim/tb_cnn_accel.v']
    before={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs}
    binary=out/'tb_cnn_accel.vvp'
    cp=subprocess.run([str(iv),'-g2012','-s','tb_cnn_accel','-Ptb_cnn_accel.MAX_K='+str(args.max_k),'-o',str(binary)]+[str(p) for p in inputs],cwd=ROOT,capture_output=True,text=True)
    (out/'compile.log').write_text(cp.stdout+cp.stderr);cp.check_returncode()
    manifest=json.loads((build/'vectors/manifest.json').read_text());cases=[x for x in manifest['cases'] if args.case in x['name']]
    vectors={}
    for c in cases:
        for n in ['config.hex','memory.hex','expected.hex']:
            p=build/'vectors'/c['name']/n;vectors[p.relative_to(ROOT).as_posix()]=hashlib.sha256(p.read_bytes()).hexdigest()
    def run(c):
        start=time.monotonic();case=(build/'vectors'/c['name']).relative_to(ROOT).as_posix()
        p=subprocess.run([str(vvp),str(binary),'+CASE='+case],cwd=ROOT,capture_output=True,text=True,timeout=args.case_timeout)
        log=p.stdout+p.stderr;(out/(c['name']+'.log')).write_text(log)
        return dict(case=c['name'],passed=p.returncode==0 and 'tb_cnn_accel PASS' in log,seconds=time.monotonic()-start,log=log[-1600:])
    results=[]
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for res in pool.map(run,cases):
            results.append(res);print(('PASS ' if res['passed'] else 'FAIL ')+res['case'],flush=True)
    assert before=={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in inputs},'source changed during test'
    assert all(hashlib.sha256((ROOT/p).read_bytes()).hexdigest()==h for p,h in vectors.items()),'vector changed during test'
    summary={'scope':'BEHAVIORAL_DDR_OPERATOR_RTL_NOT_FULL_NETWORK_NOT_PHYSICAL_DDR_NOT_BOARD','max_k':args.max_k,'cases':len(results),'passed':sum(r['passed'] for r in results),'inputs':before,'vectors':vectors,'results':results}
    (out/'summary.json').write_text(json.dumps(summary,indent=2));print(out,flush=True)
    if not all(r['passed'] for r in results):raise SystemExit(1)
if __name__=='__main__':main()
