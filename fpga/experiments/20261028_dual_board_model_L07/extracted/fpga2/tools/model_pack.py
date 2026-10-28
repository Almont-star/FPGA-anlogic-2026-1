"""Offline deployment compiler. Never imported by the board-connected host.

Supported graph: batch-1 Conv / depthwise or grouped Conv / Add / ReLU / ReLU6.
INT8 symmetric activations/weights, per-output-channel convolution scales,
INT32 bias and signed INT64 multiply for deterministic requantization.
Unknown operators fail closed. No ONNX Runtime is required on the FPGA.
"""
from __future__ import annotations
import ctypes as C
import hashlib
import json
import math
import struct
import zlib
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'host'))
from bundle import ABI,bundle_crc

BF_MAGIC=0x31424642
NET_MAGIC=0x3154454e
MAX_ARENA=32*1024*1024

def sha(path): return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def away(x):
    x=np.asarray(x,dtype=np.float64)
    return np.sign(x)*np.floor(np.abs(x)+.5)
def qpixels(rgb):
    a=np.asarray(rgb,dtype=np.int32)*254-32385
    return np.where(a<0,-((-a+127)//255),(a+127)//255).astype(np.int8)
def scale24(value):
    q=max(1,int(math.floor(float(value)*2**24+.5)))
    if q>=2**31: raise ValueError('activation scale outside Q24 range')
    return q/2**24
def multiplier(ratio):
    if not math.isfinite(ratio) or ratio<0: raise ValueError('bad scale ratio')
    if not ratio: return 0,0
    frac,exp=math.frexp(ratio); m=int(math.floor(frac*2**31+.5));s=31-exp
    if m==2**31: m//=2;s-=1
    if not 0<=s<=62: raise ValueError('requant shift outside hardware ABI')
    return m,s
def qshift(value,m,s):
    v=np.asarray(value,dtype=np.int64)*np.asarray(m,dtype=np.int64)
    s=np.asarray(s,dtype=np.int64)
    rounding=np.where(s>0,np.left_shift(np.int64(1),np.maximum(s-1,0)),0)
    q=np.right_shift(np.abs(v)+rounding,s)
    return np.where(v<0,-q,q)
def tensor_shape(shape):
    if len(shape)!=4 or shape[0]!=1: raise ValueError('only NCHW batch 1 is supported: '+str(shape))
    return [shape[2],shape[3],shape[1]]

def source_graph(path,detector=False):
    import onnx
    from onnx import numpy_helper,helper,shape_inference
    model=shape_inference.infer_shapes(onnx.load(str(path))); outputs=None
    if detector:
        outputs=[]
        for suffix in ('/face/Conv','/box/Conv','/kps/Conv'):
            nodes=[n for n in model.graph.node if n.op_type=='Conv' and n.name.endswith(suffix)]
            if len(nodes)!=1: raise ValueError('cannot uniquely find detector raw head '+suffix)
            outputs.append(nodes[0].output[0])
        from onnx.utils import Extractor
        model=Extractor(model).extract_model([model.graph.input[0].name],outputs)
    model=shape_inference.infer_shapes(model)
    weights={x.name:numpy_helper.to_array(x).copy() for x in model.graph.initializer}
    constants=dict(weights)
    for node in model.graph.node:
        if node.op_type=='Constant':
            a=next((a for a in node.attribute if a.name=='value'),None)
            if a is None: raise ValueError('unsupported Constant representation')
            constants[node.output[0]]=numpy_helper.to_array(a.t)
    shapes={}
    for x in list(model.graph.input)+list(model.graph.value_info)+list(model.graph.output):
        shapes[x.name]=[d.dim_value for d in x.type.tensor_type.shape.dim]
    valid={'Constant','Conv','Clip','Relu','Add','Flatten'}
    bad=sorted({n.op_type for n in model.graph.node}-valid)
    if bad: raise ValueError('unsupported operators in computational subgraph: '+str(bad))
    if detector and len(model.graph.output)!=3: raise ValueError('expected detector maps')
    return model,constants,shapes

def observe(model,inputs):
    import onnx,onnxruntime as ort
    graph=onnx.ModelProto();graph.CopyFrom(model)
    names=[model.graph.input[0].name]+[n.output[0] for n in model.graph.node if n.op_type not in ('Constant','Flatten')]
    del graph.graph.output[:]
    graph.graph.output.extend(onnx.helper.make_tensor_value_info(n,onnx.TensorProto.FLOAT,None) for n in names[1:])
    opt=ort.SessionOptions();opt.intra_op_num_threads=2;opt.inter_op_num_threads=1
    sess=ort.InferenceSession(graph.SerializeToString(),opt,providers=['CPUExecutionProvider'])
    maximum={name:0. for name in names}
    count=0
    for rgb in inputs:
        x=(rgb.astype(np.float32)/127.5-1).transpose(2,0,1)[None]
        maximum[names[0]]=max(maximum[names[0]],float(np.abs(x).max()))
        for name,value in zip(names[1:],sess.run(None,{names[0]:np.ascontiguousarray(x)})):
            if not np.isfinite(value).all(): raise ValueError('non-finite calibration activation '+name)
            maximum[name]=max(maximum[name],float(np.abs(value).max()))
        count+=1
    if not count: raise ValueError('no calibration images')
    maximum[names[0]]=1.
    return maximum,count

def compile_net(path,inputs,detector=False):
    import onnx
    model,const,shapes=source_graph(path,detector)
    maxima,count=observe(model,inputs)
    ts=[]; lookup={};aliases={};ops=[]
    def get(name):
        while name in aliases: name=aliases[name]
        return lookup[name]
    def add(name):
        t={'name':name,'shape':tensor_shape(shapes[name]),'scale':scale24(max(maxima.get(name,1e-5),1e-5)/127.)}
        lookup[name]=len(ts);ts.append(t);return len(ts)-1
    input_id=add(model.graph.input[0].name)
    for node in model.graph.node:
        if node.op_type=='Constant': continue
        if node.op_type=='Flatten': aliases[node.output[0]]=node.input[0];continue
        out=add(node.output[0]);a=get(node.input[0]);o={'name':node.name,'a':a,'out':out,'lo':-127,'hi':127}
        attributes={x.name:onnx.helper.get_attribute_value(x) for x in node.attribute}
        if node.op_type=='Conv':
            if attributes.get('auto_pad',b'NOTSET') not in (b'',b'NOTSET'): raise ValueError('auto_pad must be resolved')
            if list(attributes.get('dilations',[1,1]))!=[1,1]: raise ValueError('dilated convolution unsupported')
            w=np.asarray(const[node.input[1]],dtype=np.float64);bias=np.asarray(const[node.input[2]],dtype=np.float64) if len(node.input)>2 else np.zeros(w.shape[0])
            ws=np.maximum(np.abs(w).reshape(w.shape[0],-1).max(1),1e-12)/127.
            qw=away(w/ws[:,None,None,None]).clip(-127,127).astype(np.int8).transpose(0,2,3,1).copy()
            ib=away(bias/(ts[a]['scale']*ws))
            if np.abs(ib).max()>2**31-1: raise ValueError('bias overflows INT32')
            pairs=[multiplier(ts[a]['scale']*s/ts[out]['scale']) for s in ws]
            pad=list(attributes.get('pads',[0,0,0,0]));stride=list(attributes.get('strides',[1,1]));groups=int(attributes.get('group',1))
            o.update(kind=1,kh=w.shape[2],kw=w.shape[3],sh=stride[0],sw=stride[1],pt=pad[0],pl=pad[1],groups=groups,
                     arrays={'weights':qw.tobytes(),'bias':ib.astype('<i4').tobytes(),
                             'mult':np.array([p[0] for p in pairs],dtype='<i4').tobytes(),'shift':np.array([p[1] for p in pairs],dtype='<i4').tobytes()})
        elif node.op_type=='Add':
            b=get(node.input[1]);ma,sa=multiplier(ts[a]['scale']/ts[out]['scale']);mb,sb=multiplier(ts[b]['scale']/ts[out]['scale'])
            o.update(kind=2,b=b,ma=ma,sa=sa,mb=mb,sb=sb)
        else:
            lo=0. if node.op_type=='Relu' else float(np.asarray(const[node.input[1]])) if len(node.input)>1 and node.input[1] else -math.inf
            hi=math.inf if node.op_type=='Relu' else float(np.asarray(const[node.input[2]])) if len(node.input)>2 and node.input[2] else math.inf
            ma,sa=multiplier(ts[a]['scale']/ts[out]['scale'])
            o.update(kind=3,ma=ma,sa=sa,lo=max(-127,int(away(lo/ts[out]['scale']))) if math.isfinite(lo) else -127,
                     hi=min(127,int(away(hi/ts[out]['scale']))) if math.isfinite(hi) else 127)
        ops.append(o)
    outputs=[get(x.name) for x in model.graph.output]
    # First-fit liveness allocation; outputs remain live until postprocessing.
    last={i:-1 for i in range(len(ts))}
    for i,o in enumerate(ops):
        for key in ('a','b'):
            if key in o:last[o[key]]=i
    for x in outputs:last[x]=len(ops)
    free=[];end=0;allocated={}
    def allocate(i):
        nonlocal end
        size=(math.prod(ts[i]['shape'])+15)&~15
        for j,(off,n) in enumerate(free):
            if n>=size:
                free.pop(j)
                if n>size:free.append((off+size,n-size));free.sort()
                ts[i]['offset']=off;allocated[i]=(off,size);return
        ts[i]['offset']=end;allocated[i]=(end,size);end+=size
    allocate(input_id)
    for i,o in enumerate(ops):
        allocate(o['out'])
        dead=[x for x in allocated if last[x]==i]
        for x in dead:free.append(allocated.pop(x))
        free.sort();merged=[]
        for off,n in free:
            if merged and sum(merged[-1])==off:merged[-1]=(merged[-1][0],merged[-1][1]+n)
            else:merged.append((off,n))
        free=merged
    if end>MAX_ARENA:raise ValueError('arena exceeds DDR budget')
    out=bytearray(64+32*len(ts)+128*len(ops))
    for i,o in enumerate(ops):
        for key,values in o.get('arrays',{}).items():
            out.extend(b'\0'*((-len(out))%16));o[key]=len(out);out.extend(values)
        words=[o.get(k,0) for k in ['kind','a','b','out','kh','kw','sh','sw','pt','pl','groups','weights','bias','mult','shift','lo','hi','ma','sa','mb','sb']]+[0]*11
        out[64+32*len(ts)+128*i:64+32*len(ts)+128*(i+1)]=struct.pack('<32I',*[int(x)&0xffffffff for x in words])
    out.extend(b'\0'*((-len(out))%16))
    for i,t in enumerate(ts):out[64+32*i:64+32*(i+1)]=struct.pack('<8I',t['offset'],*t['shape'],round(t['scale']*2**24),0,0,0)
    head=[NET_MAGIC,len(ops),len(ts),input_id]+outputs+[0]*(3-len(outputs))+[len(outputs),end,64,64+32*len(ts),len(out)]+[0]*4
    out[:64]=struct.pack('<16I',*head)
    metadata={'source_sha256':sha(path),'calibration_images':count,'ops':len(ops),'tensors':len(ts),'arena_bytes':end,
              'bytes':len(out),'outputs':outputs,'input':input_id,'tensor_metadata':ts,'operator_metadata':[{k:v for k,v in o.items() if k not in ('arrays',)} for o in ops],
              'source_kind':'detector_raw_heads_no_experimental_id' if detector else 'identity_112'}
    return bytes(out),metadata,model

class Native:
    def __init__(self,library):
        self.lib=C.CDLL(str(Path(library).resolve()));self.callback=C.CFUNCTYPE(None,C.c_uint32)
        self.lib.bf_validate.argtypes=[C.c_void_p,C.c_uint32];self.lib.bf_validate.restype=C.c_int
        self.lib.bf_net.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p,self.callback];self.lib.bf_net.restype=C.c_int
        self.lib.bf_embedding_q15.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p];self.lib.bf_embedding_q15.restype=C.c_int
        self.lib.bf_run.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,self.callback];self.lib.bf_run.restype=C.c_int
    def infer(self,net,rgb,callback=None):
        header=struct.unpack('<16I',net[:64]);arena=C.create_string_buffer(header[8]);b=C.create_string_buffer(net);x=np.ascontiguousarray(qpixels(rgb))
        cb=self.callback(lambda op:callback(op,arena) if callback else None)
        code=self.lib.bf_net(b,arena,x.ctypes.data,cb)
        if code:raise RuntimeError('native net error '+str(code))
        embedding=np.zeros(128,dtype=np.int16)
        if header[7]==1:
            if self.lib.bf_embedding_q15(b,arena,embedding.ctypes.data):raise ValueError('zero integer embedding')
        return embedding,arena
    def pipeline(self,bundle,rgb):
        b=C.create_string_buffer(bundle);x=np.ascontiguousarray(rgb,dtype=np.uint8);arena=C.create_string_buffer(MAX_ARENA);scratch=C.create_string_buffer(112*112*3);result=(C.c_uint32*32)()
        code=self.lib.bf_run(b,x.ctypes.data,arena,scratch,result,self.callback(lambda op:None))
        return list(result),code

