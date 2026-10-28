"""Maintainer-only: old/new C parity, NOT inference on the connected host."""
import ctypes as C
import hashlib
import json
from pathlib import Path
import random
import struct
import subprocess
import zlib

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OLD = ROOT / 'baseline/firmware'
if not OLD.exists():OLD = ROOT / 'evidence/history/pre_r9_20261022/firmware'
OUT = ROOT / 'evidence/optimization'


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def library(name, folder):
    dest = ROOT / 'build' / ('lib_' + name + '.so')
    subprocess.run(['gcc', '-std=c11', '-O2', '-shared', '-fPIC',
                    '-fno-strict-aliasing', '-I' + str(folder),
                    str(folder/'kernels.c'), str(folder/'pipeline.c'), '-o', str(dest)], check=True)
    lib = C.CDLL(str(dest))
    lib.bf_validate.argtypes = [C.c_void_p, C.c_uint32]
    lib.bf_net.argtypes = [C.c_void_p, C.c_void_p, C.c_void_p, C.c_void_p]
    lib.bf_run.argtypes = [C.c_void_p]*6
    return lib


def net_blob(rng, h, width, ci, co, kh, kw, stride, pad, groups, fallback):
    oh = (h+2*pad-kh)//stride+1
    ow = (width+2*pad-kw)//stride+1
    size = h*width*ci
    dims = [(0,h,width,ci),(size,oh,ow,co)]
    payload = bytearray(64+2*32+128)
    offsets = []
    nw = co*kh*kw*(ci//groups)
    weights = bytes(rng.randrange(256) for _ in range(nw))
    values = [weights, struct.pack('<%di'%co, *([
        (2147483647 if j%2 else -2147483648) if fallback else rng.randrange(-5000,5001)
        for j in range(co)])), struct.pack('<%di'%co,*([1]*co)),
        struct.pack('<%di'%co,*([25 if fallback else 9]*co))]
    for b in values:
        payload.extend(b'\0'*(-len(payload)%4))
        offsets.append(len(payload)); payload.extend(b)
    struct.pack_into('<16I',payload,0,0x3154454e,1,2,0,1,0,0,1,
                     size+oh*ow*co,64,128,len(payload),0,0,0,0)
    for i,(off,hh,ww,cc) in enumerate(dims):
        struct.pack_into('<8I',payload,64+32*i,off,hh,ww,cc,1,0,0,0)
    struct.pack_into('<15I6i11I',payload,128,1,0,0,1,kh,kw,stride,stride,pad,pad,
                     groups,*offsets,-127,127,0,0,0,0,*([0]*11))
    x=bytes(rng.randrange(256) for _ in range(size))
    return bytes(payload),x,size,oh*ow*co


def run_net(lib, blob, x):
    net=C.create_string_buffer(blob)
    nops,nt=struct.unpack_from('<II',blob,4)
    arena_bytes,toff,ooff=struct.unpack_from('<III',blob,32)
    arena=C.create_string_buffer(arena_bytes)
    inp=C.create_string_buffer(x)
    traces=[]
    @C.CFUNCTYPE(None,C.c_uint32)
    def progress(i):
        out=struct.unpack_from('<I',blob,ooff+(i-1)*128+12)[0]
        off,h,w,c=struct.unpack_from('<4I',blob,toff+out*32)
        traces.append(hashlib.sha256(arena.raw[off:off+h*w*c]).hexdigest())
    assert lib.bf_net(net,arena,inp,progress)==0
    assert len(traces)==nops
    return arena.raw,traces


def main():
    OUT.mkdir(parents=True,exist_ok=True)
    old=library('baseline',OLD);new=library('optimized',ROOT/'firmware')
    rng=random.Random(20261022)
    count=0
    for i in range(240):
        kh=rng.choice([1,3,5,7]);kw=kh
        groups=rng.choice([1,2,4]);ci=groups*rng.choice([1,2,4,8])
        co=groups*rng.choice([1,2,4])
        if i%3==0:co=ci;groups=ci  # depthwise and multiplier-1 cases
        h=rng.randrange(8,13);w=rng.randrange(8,13)
        args=net_blob(rng,h,w,ci,co,kh,kw,rng.choice([1,2]),kh//2,groups,i%7==0)
        a,ta=run_net(old,args[0],args[1]);b,tb=run_net(new,args[0],args[1])
        assert (a,ta)==(b,tb),('random mismatch',i)
        count+=1
    deploy=ROOT/'models/deploy/exp7_int8_v1'
    layers={}
    for name in ['detector','identity']:
        blob=(deploy/(name+'.qnet')).read_bytes()
        inp,toff=struct.unpack_from('<I',blob,12)[0],struct.unpack_from('<I',blob,36)[0]
        _,h,w,c=struct.unpack_from('<4I',blob,toff+inp*32)
        x=bytes(rng.randrange(256) for _ in range(h*w*c))
        _,ta=run_net(old,blob,x);_,tb=run_net(new,blob,x)
        assert ta==tb,(name,'layer mismatch')
        layers[name]={'layers':len(ta),'input_sha256':hashlib.sha256(x).hexdigest(),
                      'output_layer_sha256':tb}
    model=(deploy/'model.bfb').read_bytes();buf=C.create_string_buffer(model)
    assert old.bf_validate(buf,len(model))==new.bf_validate(buf,len(model))==0
    manifest=json.loads((deploy/'board_vectors/manifest.json').read_text())
    cases=[]
    for case in manifest['cases']:
        rgb=Image.open(deploy/'board_vectors'/case['file']).convert('RGB').tobytes()
        assert len(rgb)==384*384*3
        assert hashlib.sha256(rgb).hexdigest()==case['wire_rgb_sha256']
        outputs=[]
        for lib in [old,new]:
            frame=C.create_string_buffer(rgb);arena=C.create_string_buffer(32*1024*1024)
            scratch=C.create_string_buffer(112*112*3);result=(C.c_uint32*32)()
            assert lib.bf_run(buf,frame,arena,scratch,result,None)==0
            outputs.append(list(result))
        assert outputs[0]==outputs[1]==case['words'],('pipeline mismatch',case['file'])
        new.bf_run_verified.argtypes=[C.c_void_p]*6+[C.c_uint32]
        assert new.bf_run_verified(buf,frame,arena,scratch,result,None,zlib.crc32(rgb))==0
        assert list(result)==outputs[1]
        cases.append({'file':case['file'],'passed':True,'words':list(result)})
        print('full pipeline parity PASS',case['file'],flush=True)
    report={'status':'BIT_EXACT_OLD_VS_NEW_NOT_BOARD_TESTED','seed':20261022,
            'random_convolutions':count,'includes_int32_bound_fallback':True,
            'real_network_layer_parity':layers,'golden_cases':cases,
            'model_sha256':sha(deploy/'model.bfb'),
            'firmware_sources':{p.name:sha(p) for p in sorted((ROOT/'firmware').iterdir()) if p.is_file()},
            'baseline_sources':{p.name:sha(p) for p in sorted(OLD.iterdir()) if p.is_file()},
            'test_sha256':sha(Path(__file__)),'board_accessed':False}
    (OUT/'equivalence.json').write_text(json.dumps(report,indent=2)+'\n')
    print('optimization parity PASS: 240 random convolutions, 81+97 real layers, 6 pipelines')


if __name__=='__main__':main()
