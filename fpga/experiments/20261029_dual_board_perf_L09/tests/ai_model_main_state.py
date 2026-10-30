"""Run actual production main.c state/CRC/error branches with injected MMIO/clock.
Only clock CSR, physical UART byte primitives, address map and link byte sink
are hooked. Real production CRC, image geometry, result encoder and model
validation remain linked. CNN outputs are injected: not joint RTL evidence.
"""
from pathlib import Path
import argparse,hashlib,json,re,subprocess
ROOT=Path(__file__).resolve().parents[1];FW=ROOT/'extracted/fpga2/firmware'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--gcc',default='gcc');a=ap.parse_args()
 out=ROOT/'tests/main_state_unit';out.mkdir(exist_ok=True);src=(FW/'main.c').read_text()
 hooks={
  r'^#define MMIO\(a\).*$':'#define MMIO(a) (*test_mmio(a))',
  r'^#define BUNDLE .*$':'#define BUNDLE test_bundle',
  r'^#define FRAME .*$':'#define FRAME test_frame',
  r'^#define WIRE .*$':'#define WIRE test_wire',
  r'^#define SCRATCH .*$':'#define SCRATCH test_scratch',
  r'^#define ARENA .*$':'#define ARENA test_arena',
  r'^static uint64_t cycles\(void\).*$':'static uint64_t cycles(void){return test_clock;}',
  r'^static uint32_t cycle32\(void\).*$':'static uint32_t cycle32(void){return (uint32_t)test_clock;}',
  r'^static int getbyte\(.*$':'static int getbyte(uint8_t *v,uint32_t t){return test_getbyte(v,t);}',
  r'^static void putbyte\(.*$':'static void putbyte(uint8_t b){test_putbyte(b);}',
  r'^static void linkbyte\(.*$':'static void linkbyte(uint8_t b){test_linkbyte(b);}',
 }
 for pattern,replacement in hooks.items():
  src,n=re.subn(pattern,replacement,src,flags=re.M);assert n==1,(pattern,n)
 inc=out/'main_under_test.inc';inc.write_text(src,encoding='utf8',newline='\n')
 sources=[ROOT/'tests/ai_model_main_state.c',FW/'kernels.c',FW/'l06_image.c',FW/'l06_result.c']
 exe=out/'main_state.exe';cmd=[a.gcc,'-std=c11','-O2','-fno-strict-aliasing','-DL06_NATIVE_ORACLE=1','-I'+str(FW),'-I'+str(out),*[str(p) for p in sources],'-o',str(exe)]
 subprocess.run(cmd,check=True,timeout=60);result=subprocess.run([str(exe),str(ROOT/'ai_model/model.bfb')],check=True,text=True,capture_output=True,timeout=60)
 names=[line[5:] for line in result.stdout.splitlines() if line.startswith('PASS ')];assert len(names)==13,result.stdout
 (out/'run.log').write_text(result.stdout,encoding='utf8')
 report={'status':'PASS','scope':'PRODUCTION_MAIN_C_BRANCHES_WITH_INJECTED_CLOCK_MMIO_UART_AND_CNN_NOT_RTL','model_sha256':sha(ROOT/'ai_model/model.bfb'),'sources':{str(p.relative_to(ROOT)):sha(p) for p in sources+[FW/'main.c',Path(__file__)]},'hooked_source_sha256':sha(inc),'hooks':hooks,'command':cmd,'executable_sha256':sha(exe),'cases':[{'name':n,'passed':True} for n in names],'not_covered':['real cycle CSR or wall-clock timeout duration','GPIO/return UART electrical or cycle-level handshakes','actual hardware CNN execution or DDR timing','production flash cold boot and reset phase races']}
 (ROOT/'tests/ai_model_main_state.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8');print(result.stdout,end='');print('PASS production main C state regressions:',len(names))
if __name__=='__main__':main()
