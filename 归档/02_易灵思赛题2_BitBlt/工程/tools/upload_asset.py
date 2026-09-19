#!/usr/bin/env python3
"""Send a converted RGB565 file over UART.
The board loader protocol is: magic ASST, DDR address, byte count, CRC32, data.
Requires: pip install pyserial. Usage: python upload_asset.py COM5 image.bin
"""
import argparse, struct, zlib
from pathlib import Path
try: import serial
except ImportError: raise SystemExit('请先在电脑执行: pip install pyserial')
p=argparse.ArgumentParser();p.add_argument('port');p.add_argument('asset');p.add_argument('--addr',type=lambda x:int(x,0),default=0x00300000);p.add_argument('--baud',type=int,default=115200);a=p.parse_args()
data=Path(a.asset).read_bytes(); header=struct.pack('<4sIII',b'ASST',a.addr,len(data),zlib.crc32(data)&0xffffffff)
with serial.Serial(a.port,a.baud,timeout=5) as s:
    s.write(header+data); s.flush(); print('已发送',len(data),'字节，板端应回传 ACK。')
