"""Prepare offline six-case inputs. NO serial, board access, model change or training."""
from pathlib import Path
from PIL import Image
import json,struct,hashlib
ROOT=Path(__file__).resolve().parents[2]
src=ROOT/'models/deploy/exp7_int8_v1/board_vectors'
out=ROOT/'build/validation_r13_fullchain/inputs';out.mkdir(parents=True,exist_ok=True)
m=json.loads((src/'manifest.json').read_text(encoding='utf-8'))
for c in m['cases']:
 im=Image.open(src/c['file']).convert('RGB');assert im.size==(384,384)
 raw=im.tobytes();assert hashlib.sha256(raw).hexdigest()==c['wire_rgb_sha256']
 tag=Path(c['file']).stem
 (out/(tag+'.rgb')).write_bytes(raw);(out/(tag+'.words')).write_bytes(struct.pack('<32I',*c['words']))
print(out)
