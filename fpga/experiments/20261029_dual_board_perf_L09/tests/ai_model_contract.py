"""Compare production C wire encoder to independent root vectors; validate ABI4 errors."""
from pathlib import Path
import ctypes as C,json,struct,sys,zlib
ROOT=Path(__file__).resolve().parents[1];lib=C.CDLL(str(ROOT/'ai_model/l06_native.dll'))
class R(C.Structure):
 _fields_=[('state',C.c_uint8),('identity',C.c_uint8),('warning',C.c_uint8),('flags',C.c_uint8),('frame_id',C.c_uint32),('x',C.c_uint16),('y',C.c_uint16),('width',C.c_uint16),('height',C.c_uint16),('detection',C.c_uint16),('score',C.c_int16),('margin',C.c_uint16),('inference_ms',C.c_uint32),('pixel_crc',C.c_uint32)]
lib.l06_encode_result.argtypes=[C.POINTER(R),C.c_void_p];lib.bf_validate.argtypes=[C.c_void_p,C.c_uint32]
def encode(r):
 out=(C.c_uint8*40)();rc=lib.l06_encode_result(C.byref(r),out);return rc,bytes(out)
def main():
 vectors=json.loads((ROOT/'tests/result_v4_vectors.json').read_text());count=0
 for name,v in vectors.items():
  args={k:x for k,x in v['result'].items() if k!='generation'};r=R(**args,flags=1);rc,out=encode(r);assert rc==0 and out.hex()==v['hex'],(name,out.hex(),v['hex']);count+=1
 for state in (4,6):
  r=R(state=state,flags=128);rc,out=encode(r);assert rc==0 and out[7]==128 and out[8:36]==bytes(28);count+=1
 bad=[R(state=1,identity=4,warning=1,flags=1,x=1,y=1,width=1,height=1),R(state=1,identity=3,warning=0,flags=1,x=1,y=1,width=1,height=1),R(state=2,warning=1,flags=1,x=1279,y=719,width=2,height=1),R(state=4,flags=128,frame_id=5),R(state=5,flags=128),R(state=0,flags=2),R(state=0,flags=1,margin=65535)]
 for r in bad:assert encode(r)[0]<0
 bundle=(ROOT/'ai_model/model.bfb').read_bytes();assert lib.bf_validate(bundle,len(bundle))==0;h=struct.unpack_from('<32I',bundle);mutations=[]
 def reject(name,off,value):
  b=bytearray(bundle);struct.pack_into('<I',b,off,value);struct.pack_into('<I',b,12,zlib.crc32(b[16:],zlib.crc32(b[:12])));rc=lib.bf_validate(bytes(b),len(b));assert rc<0,(name,rc);mutations.append({'name':name,'return':rc})
 for name,off,value in [('old_abi3',4,3),('fixed_profile',68,1),('wrong_input_profile',72,0),('reserved_field',76,1),('wrong_warning_mask',32,0),('gallery_id4',h[6],4),('missing_identity1',h[6],2),('min_face_overflow',48,385),('bad_detector_shape',h[4]+16,0xffffffff),('overlapping_networks',20,h[4]),('gallery_out_of_bounds',24,len(bundle)-4)]:reject(name,off,value)
 b=bytearray(bundle);b[-1]^=1;assert lib.bf_validate(bytes(b),len(b))<0;mutations.append({'name':'corrupt_payload_crc','return':lib.bf_validate(bytes(b),len(b))})
 report={'status':'PASS','production_C_encoder_golden_vectors':count,'encoder_invalid_inputs':len(bad),'model_rejection_cases':mutations};(ROOT/'tests/ai_model_contract.json').write_text(json.dumps(report,indent=2)+'\n');print(report)
if __name__=='__main__':main()
