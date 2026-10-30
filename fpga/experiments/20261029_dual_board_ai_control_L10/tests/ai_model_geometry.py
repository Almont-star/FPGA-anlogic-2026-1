"""Independent NumPy geometry oracle against production C, without a board."""
from pathlib import Path
import ctypes as C,json,math
import numpy as np
ROOT=Path(__file__).resolve().parents[1];lib=C.CDLL(str(ROOT/'ai_model/l06_native.dll'))
lib.l06_letterbox.argtypes=[C.c_void_p,C.c_void_p];lib.l06_bbox.argtypes=[C.c_void_p,C.c_void_p]
def reference(src):
 # Pixel centers expressed independently as rational numerators, then Q8 floor.
 x=np.maximum(0,np.minimum(159*256,((np.arange(384)*2+1)*160*256)//768-128));y=np.maximum(0,np.minimum(89*256,((np.arange(216)*2+1)*90*256)//432-128))
 x0=x//256;x1=np.minimum(x0+1,159);y0=y//256;y1=np.minimum(y0+1,89)
 wx=(x%256)[None,:,None];wy=(y%256)[:,None,None];s=src.astype(np.uint32)
 val=(s[y0[:,None],x0[None,:]]*(256-wx)*(256-wy)+s[y0[:,None],x1[None,:]]*wx*(256-wy)+s[y1[:,None],x0[None,:]]*(256-wx)*wy+s[y1[:,None],x1[None,:]]*wx*wy+32768)//65536
 out=np.zeros((384,384,3),np.uint8);out[84:300]=val;return out
def main():
 rng=np.random.default_rng(0x106);images=[np.zeros((90,160,3),np.uint8),np.full((90,160,3),255,np.uint8),np.indices((90,160))[1].astype(np.uint8)[...,None].repeat(3,2),np.indices((90,160))[0].astype(np.uint8)[...,None].repeat(3,2)]+[rng.integers(0,256,(90,160,3),np.uint8) for _ in range(12)]
 for image in images:
  out=np.empty((384,384,3),np.uint8);lib.l06_letterbox(image.ctypes.data,out.ctypes.data);np.testing.assert_array_equal(out,reference(image))
 boxes=[(0,84,384,300),(0,0,384,384),(100,100,100,200),(-5,100,20,130),(350,280,400,320),(100,10,200,80),(-2147483648,0,2147483647,384)]+[tuple(map(int,row)) for row in rng.integers(-500,700,(20000,4))]
 for a in boxes:
  ca=(C.c_int32*4)(*a);cb=(C.c_uint16*4)();rc=lib.l06_bbox(ca,cb)
  clip=lambda v,n:max(0,min(v,n))
  b=(clip(math.floor(a[0]*10/3),1280),clip(math.floor((a[1]-84)*10/3),720),clip(math.ceil(a[2]*10/3),1280),clip(math.ceil((a[3]-84)*10/3),720))
  legal=all(-4096<=v<=4096 for v in a) and b[2]>b[0] and b[3]>b[1]
  assert (rc==0)==legal,(a,rc,b)
  if legal:assert list(cb)==[b[0],b[1],b[2]-b[0],b[3]-b[1]],(a,list(cb),b)
 report={'status':'PASS','letterbox_byte_comparisons':len(images)*384*384*3,'letterbox_cases':len(images),'bbox_cases':len(boxes),'scope':'independent NumPy rational-coordinate oracle versus production C'}
 (ROOT/'tests/ai_model_geometry.json').write_text(json.dumps(report,indent=2)+'\n');print(report)
if __name__=='__main__':main()
