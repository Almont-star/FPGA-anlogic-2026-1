"""Generate the board-side view of the shared, reviewed flash layout."""
from pathlib import Path
import argparse,json
r=Path(__file__).resolve().parents[1]
p=json.loads((r/'config/flash_partition.json').read_text())
keys={'flash_capacity':'L06_FLASH_CAPACITY','partition_base':'L06_FLASH_BASE','partition_span':'L06_FLASH_SPAN','model_offset':'L06_MODEL_OFFSET','erase_bytes':'L06_FLASH_ERASE_BYTES','page_bytes':'L06_FLASH_PAGE_BYTES','header_bytes':'L06_FLASH_HEADER_BYTES','header_magic':'L06_FLASH_MAGIC','format':'L06_FLASH_FORMAT','model_abi':'L06_MODEL_ABI','model_generation':'L06_MODEL_GENERATION'}
lines=['/* Generated from config/flash_partition.json; edit that file and regenerate. */','#ifndef L06_FLASH_LAYOUT_H','#define L06_FLASH_LAYOUT_H']
for key,name in keys.items():lines.append(f'#define {name} 0x{p[key]:08x}u')
lines.append('#define L06_JEDEC_SUPPORTED(id) ('+' || '.join(f'(id)==0x{i:06x}u' for i in p['jedec_allowlist'])+')')
lines+=['#endif','']
text='\n'.join(lines);dest=r/'extracted/fpga2/firmware/l06_flash_layout.h'
a=argparse.ArgumentParser();a.add_argument('--check',action='store_true');args=a.parse_args()
if args.check:
 if not dest.exists() or dest.read_text()!=text:raise SystemExit('Flash layout header is stale; regenerate before compiling')
 print('PASS generated flash layout matches shared JSON')
else:dest.write_text(text,encoding='ascii',newline='\n');print(dest)
