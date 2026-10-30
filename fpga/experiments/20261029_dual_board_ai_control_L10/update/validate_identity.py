"""Offline new-model qualification. Never opens serial/JTAG or writes a board.

Metadata is parsed from the incoming BFB itself. The torch convolution reference
is independent of the C implementation; no old-model golden values are read.
"""
from __future__ import annotations
import argparse
import ast
import types
import ctypes as C
import hashlib
import json
import math
from pathlib import Path
import struct
import subprocess
import sys
import time
import zlib
import numpy as np
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'update/evidence'
INCOMING = ROOT / 'incoming/fpga2'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def crc(data):
    return zlib.crc32(data[16:], zlib.crc32(data[:12]))


def metadata_from_net(net):
    h = struct.unpack_from('<16I', net)
    assert h[0] == 0x3154454e and len(net) == h[11]
    tensors = []
    for i in range(h[2]):
        t = struct.unpack_from('<4Ii3I', net, h[9] + i * 32)
        tensors.append({'offset': t[0], 'shape': list(t[1:4]), 'scale': t[4] / 2**24})
    names = ('kind', 'a', 'b', 'out', 'kh', 'kw', 'sh', 'sw', 'pt', 'pl',
             'groups', 'weights', 'bias', 'mult', 'shift', 'lo', 'hi',
             'ma', 'sa', 'mb', 'sb')
    operators = []
    for i in range(h[1]):
        v = struct.unpack_from('<15I6i11I', net, h[10] + i * 128)
        o = dict(zip(names, v[:21]))
        o['name'] = 'binary_op_%03d' % i
        operators.append(o)
    return {'input': h[3], 'outputs': list(h[4:4+h[7]]),
            'tensor_metadata': tensors, 'operator_metadata': operators,
            'arena_bytes': h[8], 'ops': h[1], 'tensors': h[2]}


def compile_abi3(gcc):
    dll = OUT / 'abi3_identity_reference.dll'
    fw = INCOMING / 'firmware'
    # Only replace the target-only driver header with its one used declaration.
    # Incoming numerical kernel and pipeline code remain unchanged.
    kernel=OUT/"abi3_kernels_native.c"
    original=(fw/"kernels.c").read_text()
    assert original.count('#include "accel.h"')==1
    kernel.write_text(original.replace('#include "accel.h"','int bf_accel_net(const Net*,int8_t*,const int8_t*,BFProgress);'))
    sources = [kernel, fw/'pipeline_fixed.c', ROOT/'ai_model/native_cnn.c']
    command = [str(gcc), '-shared', '-O3', '-fno-strict-aliasing', '-I'+str(fw),
               *map(str, sources), '-o', str(dll)]
    subprocess.run(command, check=True)
    return dll, {'compiler': subprocess.check_output([str(gcc), '--version'], text=True).splitlines()[0],
                 'command': command,
                 'sources': {str(p.relative_to(ROOT)): sha(p.read_bytes()) for p in sources},
                 'dll_sha256': sha(dll.read_bytes())}


