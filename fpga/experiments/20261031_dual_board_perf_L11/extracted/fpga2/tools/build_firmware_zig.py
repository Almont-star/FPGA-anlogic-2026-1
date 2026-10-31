"""Compile r13 RV32IM firmware with a user-supplied local Zig 0.13 tool. No TD/board access."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess
ROOT=Path(__file__).resolve().parents[1]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--zig',required=True);ap.add_argument('--fixed-roi',action='store_true');ap.add_argument('--out-name',choices=['r13_accelerator','r15_fixed_identity','r16_identity_fast','r17_identity_parity']);a=ap.parse_args()
 name=a.out_name or ('r15_fixed_identity' if a.fixed_roi else 'r13_accelerator')
 optimized=name in ('r16_identity_fast','r17_identity_parity')
 if optimized and not a.fixed_roi:ap.error('r16/r17 requires --fixed-roi')
 out=ROOT/'build'/name;(out/'obj').mkdir(parents=True,exist_ok=True)
 z=str(Path(a.zig).resolve());version=subprocess.check_output([z,'version'],text=True).strip()
 common=[z,'cc','-target','riscv32-freestanding','-mcpu=baseline_rv32+m-a-c-d-f','-mabi=ilp32','-mno-relax']
 flags=['-ffreestanding','-fno-builtin','-fno-strict-aliasing','-ffunction-sections','-fdata-sections','-msmall-data-limit=0','-Wall','-Wextra','-Werror','-Wno-empty-body','-Wno-misleading-indentation','-Oz','-Ifirmware']
 if a.fixed_roi:flags+=['-DBF_FIXED_ONLY=1']
 commands=[]
 def run(cmd):
  commands.append(cmd);p=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True)
  with (out/'compile.log').open('a',encoding='utf-8') as f:f.write(' '.join(cmd)+'\n'+p.stdout+p.stderr)
  p.check_returncode()
 (out/'compile.log').write_text('',encoding='utf-8')
 units=['start','main','kernels','pipeline_fixed' if a.fixed_roi else 'pipeline','runtime','accel']
 for u in units:
  opt=['-O2'] if optimized and u in ('pipeline_fixed','accel') else []
  run(common+(flags+opt if u!='start' else [])+['-c','firmware/'+u+('.S' if u=='start' else '.c'),'-o',str(out/'obj'/f'{u}.o')])
 link='firmware/link_r16.ld' if optimized else 'firmware/link.ld'
 bram_bytes=24576 if optimized else 32768
 run(common+['-nostdlib','-Wl,--gc-sections,-T,'+link]+[str(out/'obj'/f'{u}.o') for u in units]+['-o',str(out/'firmware.elf')])
 e=(out/'firmware.elf').read_bytes();assert e[:7]==b'\x7fELF\x01\x01\x01'
 h=struct.unpack_from('<16sHHIIIIIHHHHHH',e);assert h[2]==243 and h[4]==0 and h[7]==0,'not soft-float, uncompressed RV32 entry0'
 data=bytearray(bram_bytes);end=0;memory_end=0
 for i in range(h[10]):
  typ,off,va,pa,fs,ms,fl,al=struct.unpack_from('<IIIIIIII',e,h[5]+i*h[9])
  if typ!=1 or not ms:continue
  assert va+ms<bram_bytes-8192,'overlaps reserved 8KiB stack'
  assert fs<=ms and off+fs<=len(e)
  data[va:va+fs]=e[off:off+fs];end=max(end,va+fs);memory_end=max(memory_end,va+ms)
 (out/'firmware.bin').write_bytes(data[:end])
 (out/'firmware.hex').write_text(''.join('%08x\n'%v for v in struct.unpack('<'+str(bram_bytes//4)+'I',data)),encoding='ascii')
 manifest=dict(abi=2,elf_machine='RV32IM soft-float no compressed ISA',compiler='Zig '+version,commands=commands,bin_bytes=end,memory_end=memory_end,bram_bytes=bram_bytes,stack_reserved_bytes=8192,bin_sha256=sha(out/'firmware.bin'),hex_sha256=sha(out/'firmware.hex'),sources={p.relative_to(ROOT).as_posix():sha(p) for p in sorted((ROOT/'firmware').iterdir()) if p.is_file()},status='COMPILED_ONLY_NOT_TD_NOT_BOARD')
 manifest['abi']=3 if a.fixed_roi else 2;manifest['fixed_roi']=a.fixed_roi
 (out/'firmware_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8');print(json.dumps({k:manifest[k] for k in ('compiler','bin_bytes','memory_end','status')}))
if __name__=='__main__':main()
