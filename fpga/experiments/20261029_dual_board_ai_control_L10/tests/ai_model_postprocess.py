"""Independent detector decode, alignment, quality, and gallery-match oracle.
Network arithmetic is independently covered by ai_model_layers.py. This script
reads native detector head tensors then uses vectorized Python integer geometry,
compares every aligned byte, and independently checks normalized identity scores.
"""
from pathlib import Path
import ctypes as C,hashlib,json,math,struct,sys,zlib
import numpy as np
from PIL import Image,ImageFilter
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'extracted/fpga2/tools'))
from model_pack import Native
SOURCE=ROOT/'extracted/fpga2/models/deploy/exp7_int8_v1'
lib=C.CDLL(str(ROOT/'ai_model/l06_native.dll'));lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p];lib.bf_run.argtypes=[C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p,C.c_void_p]
def div(x,y):return (abs(int(x))//abs(int(y)))*(-1 if (x<0)!=(y<0) else 1)
def vdiv(x,y):return np.where(x<0,-((-x)//y),x//y)
LUT=[int(math.floor(32767/(1+math.exp(-(-8+i/16)))+.5)) for i in range(257)]
def sigmoid(q):
 if q<=-524288:return LUT[0]
 if q>=524288:return LUT[256]
 i,f=divmod(q+524288,4096);return LUT[i]+((LUT[i+1]-LUT[i])*f+2048)//4096
def alignment(frame,lm):
 points=np.array([int(x*384)>>12 for x in lm],dtype=np.int64).reshape(5,2);canonical=np.array([[9803,13234],[18824,13184],[14342,18365],[10637,23646],[18107,23604]],dtype=np.int64)
 p=5*points-points.sum(axis=0);q=5*canonical-canonical.sum(axis=0);den=int(np.sum(p*p));zero=np.zeros((112,112,3),np.uint8)
 if den<256:return zero,0
 an=int(np.sum(p*q));bn=int(np.sum(p[:,0]*q[:,1]-p[:,1]*q[:,0]));a=div(an*4096,den);b=div(bn*4096,den);ab=a*a+b*b
 if ab<64 or abs(a)>1048576 or abs(b)>1048576:return zero,0
 mx,my=[div(int(x)*4096,5) for x in points.sum(axis=0)];mu,mv=[div(int(x)*256,5) for x in canonical.sum(axis=0)];py,px=np.indices((112,112),dtype=np.int64);du=px*65536-mu;dv=py*65536-mv
 qx=mx+vdiv((a*du+b*dv)*65536,ab);qy=my+vdiv((-b*du+a*dv)*65536,ab);ix=qx//65536;iy=qy//65536;fx=qx%65536;fy=qy%65536;total=np.zeros((112,112,3),np.int64)
 for dy,wy in [(0,65536-fy),(1,fy)]:
  for dx,wx in [(0,65536-fx),(1,fx)]:
   xx=ix+dx;yy=iy+dy;valid=(xx>=0)&(xx<384)&(yy>=0)&(yy<384);pix=frame[np.clip(yy,0,383),np.clip(xx,0,383)].astype(np.int64)*valid[:,:,None];total+=pix*(wx*wy)[:,:,None]
 out=((total+(1<<31))>>32).astype(np.uint8);out[(qx< -65536)|(qy< -65536)|(qx>=384*65536)|(qy>=384*65536)]=0
 valid=int(np.count_nonzero((ix>=0)&(iy>=0)&(ix<383)&(iy<383)));return out,valid
def quality(face,h,valid):
 f=face.astype(np.int64);gray=(77*f[:,:,0]+150*f[:,:,1]+29*f[:,:,2]+128)>>8;n=112*112;lap=np.pad(gray,1,mode='reflect');lap=lap[1:-1,:-2]+lap[1:-1,2:]+lap[:-2,1:-1]+lap[2:,1:-1]-4*gray;variance=(int(np.sum(lap*lap))*n-int(lap.sum())**2)//(n*n)
 return (1 if valid*5<n*3 else 0)|(2 if int((gray<=5).sum())*32767>h[15]*n else 0)|(4 if int((gray>=250).sum())*32767>h[16]*n else 0)|(8 if variance<h[14] else 0),variance

def main():
 bundle=(ROOT/'ai_model/model.bfb').read_bytes();h=struct.unpack_from('<32I',bundle);native=Native(ROOT/'ai_model/l06_native.dll');det=(SOURCE/'detector.qnet').read_bytes();meta=json.loads((SOURCE/'detector_network.json').read_text());identity=(SOURCE/'identity.qnet').read_bytes();imeta=json.loads((SOURCE/'identity_network.json').read_text());cases=[];bytecount=0
 original=np.load(ROOT/'ai_model/wire_registered_ai_test_center.npy');inputs=[(p.stem[5:],np.load(p)) for p in sorted((ROOT/'ai_model').glob('wire_*_center.npy'))]
 for name,value in [('solid_black',0),('solid_white',255),('solid_gray',128)]:inputs.append((name,np.full_like(original,value)))
 for factor in [.15,.3,.5,.7,1.4,1.8,2.5]:inputs.append(('synthetic_brightness_'+str(factor),np.clip(np.floor(original.astype(float)*factor+.5),0,255).astype(np.uint8)))
 for factor in [.15,.3,.5]:inputs.append(('synthetic_contrast_'+str(factor),np.clip(np.floor(128+(original.astype(float)-128)*factor+.5),0,255).astype(np.uint8)))
 for radius in [1,2,3,5]:inputs.append(('synthetic_blur_'+str(radius),np.asarray(Image.fromarray(original).filter(ImageFilter.GaussianBlur(radius)))))
 for name,wire in inputs:
  wire=np.ascontiguousarray(wire);frame=np.empty((384,384,3),np.uint8);lib.l06_letterbox(wire.ctypes.data,frame.ctypes.data);arena=C.create_string_buffer(32*1024*1024);scratch=C.create_string_buffer(112*112*3);r=(C.c_uint32*32)();assert lib.bf_run(bundle,frame.ctypes.data,arena,scratch,r,None)==0
  det_input=((frame.astype(np.uint16).reshape(192,2,192,2,3).sum(axis=(1,3))+2)//4).astype(np.uint8);_,d_arena=native.infer(det,det_input);heads=[];scales=[]
  for tensor_id in meta['outputs']:
   t=meta['tensor_metadata'][tensor_id];heads.append(np.frombuffer(d_arena,dtype=np.int8,count=math.prod(t['shape']),offset=t['offset']).reshape(t['shape']));scales.append(round(t['scale']*(1<<24)))
  f,b,k=heads;best=int(f.reshape(-1).argmax());height,width,_=f.shape;score=sigmoid(div(int(f.reshape(-1)[best])*scales[0],256));assert r[4]==score
  item={'name':name,'state':r[1],'identity':r[3],'quality_flags':r[25],'detection_q15':r[4],'input_wire_sha256':hashlib.sha256(wire.tobytes()).hexdigest()}
  if score<h[11]:assert r[1]==5 and r[2]==0;cases.append(item);print(name,'NO_FACE',flush=True);continue
  cx=(best%width)*65536//width;cy=(best//width)*65536//height;box=[(cy if i&1 else cx)+(-1 if i<2 else 1)*(max(0,div(int(b.reshape(-1,4)[best,i])*scales[1],256))+66) for i in range(4)];lm=[(cy if i&1 else cx)+sigmoid(div(int(k.reshape(-1,10)[best,i])*scales[2],256))*65536//32767-32768 for i in range(10)]
  assert [div(x*384,65536)&0xffffffff for x in box]==list(r)[5:9];assert [div(x*384,65536)&0xffffffff for x in lm]==list(r)[9:19]
  face,valid=alignment(frame,lm);actual=np.frombuffer(scratch,dtype=np.uint8).reshape(112,112,3);assert np.array_equal(face,actual),(name,'aligned RGB differs',np.count_nonzero(face!=actual));bytecount+=face.size
  flags,variance=quality(face,h,valid)
  if any(x<0 or x>65536 for x in lm):flags|=32
  if box[0]<0 or box[1]<0 or box[2]>65536 or box[3]>65536 or box[2]<=box[0] or box[3]<=box[1]:flags|=16
  if (box[2]-box[0])*384<h[12]*65536 or (box[3]-box[1])*384<h[12]*65536:flags|=64
  dx=div((lm[0]-lm[2])*384,4096);dy=div((lm[1]-lm[3])*384,4096)
  if dx*dx+dy*dy<h[13]*h[13]*256:flags|=128
  assert flags==r[25];assert zlib.crc32(face.tobytes())==r[30];item.update({'quality_variance':variance,'aligned_crc32':r[30],'valid_alignment_pixels':valid})
  if flags:assert r[1]==3 and r[2]==0 and r[3]==0
  else:
   output=imeta['tensor_metadata'][imeta['outputs'][0]];v=np.frombuffer(arena,dtype=np.int8,count=128,offset=output['offset']).astype(np.int64);norm=math.isqrt(int(np.sum(v*v))<<30);embedding=[div(int(x)*32767*32768,norm) for x in v];assert zlib.crc32(struct.pack('<128h',*embedding))==r[31];scores={}
   for i in range(h[7]):
    label,*template=struct.unpack_from('<I128h',bundle,h[6]+i*260);dot=sum(x*y for x,y in zip(embedding,template));scores[label]=max(scores.get(label,-32768),div(dot,32767))
   ranking=sorted(scores.items(),key=lambda x:(-x[1],x[0]));who,top=ranking[0];margin=top-ranking[1][1];assert r[19]==top&0xffffffff and r[20]==margin
   expected=1 if top>=h[9] and margin>=h[10] else 2;assert r[1]==expected and r[3]==(who if expected==1 else 0) and r[2]==((who!=1) if expected==1 else 1)
  cases.append(item);print(name,'state',r[1],'quality',flags,'lap',variance,flush=True)
 report={'status':'PASS','scope':'OFFLINE_REFERENCE_NOT_CAMERA_ACCURACY_OR_HARDWARE_PROOF','model_sha256':hashlib.sha256(bundle).hexdigest(),'aligned_byte_comparisons':bytecount,'cases':cases};(ROOT/'tests/ai_model_postprocess.json').write_text(json.dumps(report,indent=2)+'\n');print('PASS',len(cases),'postprocess cases',bytecount,'aligned byte comparisons')
if __name__=='__main__':main()
