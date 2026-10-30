"""Run offline integer/geometry contracts. No board I/O or RTL claims."""
from pathlib import Path
import hashlib,json,subprocess,sys,time
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'ai_model/validation_logs'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 OUT.mkdir(exist_ok=True);records=[]
 scripts=['ai_model/prepare_l06.py','tests/ai_model_geometry.py','tests/ai_model_wire.py','tests/ai_model_layers.py','tests/ai_model_postprocess.py','tests/ai_model_contract.py']
 frozen={str(p.relative_to(ROOT)):sha(p) for p in (ROOT/'extracted/fpga2/firmware').glob('*') if p.is_file()}
 for relative in scripts:
  p=ROOT/relative;start=time.monotonic();log=OUT/(p.stem+'.log')
  with log.open('w',encoding='utf8') as output:
   process=subprocess.run([sys.executable,str(p)],stdout=output,stderr=subprocess.STDOUT)
  record={'script':relative,'script_sha256':sha(p),'passed':process.returncode==0,'exit_code':process.returncode,'elapsed_seconds':round(time.monotonic()-start,3),'log':str(log.relative_to(ROOT))}
  records.append(record);print(relative,'PASS' if record['passed'] else 'FAIL',record['elapsed_seconds'],'s',flush=True)
  if not record['passed']:break
 assert frozen=={str(p.relative_to(ROOT)):sha(p) for p in (ROOT/'extracted/fpga2/firmware').glob('*') if p.is_file()},'Production source changed during validation'
 report={'status':'PASS' if len(records)==len(scripts) and all(r['passed'] for r in records) else 'FAIL','scope':'OFFLINE_CPU_INTEGER_REFERENCE_ONLY','model_sha256':sha(ROOT/'ai_model/model.bfb'),'native_dll_sha256':sha(ROOT/'ai_model/l06_native.dll'),'firmware_source_hashes':frozen,'tests':records}
 (ROOT/'ai_model/native_validation_run.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
 if report['status']!='PASS':raise SystemExit(1)
if __name__=='__main__':main()
