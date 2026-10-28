"""Local RTL regression using NEW RV32 firmware; no board or TD access."""
from pathlib import Path
import argparse,datetime,hashlib,json,struct,subprocess,sys,time
ROOT=Path(__file__).resolve().parents[1]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--iverilog-home',required=True);ap.add_argument('--fixed-roi',action='store_true');ap.add_argument('--r16',action='store_true');ap.add_argument('--firmware-dir',choices=['r17_identity_parity']);a=ap.parse_args()
 if a.r16 and not a.fixed_roi:ap.error('--r16 requires --fixed-roi')
 home=Path(a.iverilog_home);iv=home/'bin/iverilog.exe';vvp=home/'bin/vvp.exe';build=ROOT/('build/r16_identity_fast' if a.r16 else 'build/r15_fixed_identity' if a.fixed_roi else 'build/r13_accelerator')
 if a.firmware_dir:
  if not (a.r16 and a.fixed_roi):ap.error('r17 uses the r16 fixed/24KiB test profile')
  build=ROOT/'build'/a.firmware_dir
 fm=json.loads((build/'firmware_manifest.json').read_text(encoding='utf-8'))
 assert sha(build/'firmware.hex')==fm['hex_sha256']
 for p,h in fm['sources'].items():assert sha(ROOT/p)==h,('stale firmware',p)
 subprocess.run([sys.executable,str(ROOT/'tools/make_requant_vectors.py')],check=True)
 sys.path.insert(0,str(ROOT/'host'));from protocol import encode
 p=[encode(1,1),encode(7,2),encode(1,3),encode(1,4),encode(5,5),encode(2,6,struct.pack('<I',0)+bytes((i*37+11)&255 for i in range(1000))),encode(6,7,struct.pack('<II',0,1000))]
 p[2]=p[2][:-1]+bytes([p[2][-1]^1]);b=b''.join(p)
 (build/'fw_packets.hex').write_text(''.join('%02x\n'%x for x in b));(build/'fw_packets_length.txt').write_text(str(len(b)))
 tests=['uart','cache','cache_timeout','line_arbiter','requant_pipe','ddr_bridge','boot_report','firmware']
 if a.r16:tests+=['firmware_debug']
 rtl=list((ROOT/'fpga/rtl').glob('*.v'))+[ROOT/'third_party/picorv32/picorv32.v']
 sources=rtl+[ROOT/'fpga/sim'/('tb_'+('firmware' if t=='firmware_debug' else t)+'.v') for t in tests]+[build/'firmware.hex',build/'firmware_manifest.json',ROOT/'build/r13_accelerator/requant_vectors.hex',build/'fw_packets.hex',Path(__file__)]
 before={p.relative_to(ROOT).as_posix():sha(p) for p in sources}
 out=ROOT/'evidence/accel'/('integration_'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%SZ'));out.mkdir(parents=True)
 results=[]
 for t in tests:
  top='firmware' if t=='firmware_debug' else t
  bench=ROOT/'fpga/sim'/('tb_'+top+'.v')
  if top=='firmware':
   text=bench.read_text();diag=int(not a.r16 or t=='firmware_debug')
   params=f'bface_soc #(.FIRMWARE("{build.relative_to(ROOT).as_posix()}/firmware.hex"),.ENABLE_DEBUG_REPORT({diag})'
   if not a.r16:params+=',.BRAM_WORDS(8192),.CNN_MAX_K(2048)'
   text=text.replace('bface_soc #(.UART_DIV(DIV)',params+',.UART_DIV(DIV)')
   text=text.replace('build/r13_accelerator/fw_packets',build.relative_to(ROOT).as_posix()+'/fw_packets')
   if a.fixed_roi:text=text.replace('received[12]!=2','received[12]!=3')
   if a.r16:
    import re
    text=re.sub(r'\b(6144|8192)\b',lambda m:{'6144':'4096','8192':'6144'}[m[0]],text)
    if not diag:
     begin=text.index('  if(dut.debug_mode)$fatal(1,"normal traffic selected debug mode");')
     end=text.index('  @(negedge clk);rst=0;',begin)
     text=text[:begin]+'''  if(dut.debug_mode)$fatal(1,"unexpected debug mode");
  @(negedge clk);rx=0;repeat(60000)@(negedge clk);rx=1;
  repeat(160000)@(negedge clk);
  if(count!=response_at||dut.debug_mode||fault)$fatal(1,"production BREAK must not emit snapshots");
'''+text[end:]
     text=text.replace('BREAK snapshot reset/reboot','production diagnostics OFF BREAK isolation reset/reboot')
   bench=out/('tb_'+t+'_generated.v');bench.write_text(text,encoding='utf-8')
  start=time.monotonic();binary=out/('tb_'+t+'.vvp');cmd=[str(iv),'-g2012','-s','tb_'+top,'-o',str(binary),str(bench)]+[str(p) for p in rtl]
  p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True);(out/(t+'_compile.log')).write_text(p.stdout+p.stderr);p.check_returncode()
  try:
   p=subprocess.run([str(vvp),str(binary)],cwd=ROOT,capture_output=True,text=True,timeout=1200);log=p.stdout+p.stderr;passed=p.returncode==0 and 'tb_'+top+' PASS' in log
  except subprocess.TimeoutExpired as e:log=str(e);passed=False
  (out/(t+'_run.log')).write_text(log);results.append(dict(test=t,passed=passed,seconds=time.monotonic()-start));print(('PASS ' if passed else 'FAIL ')+t,flush=True)
 assert before=={p.relative_to(ROOT).as_posix():sha(p) for p in sources},'sources changed during run'
 report=dict(scope='MODULE_AND_ACTUAL_RV32_FIRMWARE_WITH_BEHAVIORAL_DDR_NOT_FULL_NETWORK_OR_BOARD',fixed_roi=a.fixed_roi,r16=a.r16,firmware_directory=build.relative_to(ROOT).as_posix(),tests=results,sources=before,passed=all(r['passed'] for r in results))
 (out/'summary.json').write_text(json.dumps(report,indent=2));print(out)
 if not report['passed']:raise SystemExit(1)
if __name__=='__main__':main()
