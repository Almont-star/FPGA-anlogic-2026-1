"""Compose explicit ABI5, retaining the whole supplied ABI3 bundle verbatim. No board I/O."""
from pathlib import Path
import hashlib,json,struct,zlib
R=Path(__file__).resolve().parents[1]
def sha(b):return hashlib.sha256(b).hexdigest()
def crc(b):return zlib.crc32(b[16:],zlib.crc32(b[:12]))
def main():
 src=R/'incoming/fpga2/deploy';b=(src/'model.bfb').read_bytes();h=struct.unpack_from('<32I',b)
 assert h[0]==0x31424642 and h[1]==3 and h[2]==len(b)==1117232 and h[3]==crc(b)==351126865
 assert h[4]==0 and h[7]==12 and h[8:11]==(12,19660,1638) and h[17:19]==(1,1)
 det=(R/'extracted/fpga2/models/deploy/exp7_int8_v1/detector.qnet').read_bytes()
 base=128+len(det);nh=[0]*32
 nh[:19]=[h[0],5,0,0,128,base+h[5],base+h[6],h[7],h[8],h[9],h[10],7536,96,0,0,h[15],h[16],3,1]
 out=bytearray(struct.pack('<32I',*nh)+det+b);struct.pack_into('<I',out,8,len(out));struct.pack_into('<I',out,12,crc(out))
 assert out[base:]==b
 idnet=b[h[5]:h[6]];gallery=b[h[6]:];assert len(gallery)==260*12
 (R/'ai_model/model.bfb').write_bytes(out)
 (R/'ai_model/identity.qnet').write_bytes(idnet)
 meta={'abi':5,'status':'MODEL_COMPOSED_VALIDATION_PENDING','bytes':len(out),'crc32':crc(out),'sha256':sha(out),'source_model':{'path':'incoming/fpga2/deploy/model.bfb','abi':3,'bytes':len(b),'crc32':crc(b),'sha256':sha(b),'embedded_offset':base,'preserved_verbatim':True},'identity_net_sha256':sha(idnet),'gallery_sha256':sha(gallery),'template_count':12,'template_ids':[struct.unpack_from('<I',gallery,i*260)[0] for i in range(12)],'identity_ids':{'ai_test':1,'wangyao':2,'zhoujinhao':3},'warning_mask':12,'tau_q15':19660,'delta_q15':1638,'detector_sha256':sha(det),'input_profile':'wire160x90 RGB888; detector letterbox384->192; identity direct center[46,11,114,79) Pillow-exact bilinear112, no landmark alignment','detector_center_gate':'detected box center must be in central identity ROI','limitations':['160x90 wire is unchanged and loses camera detail','Detector retained from L06; new identity trained for fixed ROI, so subject must be central','Teammate board/accuracy claims are not independent validation of this integration','Board acceptance required']}
 (R/'ai_model/model.json').write_text(json.dumps(meta,indent=2)+'\n')
 print(json.dumps(meta,indent=2))
if __name__=='__main__':main()
