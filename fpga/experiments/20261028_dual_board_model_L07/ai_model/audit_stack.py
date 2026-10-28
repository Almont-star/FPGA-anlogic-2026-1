"""Conservative RV32 linked-ELF stack/call-graph audit, including compiler runtime.
Direct and tail calls conservatively retain the caller's complete frame. The only
indirect production call is BFProgress, hard-wired by main to progress(). No IRQ,
recursive function, dynamic alloca, compressed instruction or stack switching is allowed.
"""
from pathlib import Path
import hashlib,json,struct,re
ROOT=Path(__file__).resolve().parents[1];BUILD=ROOT/'ai_model/build'
def signed(x,n):return x-(1<<n) if x&(1<<(n-1)) else x
def main():
 e=(BUILD/'firmware.elf').read_bytes();h=struct.unpack_from('<16sHHIIIIIHHHHHH',e);assert h[2]==243 and h[7]==0
 sections=[struct.unpack_from('<10I',e,h[6]+i*h[11]) for i in range(h[12])];functions={};symbols={}
 for s in sections:
  if s[1]!=2:continue
  strings=sections[s[6]];names=e[strings[4]:strings[4]+strings[5]]
  for off in range(s[4],s[4]+s[5],s[9]):
   name,value,size,info,other,ndx=struct.unpack_from('<IIIBBH',e,off)
   name=names[name:names.find(b'\0',name)].decode();symbols[name]=value
   if info&15!=2 or not size:continue
   functions[value]={'name':name,'size':size,'frame':0,'calls':set(),'indirect':[]}
 data=(BUILD/'firmware.bin').read_bytes();assert 'progress' in [v['name'] for v in functions.values()]
 progress=next(a for a,v in functions.items() if v['name']=='progress');unknown=[]
 for address,f in functions.items():
  for pc in range(address,address+f['size'],4):
   word=struct.unpack_from('<I',data,pc)[0];op=word&127;rd=(word>>7)&31;rs1=(word>>15)&31;imm=signed(word>>20,12)
   assert word&3==3,(f['name'],hex(pc),'compressed')
   if rd==2 and op in (0x13,0x33,0x37,0x17,0x03,0x67,0x6f):
    if op==0x13 and (word>>12)&7==0 and rs1==2:
     f['frame']+=max(-imm,0)
    else:unknown.append({'function':f['name'],'pc':pc,'instruction':hex(word),'reason':'unrecognized SP assignment'})
   target=None
   if op==0x6f:
    jump=signed(((word>>31)<<20)|(((word>>12)&255)<<12)|(((word>>20)&1)<<11)|(((word>>21)&1023)<<1),21);target=pc+jump
   elif op==0x67:
    if rd==0 and rs1==1 and imm==0:continue
    if pc>=address+4:
     prev=struct.unpack_from('<I',data,pc-4)[0]
     if prev&127==0x17 and (prev>>7)&31==rs1:target=((pc-4)+signed(prev&0xfffff000,32)+imm)&0xffffffff
    if target is None:
     if rd==1:
      # Only the private BFProgress callback, never a wire/host-provided pointer.
      if f['name']!='bf_accel_net':unknown.append({'function':f['name'],'pc':pc,'reason':'unexpected indirect call'})
      else:f['calls'].add(progress);f['indirect'].append({'pc':pc,'target':'progress','basis':'bf_run_verified progress argument comes exclusively from main static progress callback'})
     else:
      if f['name']=='main' and rd==0 and rs1==10:
       text=(BUILD/'assembly/main.s').read_text();tables=re.findall(r'(\.LJTI\w+):\n((?:\s*\.word\s+\.LBB\w+\n)+)',text)
       assert len(tables)==1
       symbol,entries=tables[0];count=entries.count('.word');assert symbol in symbols and count==10
       targets=struct.unpack_from('<'+str(count)+'I',data,symbols[symbol]);assert all(address<=x<address+f['size'] for x in targets)
       f['indirect'].append({'pc':pc,'target':'internal command switch jump table','linked_table_address':symbols[symbol],'table_entries':count,'targets':list(targets)})
      else:unknown.append({'function':f['name'],'pc':pc,'reason':'unresolved indirect jump'})
   if target is not None and not address<=target<address+f['size']:
    if target in functions:f['calls'].add(target)
    else:unknown.append({'function':f['name'],'pc':pc,'target':target,'reason':'unresolved direct call/tail'})
 assert not unknown,unknown
 memo={}
 def depth(addr,active=()):
  assert addr not in active,('recursive call',*[functions[a]['name'] for a in (*active,addr)])
  if addr in memo:return memo[addr]
  f=functions[addr];best=(0,[])
  for called in f['calls']:
   candidate=depth(called,(*active,addr))
   if candidate[0]>best[0]:best=candidate
  memo[addr]=(f['frame']+best[0],[f['name'],*best[1]]);return memo[addr]
 all_depths={f['name']:depth(a) for a,f in functions.items()};needed,path=all_depths['main'];assert needed<=8192
 report={'status':'PASS_CONSERVATIVE_STATIC_BOUND','elf_sha256':hashlib.sha256(e).hexdigest(),'firmware_bin_sha256':hashlib.sha256(data).hexdigest(),'stack_reserved_bytes':8192,'main_worst_case_bytes':needed,'worst_call_path':path,'functions':[{**{k:v for k,v in f.items() if k!='calls'},'address':a,'calls':[functions[c]['name'] for c in sorted(f['calls'])],'subtree_bound':depth(a)[0]} for a,f in sorted(functions.items())],'assumptions':['No interrupts enabled in start.S/main, no stack switching','All BFProgress pointers in production originate at static main progress()','Sum of all negative SP adjustments per function and caller frame retained across tail calls is conservative','All linked compiler runtime functions included; no unresolved direct calls or stack assignments']}
 (BUILD/'stack_audit.json').write_text(json.dumps(report,indent=2)+'\n');(BUILD/'stack_usage.txt').write_text('Conservative linked RV32 ELF audit: '+str(needed)+' / 8192 bytes\nPath: '+' -> '.join(path)+'\nSee stack_audit.json for function frames, calls and assumptions.\n');print('PASS linked ELF stack bound:',needed,'/8192 bytes',' -> '.join(path))
if __name__=='__main__':main()
