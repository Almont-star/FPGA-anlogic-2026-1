#!/usr/bin/env python3
"""Convert a PNG/JPG sprite or background to little-endian RGB565 bytes.
Usage: python image_to_rgb565.py input.png output.rgb565.bin [--key-magenta]
"""
import argparse, json, struct, zlib
from pathlib import Path
from PIL import Image

p=argparse.ArgumentParser(); p.add_argument('input'); p.add_argument('output'); p.add_argument('--key-magenta',action='store_true'); a=p.parse_args()
im=Image.open(a.input).convert('RGBA'); raw=bytearray()
for r,g,b,alpha in im.getdata():
    if a.key_magenta and alpha < 128: r,g,b=255,0,255
    elif alpha < 128: r,g,b=0,0,0
    px=((r>>3)<<11)|((g>>2)<<5)|(b>>3)
    raw+=struct.pack('<H',px)
Path(a.output).write_bytes(raw)
meta={'format':'RGB565_LE','width':im.width,'height':im.height,'stride_bytes':im.width*2,'bytes':len(raw),'crc32':f'{zlib.crc32(raw):08x}','color_key_rgb565':'f81f' if a.key_magenta else None}
Path(a.output+'.json').write_text(json.dumps(meta,indent=2),encoding='utf-8')
print(json.dumps(meta,ensure_ascii=False))
