import importlib.util,struct,zlib,tempfile,unittest,json,hashlib
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('model_flash',ROOT/'host/model_flash.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
def model():
 b=bytearray(700);struct.pack_into('<4I',b,0,0x31424642,m.ABI,len(b),0)
 struct.pack_into('<I',b,12,zlib.crc32(b[:12]+b[16:]));return bytes(b)
class Serial:
 def __init__(self,corrupt=False,seq=False):self.reply=bytearray();self.corrupt=corrupt;self.seq=seq
 def write(self,p):
  assert zlib.crc32(p[:-4])==struct.unpack_from('<I',p,len(p)-4)[0]
  _,cmd,flags,seq,n=struct.unpack_from('<4sBBHI',p)
  assert len(p)==n+16 and not flags
  head=struct.pack('<4sBBHI',b'BFP1',cmd|128,0,seq+int(self.seq),n);reply=head+p[12:-4];self.reply.extend(b'noise'+reply+struct.pack('<I',zlib.crc32(reply)^int(self.corrupt)))
 def read(self,n):b=bytes(self.reply[:min(n,3)]);del self.reply[:len(b)];return b
class Fake:
 def __init__(self):
  self.memory=bytearray(b'\xff'*0x1000000);self.memory[0]=18;self.commands=[]
 def info(self):return dict(jedec=0x20ba18,capacity=0x1000000,partition_base=m.BASE,partition_span=m.SPAN,model_offset=m.OFFSET,committed_header=0)
 def read_flash(self,a,n):return bytes(self.memory[a:a+n])
 def transact(self,c,p=b'',timeout=30):
  self.commands.append(c)
  if c==0x22:self.size,self.crc,_,_=struct.unpack('<4I',p)
  elif c==0x23:
   off=struct.unpack('<I',p)[0];self.memory[m.BASE+off:m.BASE+off+65536]=b'\xff'*65536
  elif c==0x24:
   off=struct.unpack_from('<I',p)[0];a=m.BASE+m.OFFSET+off;self.memory[a:a+len(p)-4]=p[4:]
  elif c==0x25:
   h=bytearray(64);struct.pack_into('<6I',h,0,m.MAGIC,1,self.size,self.crc,m.ABI,1);h[24:56]=p;struct.pack_into('<I',h,60,zlib.crc32(h[:60]));self.memory[m.BASE:m.BASE+64]=h
  return b''
class Tests(unittest.TestCase):
 def test_model(self):
  self.assertEqual(m.validate_model(model())['abi'],m.ABI)
  b=bytearray(model());b[42]^=1
  with self.assertRaises(ValueError):m.validate_model(b)
 def test_packet_crc_and_sequence(self):
  self.assertEqual(m.Client(Serial()).transact(0x21,b'abc'),b'abc')
  for s in [Serial(corrupt=True),Serial(seq=True)]:
   with self.assertRaises(ValueError):m.Client(s).transact(0x21,b'abc')
 def test_write_and_complete_preservation(self):
  fake=Fake()
  with tempfile.TemporaryDirectory(dir=ROOT/'tests') as t:
   report=m.provision(fake,model(),Path(t));self.assertEqual(report['low_8MiB'],'SHA256 unchanged')
   self.assertEqual(fake.memory[0],18);self.assertEqual(fake.memory[m.BASE+256:m.BASE+956],model())
   self.assertEqual(len(list(Path(t).glob('*.bin'))),1)
   # A valid committed header permits replacing a previously recorded model.
   self.assertEqual(m.safe_target(bytes(fake.memory),700),65536)
 def test_nonblank_partition_rejected_before_arm(self):
  fake=Fake();fake.memory[m.BASE+300]=4
  with tempfile.TemporaryDirectory(dir=ROOT/'tests') as t:
   with self.assertRaises(ValueError):m.provision(fake,model(),Path(t))
  self.assertEqual(fake.commands,[])
 def test_backup_and_header_must_be_complete(self):
  with self.assertRaises(ValueError):m.safe_target(bytes(10),700)
  fake=Fake();b=model();h=bytearray(64)
  struct.pack_into('<6I',h,0,m.MAGIC,1,len(b),zlib.crc32(b),m.ABI,1)
  h[56]=1;struct.pack_into('<I',h,60,zlib.crc32(h[:60]));fake.memory[m.BASE:m.BASE+64]=h
  with self.assertRaises(ValueError):m.safe_target(bytes(fake.memory),700)
 def test_bad_readback_fails_provisioning(self):
  class Damaged(Fake):
   def transact(self,c,p=b'',timeout=30):
    result=super().transact(c,p,timeout)
    if c==0x25:self.memory[m.BASE+256]^=1
    return result
  with tempfile.TemporaryDirectory(dir=ROOT/'tests') as t:
   with self.assertRaisesRegex(ValueError,'readback'):m.provision(Damaged(),model(),Path(t))
   self.assertEqual(len(list(Path(t).glob('*.write.json'))),0)
 def test_previous_abi4_migration(self):
  f=Fake();b=model();f.memory[m.BASE+m.OFFSET:m.BASE+m.OFFSET+len(b)]=b
  def header(abi):
   h=bytearray(64);struct.pack_into('<6I',h,0,m.MAGIC,1,len(b),zlib.crc32(b),abi,1)
   h[24:56]=hashlib.sha256(b).digest();struct.pack_into('<I',h,60,zlib.crc32(h[:60]));f.memory[m.BASE:m.BASE+64]=h
  header(4);self.assertEqual(m.safe_target(bytes(f.memory),len(b)),65536)
  f.memory[m.BASE+m.OFFSET]^=1
  with self.assertRaisesRegex(ValueError,'CRC/SHA'):m.safe_target(bytes(f.memory),len(b))
  f.memory[m.BASE+m.OFFSET]^=1;header(3)
  with self.assertRaises(ValueError):m.safe_target(bytes(f.memory),len(b))
  self.assertEqual(f.commands,[])
 def test_unknown_flash(self):
  f=Fake();i=f.info();i['jedec']=0x123456
  with self.assertRaises(ValueError):m.validate_info(i)
if __name__=='__main__':unittest.main()
