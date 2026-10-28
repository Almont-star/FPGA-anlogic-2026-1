"""Offline RTL test vectors. Native r12 C is the oracle, never a host RUN backend."""
import ctypes as C
import json,struct,random,subprocess,hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'build/r13_accelerator/vectors'
REF=ROOT/'evidence/history/pre_r13_accelerator_20261023/firmware'

def make_case(name,kind=1,h=4,w=5,ci=3,co=16,kh=1,kw=1,sh=1,sw=1,pt=0,pl=0,groups=1,actual=None,error=0,unaligned=False):
    rng=random.Random(name);oh=(h+2*pt-kh)//sh+1;ow=(w+2*pl-kw)//sw+1
    if kind!=1:oh,ow,co=h,w,ci
    k=kh*kw*(ci//groups) if kind==1 else 1;size=h*w*ci;outn=oh*ow*co
    if actual and kind==1:
        o,blob=actual
        weights=blob[o['weights']:o['weights']+co*k]
        biases=list(struct.unpack_from('<'+'i'*co,blob,o['bias']))
        mult=list(struct.unpack_from('<'+'i'*co,blob,o['mult']))
        shift=list(struct.unpack_from('<'+'i'*co,blob,o['shift']))
    else:
        weights=bytes(rng.randrange(256) for _ in range(co*k))
        biases=[rng.randrange(-10000,10000) for _ in range(co)]
        mult=[rng.choice([1,3,1073741824,2147483647]) for _ in range(co)]
        shift=[rng.choice([0,9,30,31,40,62]) for _ in range(co)]
    if error==3:biases[0]=2147483647
    x=bytes(rng.randrange(256) for _ in range(size));b=bytes(rng.randrange(256) for _ in range(size))
    ma,sa,mb,sb=3,1,1073741824,29
    lo,hi=(-127,127) if kind!=3 else (0,6)
    if actual:
        ao=actual[0];lo,hi=ao['lo'],ao['hi'];ma,sa,mb,sb=ao.get('ma',ma),ao.get('sa',sa),ao.get('mb',mb),ao.get('sb',sb)
    # Three tensor descriptors and one op, payload aligned to four bytes.
    net=bytearray(64+96+128)
    offsets=[]
    for payload in [weights,struct.pack('<'+'i'*co,*biases),struct.pack('<'+'i'*co,*mult),struct.pack('<'+'i'*co,*shift)]:
        net.extend(b'\0'*(-len(net)%4));offsets.append(len(net));net.extend(payload)
    struct.pack_into('<16I',net,0,0x3154454e,1,3,0,2,0,0,1,size*2+outn,64,160,len(net),0,0,0,0)
    for i,t in enumerate([(0,h,w,ci),(size,h,w,ci),(size*2,oh,ow,co)]):struct.pack_into('<8I',net,64+i*32,*t,1,0,0,0)
    struct.pack_into('<15I6i11I',net,160,kind,0,1,2,kh,kw,sh,sw,pt,pl,groups,*offsets,lo,hi,ma,sa,mb,sb,*([0]*11))
    p=OUT/name;p.mkdir(parents=True,exist_ok=True)
    if error==0:
        (p/'net.bin').write_bytes(net);(p/'input.bin').write_bytes(x);(p/'second.bin').write_bytes(b)
        subprocess.run([str(ORACLE),str(p/'net.bin'),str(p/'input.bin'),str(p/'second.bin'),str(p/'expected.bin')],check=True)
        expected=(p/'expected.bin').read_bytes()
    else:expected=bytes(outn)
    a=0x100+(1 if unaligned else 0);bb=0x180000+(3 if unaligned else 0);dst=0x300000+(5 if unaligned else 0)
    wa=0x600000;ba=0x780000;mm=ba+co*4;ss=mm+co*4
    cfg=[kind,a,bb,dst,wa,ba,mm,ss,h,w,ci,oh,ow,co,kh,kw,sh,sw,pt,pl,groups,lo&0xffffffff,hi,ma,sa,mb,sb,
         outn,outn*k if kind==1 else 0,0,error,0]
    lines={}
    def insert(addr,data):
        for i,v in enumerate(data):
            p=addr+i;line=lines.setdefault(p//16,bytearray([0x5a]*16));line[p%16]=v
    insert(a,x);insert(bb,b);insert(dst-16,bytes([0x5a])*(outn+32));insert(wa,weights)
    insert(ba,struct.pack('<'+'i'*co,*biases));insert(mm,struct.pack('<'+'i'*co,*mult));insert(ss,struct.pack('<'+'i'*co,*shift))
    p=OUT/name;p.mkdir(parents=True,exist_ok=True)
    (p/'memory.hex').write_text(''.join(f'@{addr:x}\n{int.from_bytes(data,"little"):032x}\n' for addr,data in sorted(lines.items())))
    (p/'config.hex').write_text(''.join(f'{v:08x}\n' for v in cfg))
    (p/'expected.hex').write_text(''.join(f'{v:02x}\n' for v in expected))
    return dict(name=name,kind=kind,input=[h,w,ci],output=[oh,ow,co],mac=cfg[28],expected_error=error,expected_sha256=hashlib.sha256(expected).hexdigest())

def main():
    global ORACLE
    OUT.mkdir(parents=True,exist_ok=True)
    ORACLE=OUT.parent/'r12_reference.exe'
    subprocess.run(['gcc','-O2','-std=c11','-fno-strict-aliasing','-I'+str(REF),str(REF/'kernels.c'),str(ROOT/'tests/accel_native_oracle.c'),'-o',str(ORACLE)],check=True)
    cases=[]
    for n in range(48):
        kind=1 if n<32 else (2 if n<40 else 3);dw=n%3==0;ci=[1,3,16,17,32][n%5];co=ci if dw else [1,4,10,16,19,32][n%6]
        kh=[1,3,5,7][n%4];stride=1+n%2
        cases.append(make_case(f'random_{n:03}',kind=kind,h=7,w=8,ci=ci,co=co,kh=kh,kw=kh,sh=stride,sw=stride,pt=kh//2,pl=kh//2,groups=ci if dw else 1,unaligned=n%4==0))
    for name in ['detector','identity']:
        p=ROOT/'models/deploy/exp7_int8_v1';meta=json.loads((p/(name+'_network.json')).read_text());blob=(p/(name+'.qnet')).read_bytes()
        for i,o in enumerate(meta['operator_metadata']):
            a=meta['tensor_metadata'][o['a']]['shape'];d=meta['tensor_metadata'][o['out']]['shape']
            # Actual parameters and channel shapes; spatial probes are explicitly reduced.
            hh,ww=(7,7) if o.get('kh')==7 else (3,4)
            if d[:2]==[1,1] and o.get('kh')==1:hh,ww=a[:2]
            cases.append(make_case(f'{name}_{i+1:03}_parameter_probe',kind=o['kind'],h=hh,w=ww,ci=a[2],co=d[2],kh=o.get('kh',1),kw=o.get('kw',1),sh=o.get('sh',1),sw=o.get('sw',1),pt=o.get('pt',0),pl=o.get('pl',0),groups=o.get('groups',1),actual=(o,blob)))
    for number in [3,7,77]:
        meta=json.loads((ROOT/'models/deploy/exp7_int8_v1/detector_network.json').read_text());blob=(ROOT/'models/deploy/exp7_int8_v1/detector.qnet').read_bytes()
        o=meta['operator_metadata'][number-1];a=meta['tensor_metadata'][o['a']]['shape'];d=meta['tensor_metadata'][o['out']]['shape']
        cases.append(make_case(f'detector_{number:03}_FULL_SHAPE',h=a[0],w=a[1],ci=a[2],co=d[2],kh=o['kh'],kw=o['kw'],sh=o['sh'],sw=o['sw'],pt=o['pt'],pl=o['pl'],groups=o['groups'],actual=(o,blob)))
    cases.append(make_case('reject_overflow',error=3))
    cases.append(make_case('transport_error',error=4))
    (OUT/'manifest.json').write_text(json.dumps({'scope':'RTL_VECTORS_WITH_R12_NATIVE_C_ORACLE_NOT_BOARD_OR_FULL_NETWORK','cases':cases},indent=2))
    print('vectors',len(cases),OUT)
if __name__=='__main__':main()
