"""Build L06 board firmware; never access a board or invoke TD."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess,tempfile,sys
ROOT=Path(__file__).resolve().parents[1]
FW=ROOT/'extracted/fpga2/firmware'
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--zig',required=True,type=Path);ap.add_argument('--fused-preprocess',action='store_true');ap.add_argument('--accel-opt',choices=['O2','Oz'],default='O2');ap.add_argument('--lto',action='store_true');a=ap.parse_args();zig=a.zig.resolve()
 assert subprocess.check_output([str(zig),'version'],text=True).strip()=='0.13.0'
 subprocess.run([sys.executable,str(ROOT/'scripts/generate_flash_layout.py'),'--check'],check=True)
 out=ROOT/'ai_model/build';out.mkdir(parents=True,exist_ok=True)
 common=[str(zig),'cc','-target','riscv32-freestanding','-mcpu=baseline_rv32+m-a-c-d-f','-mabi=ilp32','-mno-relax']
 if a.lto:common+=['-flto','-Oz']
 flags=['-ffreestanding','-fno-builtin','-fno-strict-aliasing','-ffunction-sections','-fdata-sections','-msmall-data-limit=0','-Wall','-Wextra','-Werror','-Wno-empty-body','-Wno-misleading-indentation','-Oz','-DL08_FUSED_PREPROCESS='+str(int(a.fused_preprocess)),'-I'+str(FW)]
 units=['start','main','kernels','pipeline','runtime','accel','l06_image','l06_result','l06_flash','l08_profile','l08_preprocess'];commands=[]
 with tempfile.TemporaryDirectory(prefix='compile_',dir=out,delete=False) as tmp:
  work=Path(tmp).resolve();objects=[]
  for unit in units:
   src=FW/(unit+('.S' if unit=='start' else '.c'));obj=work/(unit+'.o')
   options=[] if unit=='start' else flags+(['-'+a.accel_opt] if unit in ('accel',) else [])+['-fstack-usage']
   cmd=common+options+['-c',str(src),'-o',str(obj)];commands.append(cmd);subprocess.run(cmd,check=True);objects.append(str(obj))
  (out/'assembly').mkdir(exist_ok=True)
  inventory=[]
  for obj in objects:
   blob=Path(obj).read_bytes()
   if blob[:4]!=b'\x7fELF':continue
   eh=struct.unpack_from('<16sHHIIIIIHHHHHH',blob);ss=[struct.unpack_from('<10I',blob,eh[6]+i*eh[11]) for i in range(eh[12])]
   names=ss[eh[13]];strings=blob[names[4]:names[4]+names[5]]
   for s in ss:
    if s[2]&2:
     name=strings[s[0]:strings.find(b'\0',s[0])].decode();inventory.append({'unit':Path(obj).stem,'section':name,'bytes':s[5]})
  (work/'allocated_sections.json').write_text(json.dumps(inventory,indent=2)+'\n')
  print('Object workspace: '+str(work),flush=True)
  for unit in units:
   if unit=='start':continue
   src=FW/(unit+'.c');options=flags+(['-'+a.accel_opt] if unit in ('accel',) else []);subprocess.run([x for x in common if x!='-flto']+options+['-S',str(src),'-o',str(out/'assembly'/(unit+'.s'))],check=True)
  elf=out/'firmware.elf';cmd=common+['-nostdlib','-Wl,--gc-sections,-T,'+str(FW/'link.ld')]+objects+['-o',str(elf)];commands.append(cmd);subprocess.run(cmd,check=True)
  e=elf.read_bytes();assert e[:7]==b'\x7fELF\x01\x01\x01';h=struct.unpack_from('<16sHHIIIIIHHHHHH',e);assert h[2]==243 and h[4]==0 and h[7]==0
  data=bytearray(32768);end=memory_end=0
  for i in range(h[10]):
   typ,off,va,pa,fs,ms,fl,al=struct.unpack_from('<IIIIIIII',e,h[5]+i*h[9])
   if typ!=1 or not ms:continue
   if va+ms>=24576 or fs>ms or off+fs>len(e):raise RuntimeError('Firmware/BSS exceeds24KiB;8KiB stack reserved')
   data[va:va+fs]=e[off:off+fs];end=max(end,va+fs);memory_end=max(memory_end,va+ms)
  (out/'firmware.hex').write_text(''.join('%08x\n'%v for v in struct.unpack('<8192I',data)),encoding='ascii',newline='\n')
  (out/'firmware.bin').write_bytes(data[:end]);stack=''.join(p.read_text() for p in work.glob('*.su'));(out/'stack_usage.txt').write_text(stack)
  manifest={'status':'COMPILED_ONLY_NOT_RTL_OR_BOARD_PROOF','abi':5,'fused_preprocess':a.fused_preprocess,'compiler':'Zig0.13.0','bram_words':8192,'binary_bytes':end,'firmware_bss_bytes':memory_end,'reserved_stack_bytes':8192,'firmware_hex_sha256':hashlib.sha256((out/'firmware.hex').read_bytes()).hexdigest(),'sources':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [FW/(u+('.S' if u=='start' else '.c')) for u in units]+sorted(FW.glob('*.h'))+[FW/'link.ld']},'commands':commands}
  manifest['accel_optimization']=a.accel_opt
  manifest['link_time_optimization']=a.lto
  subprocess.run([sys.executable,str(ROOT/'ai_model/audit_stack.py')],check=True)
  manifest['build_inputs']={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in [Path(__file__), ROOT/'ai_model/audit_stack.py',ROOT/'scripts/generate_flash_layout.py',ROOT/'config/flash_partition.json']}
  manifest['stack_audit_sha256']=hashlib.sha256((out/'stack_audit.json').read_bytes()).hexdigest()
  manifest['conservative_stack_bound']=json.loads((out/'stack_audit.json').read_text())['main_worst_case_bytes']
  (out/'build.json').write_text(json.dumps(manifest,indent=2)+'\n');print(json.dumps({k:v for k,v in manifest.items() if k not in ('sources','commands')}))
if __name__=='__main__':main()