def verify_integer(native,net,meta,rgb):
    """Independent torch FLOAT64 convolution of integer operands (exact sums).
    C and Python outputs are compared at EVERY layer, not only final cosine.
    """
    import torch
    import torch.nn.functional as F
    torch.set_num_threads(2)
    tmeta=meta['tensor_metadata'];values={meta['input']:qpixels(rgb)};expected=[];golden=[]
    for o in meta['operator_metadata']:
        x=values[o['a']];shape=tmeta[o['out']]['shape']
        if o['kind']==1:
            co=shape[-1];ci=x.shape[-1]//o['groups'];w=np.frombuffer(net,dtype=np.int8,count=co*o['kh']*o['kw']*ci,offset=o['weights']).reshape(co,o['kh'],o['kw'],ci).transpose(0,3,1,2).copy()
            xx=torch.from_numpy(x.transpose(2,0,1)[None].copy()).double();ww=torch.from_numpy(w).double()
            # ONNX pads may be asymmetric at stride two; explicit bottom/right from output geometry.
            pb=max(0,(shape[0]-1)*o['sh']+o['kh']-x.shape[0]-o['pt']);pr=max(0,(shape[1]-1)*o['sw']+o['kw']-x.shape[1]-o['pl'])
            xx=F.pad(xx,(o['pl'],pr,o['pt'],pb))
            acc=F.conv2d(xx,ww,stride=(o['sh'],o['sw']),groups=o['groups']).numpy()[0].transpose(1,2,0).astype(np.int64)
            bias=np.frombuffer(net,'<i4',co,o['bias']);m=np.frombuffer(net,'<i4',co,o['mult']);s=np.frombuffer(net,'<i4',co,o['shift'])
            y=qshift(acc+bias,m,s)
        elif o['kind']==2:y=qshift(x,o['ma'],o['sa'])+qshift(values[o['b']],o['mb'],o['sb'])
        else:y=qshift(x,o['ma'],o['sa'])
        y=np.clip(y,o['lo'],o['hi']).astype(np.int8);values[o['out']]=y;expected.append(y)
        golden.append({'op':len(expected),'name':o['name'],'shape':list(y.shape),'sha256':hashlib.sha256(y.tobytes()).hexdigest()})
    failures=[]
    def compare(op,arena):
        t=tmeta[meta['operator_metadata'][op-1]['out']];n=math.prod(t['shape'])
        got=np.frombuffer(arena,dtype=np.int8,count=n,offset=t['offset']).reshape(t['shape'])
        if not np.array_equal(got,expected[op-1]):failures.append({'op':op,'different':int(np.count_nonzero(got!=expected[op-1]))})
    native.infer(net,rgb,compare)
    if failures:raise ValueError('integer C / independent reference mismatch: '+str(failures[:10]))
    return {'status':'BIT_EXACT_C_VS_INDEPENDENT_INTEGER_REFERENCE','layers':len(golden),'golden':golden}

