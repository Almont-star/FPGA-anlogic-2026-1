"""Explicit board-only arithmetic regression. Temporary diagnostic graphs,
not face predictions. No host CNN and no JTAG/Flash. Restores production model.
The identical frozen probe bundles exposed r16's negative-even discrepancy.
"""
from pathlib import Path
import argparse,json,struct,sys,zlib
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'host'))
from protocol import Link
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--port',required=True);ap.add_argument('--out',type=Path,required=True)
    a=ap.parse_args();a.out.mkdir(parents=True,exist_ok=False)
    source=ROOT/'evidence/board_debug/r17_parity_20261024/quant_probe'
    production=(ROOT/'models/deploy/r15_fixed_demo_v1/model.bfb').read_bytes()
    raw=(ROOT/'models/deploy/r15_fixed_demo_v1/board_vectors/no_face.rgb').read_bytes()
    h=struct.unpack_from('<32I',production);n=struct.unpack_from('<16I',production,h[5])
    op=struct.unpack_from('<32I',production,h[5]+n[10]);t=struct.unpack_from('<8I',production,h[5]+n[9]+32*op[3])
    def save(name,data):(a.out/name).write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
    import serial
    with serial.Serial(a.port,921600,timeout=.2,write_timeout=10) as p:
        link=Link(p,180);info=struct.unpack('<8I',link.command(1));save('before.json',list(info))
        if info[0]!=3 or info[1]&3!=1:raise RuntimeError('Not healthy ABI3')
        records=[]
        try:
            for shift in (0,2,5):
                bundle=(source/f'shift{shift}_diagnostic.bfb').read_bytes()
                link.upload(2,bundle);link.command(3,struct.pack('<I',len(bundle)),timeout=120)
                link.upload(4,raw);link.command(9,struct.pack('<I',zlib.crc32(raw)))
                result=struct.unpack('<32I',link.command(5))
                actual=list(struct.unpack('<64b',link.command(6,struct.pack('<II',0x1000000+t[0],64))))
                expected=json.loads((source/f'shift{shift}.json').read_text())['expected']
                record=dict(shift=shift,actual=actual,expected=expected,
                    different_channels=[i for i,(x,y) in enumerate(zip(actual,expected)) if x!=y],
                    unused_partial_identity_words=list(result))
                save(f'shift{shift}.json',record);records.append(record)
                print('BOARD_QUANT shift=',shift,'different_channels=',record['different_channels'],flush=True)
        finally:
            link.upload(2,production);link.command(3,struct.pack('<I',len(production)),timeout=120)
            save('after_production_reload.json',list(struct.unpack('<8I',link.command(1))))
        passed=all(not r['different_channels'] for r in records)
        save('summary.json',dict(scope='ACTUAL_BOARD_DIRECTED_ARITHMETIC_NOT_ACCURACY',passed=passed,channels=192,cases=records))
        if not passed:raise RuntimeError('Board requantization mismatch')
if __name__=='__main__':main()
