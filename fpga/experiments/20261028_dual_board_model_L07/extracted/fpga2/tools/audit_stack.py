"""Report size/stack evidence; does not claim full-network RTL execution."""
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT=Path(__file__).resolve().parents[1]
tc=ROOT/'.tools/sysroot/usr/bin'
elf=ROOT/'build/firmware.elf'
out=ROOT/'evidence/optimization'
out.mkdir(parents=True,exist_ok=True)
nm=subprocess.check_output([str(tc/'riscv64-unknown-elf-nm'),'-n',str(elf)],text=True)
dis=subprocess.check_output([str(tc/'riscv64-unknown-elf-objdump'),'-d',str(elf)],text=True)
(out/'firmware_disassembly.txt').write_text(dis)
end=int(re.search(r'^([0-9a-f]+)\s+\w\s+__bss_end$',nm,re.M)[1],16)
assert end<0x6000
frames=[]
for p in sorted((ROOT/'build/obj').glob('*.su')):
    for line in p.read_text().splitlines():
        location,size,kind=line.split('\t')
        assert kind=='static',('dynamic frame needs separate proof',line)
        frames.append({'location':location,'bytes':int(size),'kind':kind})
# All emitted negative SP-immediate adjustments, including libgcc helpers.
# This is conservative for acyclic paths, not a general recursion proof.
adjustments=[int(x) for x in re.findall(r'\baddi?\s+sp,sp,-(\d+)\b',dis)]
assert sum(adjustments)<8192
r={'scope':'COMPILED_SIZE_AND_STATIC_STACK_EVIDENCE_NOT_FULL_MODEL_STACK_WATERMARK',
   'bram_bytes':32768,'reserved_stack_bytes':8192,'bss_end':end,
   'gap_below_stack_bytes':0x6000-end,'gcc_static_frames':frames,
   'sum_all_gcc_frames_bytes':sum(f['bytes'] for f in frames),
   'sum_all_negative_sp_immediate_adjustments_bytes':sum(adjustments),
   'assumptions':['no interrupts or recursion in current firmware',
                  'progress callback is the leaf MMIO writer; no nested inference',
                  'disassembly retained for helper/prologue inspection'],
   'firmware_sha256':hashlib.sha256((ROOT/'build/firmware.bin').read_bytes()).hexdigest(),
   'disassembly_sha256':hashlib.sha256((out/'firmware_disassembly.txt').read_bytes()).hexdigest()}
(out/'stack.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps({k:v for k,v in r.items() if k!='gcc_static_frames'},indent=2))
