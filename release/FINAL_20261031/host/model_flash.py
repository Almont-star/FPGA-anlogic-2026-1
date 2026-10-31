"""L07 user-flash provisioning. Windows COM, Python standard library only.
UART maintenance r2: paced requests and bounded retries for read-only commands.
No board access occurs at import. write requires an explicit confirmation flag
and saves a fresh, complete 16MiB backup before any erase. Never writes below 8MiB.
"""
from __future__ import annotations
import argparse, ctypes as C, hashlib, json, os, struct, sys, time, zlib
from datetime import datetime, timezone
from pathlib import Path
PARTITION=json.loads((Path(__file__).resolve().parents[1]/'config/flash_partition.json').read_text())
BASE=PARTITION['partition_base'];SPAN=PARTITION['partition_span'];OFFSET=PARTITION['model_offset'];MAGIC=PARTITION['header_magic'];ABI=PARTITION['model_abi']
KNOWN=set(PARTITION['jedec_allowlist'])
class WinSerial:
    def __init__(self, port, baud=921600):
        if os.name!='nt': raise RuntimeError('This transport requires Windows; use the BFP1 protocol with another serial transport on other systems.')
        from ctypes import wintypes as W
        class DCB(C.Structure):
            _fields_=[('length',W.DWORD),('baud',W.DWORD),('flags',W.DWORD),('reserved',W.WORD),('xonlim',W.WORD),('xofflim',W.WORD),('bytesize',W.BYTE),('parity',W.BYTE),('stopbits',W.BYTE),('xon',C.c_char),('xoff',C.c_char),('error',C.c_char),('eof',C.c_char),('event',C.c_char),('reserved1',W.WORD)]
        class Timeouts(C.Structure):
            _fields_=[(k,W.DWORD) for k in ('interval','read_mul','read_constant','write_mul','write_constant')]
        self.k=C.WinDLL('kernel32',use_last_error=True)
        self.k.CreateFileW.argtypes=[W.LPCWSTR,W.DWORD,W.DWORD,C.c_void_p,W.DWORD,W.DWORD,W.HANDLE];self.k.CreateFileW.restype=W.HANDLE
        self.k.ReadFile.argtypes=[W.HANDLE,C.c_void_p,W.DWORD,C.POINTER(W.DWORD),C.c_void_p]
        self.k.WriteFile.argtypes=self.k.ReadFile.argtypes
        self.k.CloseHandle.argtypes=[W.HANDLE]
        self.k.GetCommState.argtypes=[W.HANDLE,C.POINTER(DCB)];self.k.SetCommState.argtypes=self.k.GetCommState.argtypes
        self.k.SetCommTimeouts.argtypes=[W.HANDLE,C.POINTER(Timeouts)];self.k.PurgeComm.argtypes=[W.HANDLE,W.DWORD]
        self.h=self.k.CreateFileW('\\\\.\\'+port,0xc0000000,0,None,3,0,None)
        if self.h==W.HANDLE(-1).value: raise C.WinError(C.get_last_error())
        try:
            d=DCB();d.length=C.sizeof(d)
            if not self.k.GetCommState(self.h,C.byref(d)): raise C.WinError(C.get_last_error())
            d.baud=baud;d.flags=1;d.bytesize=8;d.parity=0;d.stopbits=0
            if not self.k.SetCommState(self.h,C.byref(d)): raise C.WinError(C.get_last_error())
            t=Timeouts(0xffffffff,0,200,0,10000)
            if not self.k.SetCommTimeouts(self.h,C.byref(t)): raise C.WinError(C.get_last_error())
            self.k.PurgeComm(self.h,12)
        except BaseException: self.close();raise
    def read(self,n):
        from ctypes import wintypes as W
        b=C.create_string_buffer(n);got=W.DWORD()
        if not self.k.ReadFile(self.h,b,n,C.byref(got),None): raise C.WinError(C.get_last_error())
        return b.raw[:got.value]
    def write(self,b):
        from ctypes import wintypes as W
        buf=C.create_string_buffer(b);sent=W.DWORD()
        if not self.k.WriteFile(self.h,buf,len(b),C.byref(sent),None): raise C.WinError(C.get_last_error())
        if sent.value!=len(b): raise TimeoutError('Short serial write; do not retry a mutating command automatically.')
    def close(self):
        if getattr(self,'h',None): self.k.CloseHandle(self.h);self.h=None
class ProtocolError(ValueError):
    """A response was received but cannot be used as a verified result."""

class PacedSerial:
    """Give the firmware time to leave its blocking link status sender.

    Four wake-up bytes fit in the 16-byte hardware RX FIFO. The 20ms pause
    lets the CPU finish the 40-byte, 115200-baud fault notice and enter
    receive(). Subsequent eight-byte bursts leave headroom in that FIFO.
    This does not change the board baud rate or the packet format.
    """
    def __init__(self, serial):
        self.serial = serial

    def write(self, data):
        if not data:
            return
        self.serial.write(data[:4])
        time.sleep(0.020)
        for off in range(4, len(data), 8):
            self.serial.write(data[off:off + 8])
            if off + 8 < len(data):
                time.sleep(0.002)

    def read(self, size):
        return self.serial.read(size)

    def close(self):
        self.serial.close()