def pack_bundle(det,identity,gallery,policy,tau,delta,face_tau=.23):
    data=bytearray(128);doff=len(data);data.extend(det);ioff=len(data);data.extend(identity);goff=len(data)
    for label,vector in gallery:
        vector=np.asarray(vector,dtype='<i2')
        if vector.shape!=(128,):raise ValueError('bad gallery vector')
        data.extend(struct.pack('<I',label)+vector.tobytes())
    mask=0
    for name in policy['warning_identities']:
        if name not in policy['identity_ids']:raise ValueError('unknown warning identity')
        mask|=1<<policy['identity_ids'][name]
    words=[BF_MAGIC,ABI,len(data),0,doff,ioff,goff,len(gallery),mask,tau,delta,
           round(face_tau*32767),96,29,40,round(.55*32767),round(.55*32767),0]+[0]*14
    data[:128]=struct.pack('<32I',*[x&0xffffffff for x in words])
    struct.pack_into('<I',data,12,bundle_crc(data))
    if len(data)>8*1024*1024:raise ValueError('bundle exceeds model partition')
    return bytes(data)

def identity_scores(vector,gallery):
    scores={}
    for identity,t in gallery:
        s=int(np.dot(vector.astype(np.int64),np.asarray(t,dtype=np.int64))/32767)
        scores[identity]=max(scores.get(identity,-32768),s)
    ranking=sorted(scores.items(),key=lambda x:(-x[1],x[0]))
    return ranking[0][0],ranking[0][1],ranking[0][1]-ranking[1][1]

def measures(truth,pred,classes):
    result={key:[] for key in ['precision','recall','specificity','f1']}
    for c in classes:
        tp=sum(t==c and p==c for t,p in zip(truth,pred));fp=sum(t!=c and p==c for t,p in zip(truth,pred));fn=sum(t==c and p!=c for t,p in zip(truth,pred));tn=len(truth)-tp-fp-fn
        result['precision'].append(tp/(tp+fp) if tp+fp else 0.);result['recall'].append(tp/(tp+fn) if tp+fn else 0.)
        result['specificity'].append(tn/(tn+fp) if tn+fp else 0.);result['f1'].append(2*tp/(2*tp+fp+fn) if 2*tp+fp+fn else 0.)
    result={k:float(np.mean(v)) for k,v in result.items()};result['accuracy']=sum(t==p for t,p in zip(truth,pred))/len(truth) if truth else 0.
    return result
