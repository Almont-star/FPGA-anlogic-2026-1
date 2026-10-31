"""Explicit COM6 board diagnostic. NOT acceptance or an inference fallback.

Run a prefix of the committed network, then READ its output via CMD6. Offline
reference files are only compared, never uploaded as activations. Prefix model
is temporary DDR-only; its returned identity is INVALID and deliberately unused.
Always reload the production bundle after diagnostics. No JTAG or Flash access.
"""
from pathlib import Path
import argparse,hashlib,json,struct,sys,time,zlib
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'host'))
from protocol import Link
from bundle import bundle_crc
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--port',required=True);ap.add_argument('--ops',type=int,nargs='+',required=True)
    ap.add_argument('--out',type=Path,required=True);ap.add_argument('--sample',type=int,default=1024)
    a=ap.parse_args();a.out.mkdir(parents=True,exist_ok=False)
    production=(ROOT/'models/deploy/r15_fixed_demo_v1/model.bfb').read_bytes()
    raw=(ROOT/'models/deploy/r15_fixed_demo_v1/board_vectors/no_face.rgb').read_bytes()
    h=struct.unpack_from('<32I',production);n=struct.unpack_from('<16I',production,h[5])
    tt=[struct.unpack_from('<8I',production,h[5]+n[9]+32*i) for i in range(n[2])]
    def save(name,data):(a.out/name).write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
    import serial
    with serial.Serial(a.port,921600,timeout=.2,write_timeout=10) as p:
        link=Link(p,180);info=struct.unpack('<8I',link.command(1));save('before.json',list(info))
        if info[0]!=3 or info[1]&3!=1:raise RuntimeError('Not healthy ABI3')
        link.upload(2,production);link.upload(4,raw);link.command(9,struct.pack('<I',zlib.crc32(raw)))
        records=[]
        try:
            for op in a.ops:
                assert 1<=op<=n[1]
                model=bytearray(production);struct.pack_into('<I',model,h[5]+4,op)
                crc=bundle_crc(model);struct.pack_into('<I',model,12,crc)
                for off,count in [(12,4),(h[5]+4,4)]:link.command(2,struct.pack('<I',off)+model[off:off+count])
                link.command(3,struct.pack('<I',len(model)),timeout=120)
                result=struct.unpack('<32I',link.command(5))
                tindex=struct.unpack_from('<I',model,h[5]+n[10]+128*(op-1)+12)[0];t=tt[tindex]
                expected=(ROOT/f'evidence/board_debug/r17_parity_20261024/reference/no_face_{op:03}.bin').read_bytes()
                size=min(len(expected),a.sample);actual=b''.join(link.command(6,struct.pack('<II',0x1000000+t[0]+off,min(1024,size-off))) for off in range(0,size,1024))
                (a.out/f'op{op:03}.bin').write_bytes(actual)
                diffs=[dict(i=i,actual=x if x<128 else x-256,expected=y if y<128 else y-256) for i,(x,y) in enumerate(zip(actual,expected)) if x!=y]
                record=dict(op=op,tensor=tindex,metadata=t,temporary_model_sha256=hashlib.sha256(model).hexdigest(),
                    temporary_model_crc=crc,invalid_partial_identity_words=list(result),sampled=size,total=len(expected),different_bytes=len(diffs),first_differences=diffs[:32])
                save(f'op{op:03}.json',record);records.append(record);print(json.dumps(record),flush=True)
        finally:
            link.upload(2,production);link.command(3,struct.pack('<I',len(production)),timeout=120)
            save('after_production_reload.json',list(struct.unpack('<8I',link.command(1))))
        save('summary.json',dict(scope='DIAGNOSTIC_PREFIX_INVALID_IDENTITY_NOT_ACCEPTANCE',records=records))
if __name__=='__main__':main()
