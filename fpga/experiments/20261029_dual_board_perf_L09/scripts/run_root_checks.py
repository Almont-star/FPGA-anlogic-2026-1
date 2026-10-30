"""Run host/flash/protocol checks only. No serial port or board is opened."""
from pathlib import Path
import argparse,datetime,hashlib,json,subprocess,sys,time
r=Path(__file__).resolve().parents[1]
a=argparse.ArgumentParser();a.add_argument('--gcc',default='C:/Program Files/mingw64/bin/gcc.exe');args=a.parse_args()
out=r/'tests/root_checks';out.mkdir(parents=True,exist_ok=True)
fw=r/'extracted/fpga2/firmware';exe=out/'test_flash.exe'
commands=[('shared_flash_layout',[sys.executable,str(r/'scripts/generate_flash_layout.py'),'--check']),('flash_compile',[args.gcc,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-DL06_FLASH_TEST','-I',str(fw),str(r/'tests/test_flash.c'),str(fw/'l06_flash.c'),'-o',str(exe)]),('flash_memory_mock',[str(exe)]),('host_flash_unit',[sys.executable,str(r/'tests/test_host_flash.py')]),('uart_transport_unit',[sys.executable,str(r/'tests/test_uart_recovery.py')]),('result_protocol_unit',[sys.executable,str(r/'tests/test_result_protocol.py')])]
results=[]
for name,cmd in commands:
 start=time.monotonic();p=subprocess.run(cmd,capture_output=True,text=True,timeout=180)
 (out/(name+'.log')).write_text(p.stdout+p.stderr,encoding='utf8')
 results.append({'name':name,'passed':p.returncode==0,'command':cmd,'elapsed_seconds':time.monotonic()-start})
 print(name+': '+('PASS' if p.returncode==0 else 'FAIL'),flush=True)
 if p.returncode:break
sources=[fw/'l06_flash.c',fw/'l06_flash.h',fw/'l06_flash_layout.h',r/'config/flash_partition.json',r/'scripts/generate_flash_layout.py',r/'host/model_flash.py',r/'host/result_protocol.py',r/'tests/test_flash.c',r/'tests/test_host_flash.py',r/'tests/test_uart_recovery.py',r/'tests/test_result_protocol.py']
report={'passed':len(results)==len(commands) and all(c['passed'] for c in results),'scope':'native memory Flash mock plus host/protocol oracles; not RTL, COM, or board proof','time_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'tests':results,'sources':{str(p.relative_to(r)).replace('\\','/'):hashlib.sha256(p.read_bytes()).hexdigest() for p in sources}}
(out/'summary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
raise SystemExit(0 if report['passed'] else 1)