class Client:
    def __init__(self,serial): self.serial=serial;self.seq=0
    def transact(self,cmd,data=b'',timeout=30):
        # Never replay ARM, ERASE, PROGRAM, or COMMIT: an absent reply does
        # not establish whether a mutating command already took effect.
        if cmd not in (0x20, 0x21):
            return self._transact_once(cmd, data, timeout)
        for attempt in range(3):
            try:
                return self._transact_once(cmd, data, min(timeout, 5))
            except (TimeoutError, ProtocolError) as error:
                if attempt == 2:
                    raise
                print(f'Read-only command 0x{cmd:02x}: {error}; '
                      f'resynchronizing, retry {attempt + 1}/2',
                      file=sys.stderr, flush=True)
                # Allow the board's one-second partial-packet deadline to
                # expire, then discard late bytes before using a new seq.
                time.sleep(1.1)
                deadline = time.monotonic() + 2
                while self.serial.read(4096):
                    if time.monotonic() >= deadline:
                        raise ProtocolError('Serial input did not become idle')

    def _transact_once(self,cmd,data=b'',timeout=30):
        if len(data)>1024: raise ValueError('BFP1 payload too long')
        self.seq=(self.seq+1)&65535
        h=struct.pack('<4sBBHI',b'BFP1',cmd,0,self.seq,len(data));p=h+data
        self.serial.write(p+struct.pack('<I',zlib.crc32(p)))
        deadline=time.monotonic()+timeout
        def exact(n):
            b=bytearray()
            while len(b)<n:
                if time.monotonic()>deadline: raise TimeoutError(f'BFP1 command {cmd:02x} timed out; do not blindly repeat writes.')
                b.extend(self.serial.read(n-len(b)))
            return bytes(b)
        magic=bytearray()
        while bytes(magic)!=b'BFP1':
            magic.extend(exact(1))
            if len(magic)>4:del magic[0]
        head=b'BFP1'+exact(8);_,reply,error,seq,n=struct.unpack('<4sBBHI',head)
        if n>1024: raise ProtocolError('Invalid BFP1 response length')
        body=exact(n);crc=struct.unpack('<I',exact(4))[0]
        if zlib.crc32(head+body)!=crc or seq!=self.seq or reply!=(cmd|128): raise ProtocolError('BFP1 CRC/sequence/command mismatch')
        if error: raise RuntimeError(f'Board rejected command {cmd:02x}: {body.hex()}')
        return body
    def info(self):
        p=self.transact(0x20)
        if len(p)!=24: raise ValueError('Expected L06 flash INFO')
        keys=('jedec','capacity','partition_base','partition_span','model_offset','committed_header')
        return dict(zip(keys,struct.unpack('<6I',p)))
    def read_flash(self,a,n):
        if not 0<=n<=1000 or not 0<=a<=0x1000000 or n>0x1000000-a: raise ValueError('Read bounds')
        p=self.transact(0x21,struct.pack('<II',a,n))
        if len(p)!=n: raise ValueError('Short flash read')
        return p

def sha(b):return hashlib.sha256(b).hexdigest()
def validate_model(b):
    if len(b)<128: raise ValueError('Model too short')
    magic,abi,n,crc=struct.unpack_from('<4I',b)
    if magic!=0x31424642 or abi!=ABI or n!=len(b) or n>SPAN-OFFSET:raise ValueError(f'Expected complete integrated ABI{ABI} BFB model; teammate ABI3 source cannot be flashed directly')
    if zlib.crc32(b[:12]+b[16:])!=crc:raise ValueError('BFB internal CRC mismatch')
    return {'bytes':len(b),'sha256':sha(b),'crc32':zlib.crc32(b),'abi':abi}
def validate_info(info):
    if info['jedec'] not in KNOWN or info['capacity']!=0x1000000:raise ValueError('Unknown or unsupported flash: read-only inspection only')
    if (info['partition_base'],info['partition_span'],info['model_offset'])!=(BASE,SPAN,OFFSET):raise ValueError('Firmware partition contract differs from this tool')
def backup(client,directory,info):
    validate_info(info);directory=Path(directory);directory.mkdir(parents=True,exist_ok=True)
    stamp=datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S_%fZ')
    dest=directory/f'user_flash_{stamp}.bin';h=hashlib.sha256();start=time.monotonic()
    partial=dest.with_suffix('.partial')
    print(f'Read-only backup: 16 MiB -> {partial.resolve()}',flush=True)
    a=0
    try:
        with partial.open('xb') as f:
            for a in range(0,info['capacity'],1000):
                b=client.read_flash(a,min(1000,info['capacity']-a));f.write(b);h.update(b)
                if a//65536!=(a+len(b))//65536 or a+len(b)==info['capacity']:
                    print(f'Backup {(a+len(b))/1048576:.2f}/16 MiB '
                          f'({time.monotonic()-start:.0f}s)',flush=True)
    except BaseException:
        print(f'Incomplete backup; next address 0x{a:06x}. '
              f'Keep {partial.resolve()} for diagnosis. No complete backup recorded.',
              file=sys.stderr,flush=True)
        raise
    partial.rename(dest)
    manifest={'time_utc':stamp,'flash':info,'file':dest.name,'sha256':h.hexdigest(),'bytes':dest.stat().st_size,'elapsed_seconds':time.monotonic()-start,'note':'Complete pre-write user-flash backup. Configuration flash is never written by this tool.'}
    dest.with_suffix('.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf8')
    return dest