def direct_output(native, net, meta, rgb):
    q15, arena = native.infer(net, rgb)
    output = meta['tensor_metadata'][meta['outputs'][0]]
    raw = np.frombuffer(arena, np.int8, 128, output['offset']).copy()
    norm = math.isqrt(int(np.dot(raw.astype(np.int64), raw.astype(np.int64))) << 30)
    assert norm != 0
    expected = np.array([int(v) * 32767 * 32768 // norm if v >= 0 else
                         -((-int(v)) * 32767 * 32768 // norm) for v in raw], dtype=np.int16)
    np.testing.assert_array_equal(q15, expected)
    return raw, q15


def postprocess(bundle, rgb, q15):
    h = struct.unpack_from('<32I', bundle)
    scores = [-32768] * 32
    for i in range(h[7]):
        identity = struct.unpack_from('<I', bundle, h[6]+260*i)[0]
        vector = np.frombuffer(bundle, '<i2', 128, h[6]+260*i+4).astype(np.int64)
        dot = int(np.dot(q15.astype(np.int64), vector))
        score = dot // 32767 if dot >= 0 else -((-dot)//32767)
        scores[identity] = max(scores[identity], score)
    ranked = sorted(range(1,32), key=lambda x: (-scores[x], x))
    who = ranked[0]
    top, margin = scores[who], scores[who]-scores[ranked[1]]
    state, identity, warning = 2, 0, 0
    if top >= h[9] and margin >= h[10]:
        state, identity, warning = 1, who, (h[8] >> who)&1
    gray = (rgb[:,:,0].astype(np.uint32)*77 + rgb[:,:,1].astype(np.uint32)*150 +
            rgb[:,:,2].astype(np.uint32)*29 + 128) >> 8
    quality = (2 if int(np.count_nonzero(gray<=5))*32767 > h[15]*112*112 else 0)
    quality |= (4 if int(np.count_nonzero(gray>=250))*32767 > h[16]*112*112 else 0)
    if quality:
        return {'state': 3, 'identity': 0, 'warning': 0, 'quality': quality,
                'score': 0, 'margin': 0}
    return {'state':state, 'identity':identity, 'warning':warning, 'quality':0,
            'score':top, 'margin':margin}


def samples():
    vectors = ROOT/'extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors'
    for name in ('registered_ai_test', 'registered_wangyao', 'registered_zhoujinhao', 'unknown'):
        candidates = [vectors/(name+'.png')] if name != 'unknown' else sorted(vectors.glob('*unknown*.png'))
        if name == 'unknown' and not candidates:
            candidates = sorted(vectors.glob('*stranger*.png'))
        if not candidates:
            raise FileNotFoundError('No archive unknown fixture')
        path = candidates[0]
        with Image.open(path) as im:
            im = ImageOps.exif_transpose(im).convert('RGB')
            w,h=im.size; side=max(1,math.floor(min(w,h)*.75+.5)); x=(w-side)//2; y=(h-side)//2
            rgb=np.asarray(im.crop((x,y,x+side,y+side)).resize((112,112),Image.Resampling.BILINEAR)).copy()
        yield name, rgb, {'source':str(path.relative_to(ROOT)), 'source_sha256':sha(path.read_bytes()),
                          'crop_ltrb':[x,y,x+side,y+side], 'scope':'historical fixture, not independent accuracy data'}
    for path in sorted((ROOT/'ai_model').glob('wire_*.npy')):
        wire=np.ascontiguousarray(np.load(path), dtype=np.uint8)
        assert wire.shape==(90,160,3)
        rgb=np.asarray(Image.fromarray(wire).crop((46,11,114,79)).resize((112,112), Image.Resampling.BILINEAR)).copy()
        yield path.stem, rgb, {'source':str(path.relative_to(ROOT)), 'source_sha256':sha(path.read_bytes()),
                              'wire_sha256':sha(wire.tobytes()), 'crop_ltrb':[46,11,114,79],
                              'scope':'actual fixed wire ROI, historical synthetic viewport, not camera accuracy data'}
    yy,xx=np.indices((112,112))
    yield 'rgb_ramp', np.stack([(xx*255//111),(yy*255//111),((xx+yy)*255//222)],axis=2).astype(np.uint8), {'source':'synthetic RGB ramp'}
    rng=np.random.default_rng(20261028)
    yield 'seeded_random', rng.integers(0,256,(112,112,3),dtype=np.uint8), {'source':'numpy RNG seed 20261028'}
    yield 'black', np.zeros((112,112,3),np.uint8), {'source':'synthetic exposure gate'}
    yield 'white', np.full((112,112,3),255,np.uint8), {'source':'synthetic exposure gate'}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--gcc',type=Path,default=Path('C:/Program Files/mingw64/bin/gcc.exe'))
    ap.add_argument('--skip-integrated',action='store_true',help='intermediate reference qualification only')
    a=ap.parse_args(); OUT.mkdir(parents=True,exist_ok=True)
    tools=ROOT/'extracted/fpga2/tools'; sys.path.insert(0,str(tools))
    # The frozen snapshot omits the old board host bundle.py. Load only the
    # standalone numerical definitions, without fabricating deployment constants.
    tree=ast.parse((tools/"model_pack.py").read_text())
    names={"Native","verify_integer","qpixels","qshift","away","scale24"}
    selected=ast.Module(body=[n for n in tree.body if isinstance(n,(ast.FunctionDef,ast.ClassDef)) and n.name in names],type_ignores=[])
    mp=types.ModuleType("fresh_binary_integer_reference")
    mp.__dict__.update({"C":C,"Path":Path,"np":np,"math":math,"struct":struct,"hashlib":hashlib,"MAX_ARENA":32*1024*1024})
    exec(compile(selected,str(tools/"model_pack.py"),"exec"),mp.__dict__)
    start=time.monotonic()
    source=(INCOMING/'deploy/model.bfb').read_bytes(); sh=struct.unpack_from('<32I',source)
    assert sh[1]==3 and len(source)==1117232 and sh[3]==351126865 and crc(source)==sh[3]
    assert (sh[7],sh[8],sh[9],sh[10])==(12,12,19660,1638)
    model=(ROOT/'ai_model/model.bfb').read_bytes(); mh=struct.unpack_from('<32I',model)
    assert mh[1]==5 and len(model)==mh[2] and crc(model)==mh[3]
    nested=model.find(source); assert nested>=128 and model.find(source,nested+1)<0
    assert mh[5]==nested+sh[5] and mh[6]==nested+sh[6]
    assert (mh[7],mh[8],mh[9],mh[10])==(12,12,19660,1638)
    gallery=source[sh[6]:sh[6]+260*sh[7]]
    assert model[mh[6]:mh[6]+260*mh[7]]==gallery
    identity=source[sh[5]:sh[6]]
    assert identity==(ROOT/'ai_model/identity.qnet').read_bytes()
    assert model[mh[5]:mh[6]]==identity
    meta=metadata_from_net(identity)
    assert (meta['ops'],meta['tensors'],meta['arena_bytes'])==(97,98,840448)
    dll,build=compile_abi3(a.gcc); ref=mp.Native(dll)
    assert ref.lib.bf_validate(source,len(source))==0
    integrated=None; validation=[]; validation_failures=[]
    if not a.skip_integrated:
        integrated=mp.Native(ROOT/'ai_model/l06_native.dll')
        valid=integrated.lib.bf_validate(model,len(model)); assert valid==0, ('ABI5 reject',valid)
        old=(ROOT.parent/'20261025_dual_board_full_L06/ai_model/model.bfb').read_bytes()
        assert integrated.lib.bf_validate(old,len(old))!=0
        assert integrated.lib.bf_validate(source,len(source))!=0
        validation.extend(['ABI5 accepted','old ABI4 rejected','bare ABI3 rejected'])
        for where,label in ((12,'outer_crc'),(nested+12,'nested_crc'),(mh[5]+1024,'identity_data')):
            bad=bytearray(model); bad[where]^=1
            if label!='outer_crc':struct.pack_into('<I',bad,12,crc(bad))
            buf=C.create_string_buffer(bytes(bad))
            rejected=integrated.lib.bf_validate(buf,len(bad))!=0
            validation.append({'case':label, 'rejected':rejected})
            if not rejected:validation_failures.append(label+' corruption accepted')
        def corrupted_header(label, edits):
            bad=bytearray(model)
            for offset,value in edits:struct.pack_into('<I',bad,offset,value)
            # Recompute both integrity fields so profile/bounds checks carry the test.
            struct.pack_into('<I',bad,nested+12,crc(bad[nested:]))
            struct.pack_into('<I',bad,12,crc(bad))
            rejected=integrated.lib.bf_validate(C.create_string_buffer(bytes(bad)),len(bad))!=0
            validation.append({'case':label,'rejected':rejected})
            if not rejected:validation_failures.append(label+' accepted')
        for label,edits in (
            ('outer_wrong_profile',[(72,0)]),
            ('source_wrong_profile',[(nested+72,0)]),
            ('source_wrong_flags',[(nested+68,0)]),
            ('outer_bad_id_offset',[(20,mh[5]+4)]),
            ('source_bad_id_offset',[(nested+20,132)]),
            ('outer_bad_gallery_offset',[(24,mh[6]+4)]),
            ('source_bad_gallery_offset',[(nested+24,sh[6]+4)]),
            ('wrong_template_count',[(28,11),(nested+28,11)]),
            ('invalid_template_identity_zero',[(mh[6],0)]),
            ('invalid_template_identity_four',[(mh[6],4)]),
            ('wrong_warning_mask',[(32,0),(nested+32,0)]),
            ('wrong_tau',[(36,19661),(nested+36,19661)]),
            ('wrong_delta',[(40,1639),(nested+40,1639)]),
            ('mismatched_source_tau',[(nested+36,19661)])):
            corrupted_header(label,edits)
    reports=[]
    for name,rgb,provenance in samples():
        print('Checking',name,flush=True)
        independent=mp.verify_integer(ref,identity,meta,rgb)
        raw,q15=direct_output(ref,identity,meta,rgb)
        expected=postprocess(source,rgb,q15)
        words,code=ref.pipeline(source,rgb); assert code==0
        assert words[1]==expected['state'] and words[2]==expected['warning'] and words[3]==expected['identity']
        assert words[25]==expected['quality']
        if not expected['quality']:
            top=words[19] if words[19]<2**31 else words[19]-2**32
            assert (top,words[20])==(expected['score'],expected['margin'])
            assert words[31]==zlib.crc32(q15.astype('<i2').tobytes())
        if integrated:
            iraw,iq15=direct_output(integrated,model[mh[5]:mh[6]],meta,rgb)
            np.testing.assert_array_equal(raw,iraw); np.testing.assert_array_equal(q15,iq15)
        (OUT/(name+'_input112.rgb')).write_bytes(rgb.tobytes())
        (OUT/(name+'_expected_output128.bin')).write_bytes(raw.tobytes())
        (OUT/(name+'_expected_embedding_q15.bin')).write_bytes(q15.astype('<i2').tobytes())
        (OUT/(name+'_expected_words.bin')).write_bytes(struct.pack('<32I',*words))
        report={'name':name, **provenance, 'input_sha256':sha(rgb.tobytes()),
                'output_int8':raw.tolist(),'output_int8_sha256':sha(raw.tobytes()),
                'embedding_q15':q15.tolist(),'embedding_sha256':sha(q15.astype('<i2').tobytes()),
                'postprocess':expected,'abi3_words':words,'reference':independent,
                'abi5_identity_path_matches':bool(integrated)}
        reports.append(report)
        (OUT/'identity_progress.json').write_text(json.dumps({'completed':len(reports),'last_case':name},indent=2)+'\n')
    inputs=[Path(__file__),INCOMING/'deploy/model.bfb',ROOT/'ai_model/model.bfb',
            ROOT/'ai_model/identity.qnet',tools/'model_pack.py',ROOT/'ai_model/native_cnn.c']
    if integrated:inputs.append(ROOT/'ai_model/l06_native.dll')
    result={'status':('FAIL_MODEL_VALIDATION' if validation_failures else 'PASS') if integrated else 'REFERENCE_PASS_INTEGRATED_PENDING',
            'scope':'Offline integer reference only; not routed RTL or board accuracy proof',
            'new_identity_bundle_sha256':sha(source),'integrated_bundle_sha256':sha(model),
            'nested_identity_offset':nested,'gallery_sha256':sha(gallery),'gallery_count':12,
            'gallery_identity_ids':[struct.unpack_from('<I',gallery,260*i)[0] for i in range(12)],
            'gallery_entirely_new_bundle_bytes':True,
            'policy':{'tau_q15':mh[9],'delta_q15':mh[10],'warning_mask':mh[8]},
            'new_metadata_parsed_from_binary':True,'cases':reports,'negative_validation':validation,
            'validation_failures':validation_failures,
            'abi3_reference_build':build,'elapsed_seconds':round(time.monotonic()-start,3),
            'inputs':{str(p.relative_to(ROOT)):sha(p.read_bytes()) for p in inputs}}
    (OUT/'identity_validation.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ('cases','inputs','abi3_reference_build')},indent=2),flush=True)
    if validation_failures:raise SystemExit(1)

if __name__=='__main__':main()