def safe_target(snapshot,size):
    if len(snapshot)!=PARTITION['flash_capacity'] or not 128<=size<=SPAN-OFFSET:
        raise ValueError('Incomplete flash backup or invalid target size')
    target=(size+OFFSET+65535)&~65535;region=snapshot[BASE:BASE+target];old_end=0
    h=snapshot[BASE:BASE+64]
    if len(h)==64:
        magic,fmt,n,payload_crc,abi,generation=struct.unpack_from('<6I',h)
        if magic==MAGIC and fmt==1 and 128<=n<=SPAN-OFFSET and abi in (4,ABI) and generation==PARTITION['model_generation'] and h[56:60]==bytes(4) and zlib.crc32(h[:60])==struct.unpack_from('<I',h,60)[0]:
            previous=snapshot[BASE+OFFSET:BASE+OFFSET+n]
            if zlib.crc32(previous)!=payload_crc or sha(previous)!=h[24:56].hex():
                raise ValueError('Existing committed model payload does not match its CRC/SHA; preserve backup and inspect before replacing')
            old_end=(n+OFFSET+65535)&~65535
    if any(v!=255 for v in region[old_end:]):raise ValueError('Reserved high-address target contains unrecognized data. Nothing erased; inspect the backup and actual board flash map.')
    return target

def provision(client,model,directory):
    m=validate_model(model);info=client.info();validate_info(info)
    print('[1/6] Fresh complete pre-write backup',flush=True)
    saved=backup(client,directory,info);before=saved.read_bytes();target=safe_target(before,len(model))
    print(f'[2/6] Verify target and arm: 0x{BASE:06x}..0x{BASE+target-1:06x}',flush=True)
    client.transact(0x22,struct.pack('<4I',len(model),m['crc32'],info['jedec'],0x36564f4c),timeout=120)
    print('[3/6] Erase model target',flush=True)
    for off in range(0,target,65536):
        client.transact(0x23,struct.pack('<I',off),timeout=10)
        print(f'Erase {off+65536}/{target}',flush=True)
    print('[4/6] Program model; board verifies each page',flush=True)
    for off in range(0,len(model),256):
        client.transact(0x24,struct.pack('<I',off)+model[off:off+256],timeout=10)
        if off//65536!=(off+256)//65536 or off+256>=len(model):
            print(f'Program {min(off+256,len(model))}/{len(model)}',flush=True)
    print('[5/6] Board CRC verification and final header commit',flush=True)
    client.transact(0x25,bytes.fromhex(m['sha256']),timeout=120)
    print('[6/6] Read back the entire model and audit protected low 8 MiB',flush=True)
    h=bytearray()
    for a in range(0,len(model),1000):
        h.extend(client.read_flash(BASE+OFFSET+a,min(1000,len(model)-a)))
        if a//262144!=(a+min(1000,len(model)-a))//262144 or len(h)==len(model):
            print(f'Model readback {len(h)}/{len(model)}',flush=True)
    if bytes(h)!=model:raise ValueError('Final complete model readback mismatch')
    # Check all bytes below the model partition, not merely a few sentinels.
    digest=hashlib.sha256()
    for a in range(0,BASE,1000):
        count=min(1000,BASE-a);digest.update(client.read_flash(a,count))
        if a//262144!=(a+count)//262144 or a+count==BASE:
            print(f'Low-address audit {a+count}/{BASE}',flush=True)
    if digest.hexdigest()!=sha(before[:BASE]):raise ValueError('Low-address preservation audit failed; preserve backup and stop')
    report={'model':m,'flash':info,'backup':str(saved.resolve()),'payload_readback':'byte-identical','low_8MiB':'SHA256 unchanged','status':'MODEL_WRITTEN_COLD_BOOT_ACCEPTANCE_REQUIRED'}
    saved.with_suffix('.write.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8');return report

def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--port',required=True);sp=ap.add_subparsers(dest='action',required=True)
    sp.add_parser('inspect');b=sp.add_parser('backup');b.add_argument('--directory',type=Path,required=True)
    w=sp.add_parser('write');w.add_argument('--model',type=Path,required=True);w.add_argument('--backup-directory',type=Path,required=True);w.add_argument('--confirm-user-flash',action='store_true',required=True)
    a=ap.parse_args();serial=PacedSerial(WinSerial(a.port))
    try:
        client=Client(serial)
        if a.action=='inspect':result=client.info()
        elif a.action=='backup':result={'backup':str(backup(client,a.directory,client.info()).resolve())}
        else:result=provision(client,a.model.read_bytes(),a.backup_directory)
        print(json.dumps(result,indent=2))
    finally:serial.close()
if __name__=='__main__':main()
