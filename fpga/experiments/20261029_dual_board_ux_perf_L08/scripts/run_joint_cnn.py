"""Run compiled RV32 C through the actual cache/arbiter/16-lane CNN RTL.
Kernel scope exercises the production dispatcher and negative requant test.
Full scope runs production pipeline.c+accel.c against the actual detector model.
These diagnostic entrypoints omit board boot/Flash; no CNN result is replaced.
"""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess,time
import numpy as np
ROOT=Path(__file__).resolve().parents[1];AI=ROOT/'extracted/fpga2';FW=AI/'firmware';RTL=AI/'fpga/rtl'
ZIG=Path('C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe')
IV=Path('C:/iverilog/bin/iverilog.exe');VVP=IV.with_name('vvp.exe')
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--scope',choices=['kernel','full'],default='kernel');ap.add_argument('--timeout',type=int,default=14400);a=ap.parse_args()
 out=ROOT/'tests'/('joint_'+a.scope);out.mkdir(exist_ok=True)
 entry='#include "bface.h"\n#include "accel.h"\n#include <string.h>\n#define MMIO (*(volatile uint32_t*)0x2000000cu)\n'
 if a.scope=='kernel':
  entry+='#define BF_HW_CNN 1\n#include "kernel_selftest.h"\nint main(void){bf_accel_clear_deadline();MMIO=0x10000000;int e=bf_kernel_selftest();MMIO=e?(0xf0000000u|e):0x12345678;for(;;);}\n'
 else:
  entry+='static void progress(uint32_t x){MMIO=x;}\nint main(void){BFResult r;bf_accel_clear_deadline();bf_accel_set_deadline(0);MMIO=0x10000000;int e=bf_run_verified((void*)0x10000000u,(void*)0x10800000u,(void*)0x11000000u,(void*)0x10880000u,&r,progress,0);memcpy((void*)0x13e20000u,&r,sizeof(r));bf_accel_sync();MMIO=e<0?0xf0000000u|(-e):0x12345678;for(;;);}\n'
 (out/'entry.c').write_text(entry)
 common=[str(ZIG),'cc','-target','riscv32-freestanding','-mcpu=baseline_rv32+m-a-c-d-f','-mabi=ilp32','-mno-relax'];flags=['-ffreestanding','-fno-builtin','-fno-strict-aliasing','-ffunction-sections','-fdata-sections','-msmall-data-limit=0','-Oz','-I'+str(FW)]
 units=[FW/'start.S',out/'entry.c',FW/'kernels.c',FW/'accel.c',FW/'runtime.c']+([FW/'pipeline.c',FW/'l06_image.c'] if a.scope=='full' else [])
 objects=[]
 for i,src in enumerate(units):
  obj=out/(str(i)+'.o');subprocess.run(common+([] if src.suffix=='.S' else flags)+['-c',str(src),'-o',str(obj)],check=True);objects.append(str(obj))
 elf=out/'diagnostic.elf';subprocess.run(common+['-nostdlib','-Wl,--gc-sections,-T,'+str(FW/'link.ld')]+objects+['-o',str(elf)],check=True)
 e=elf.read_bytes();h=struct.unpack_from('<16sHHIIIIIHHHHHH',e);image=bytearray(32768)
 for i in range(h[10]):
  typ,off,va,pa,fs,ms,fl,al=struct.unpack_from('<IIIIIIII',e,h[5]+i*h[9])
  if typ==1 and ms:assert va+ms<24576;image[va:va+fs]=e[off:off+fs]
 hexfile=out/'diagnostic.hex';hexfile.write_text(''.join('%08x\n'%v for v in struct.unpack('<8192I',image)))
 init=''
 if a.scope=='full':
  bundle=ROOT/'ai_model/model.bfb';frame=out/'frame.rgb'
  src=np.load(ROOT/'ai_model/wire_no_face_center.npy').reshape(90,160,3).astype(np.uint32);rgb=np.zeros((384,384,3),dtype=np.uint8)
  qx=np.clip(((2*np.arange(384)+1)*160*128)//384-128,0,159*256);x0=qx>>8;x1=np.minimum(x0+1,159);fx=(qx&255)[:,None]
  for y in range(216):
   q=max(0,min(89*256,((2*y+1)*90*128)//216-128));y0=q>>8;y1=min(y0+1,89);fy=q&255
   aa=src[y0,x0]*(256-fx)+src[y0,x1]*fx;bb=src[y1,x0]*(256-fx)+src[y1,x1]*fx;rgb[y+84]=((aa*(256-fy)+bb*fy+32768)>>16).astype(np.uint8)
  frame.write_bytes(rgb.tobytes())
  for name,source,offset in [('model',bundle,0),('frame',frame,0x800000)]:
   raw=source.read_bytes();raw+=bytes((-len(raw))%16);f=out/(name+'.hex');f.write_text(''.join('%032x\n'%int.from_bytes(raw[i:i+16],'little') for i in range(0,len(raw),16)));init+='$readmemh("'+f.as_posix()+'",mem,'+str(offset//16)+','+str(offset//16+len(raw)//16-1)+');\n'
 tb=r"""`timescale 1ns/1ps
module tb_joint;
reg clk=0;always #10 clk=~clk;reg resetn=0;
wire req,wr,trap,fault;wire[25:0] addr;wire[127:0] wd;reg done=0;reg[127:0] rd=0;wire[31:0] progress;
reg[127:0] mem[0:4194303];integer i,cycles=0,starts=0,reads=0,writes=0;reg[31:0] previous=0;
bface_soc #(.FIRMWARE("HEXFILE"),.BRAM_WORDS(8192)) soc(.clk(clk),.resetn(resetn),.uart_rx(1'b1),.uart_tx(),.ddr_ready(1'b1),.ddr_error(1'b0),.line_req(req),.line_write(wr),.line_addr(addr),.line_wdata(wd),.line_done(done),.line_rdata(rd),.line_error(1'b0),.ext_valid(),.ext_write(),.ext_addr(),.ext_wdata(),.ext_rdata(32'b0),.trap(trap),.fault(fault),.progress(progress),.firmware_started());
always@(posedge clk)begin
 done<=0;
 if(resetn)begin
  cycles<=cycles+1;
  if(req)begin
   if(addr[3:0])$fatal(1,"unaligned DDR line");
   if(wr)begin mem[addr[25:4]]<=wd;writes<=writes+1;end
   else begin rd<=mem[addr[25:4]];reads<=reads+1;end
   done<=1;
  end
  if(soc.accel_we&&soc.addr[7:2]==1&&soc.wdata==1)begin starts<=starts+1;$display("CNN_START %d cycle %d",starts+1,cycles);$fflush();end
  if(progress!==previous)begin previous<=progress;$display("PROGRESS %h cycle %d",progress,cycles);$fflush();end
  if(trap||fault)$fatal(1,"SoC fault/trap at cycle%d pc%h progress%h",cycles,soc.cpu.reg_pc,progress);
  if(progress[31:28]==15)$fatal(1,"firmware numerical failure %h",progress);
  if(progress==32'h12345678)begin
   if(starts<MINSTARTS)$fatal(1,"no real CNN starts");
   $display("tb_joint PASS SCOPE actual compiled RV32 C + 16lane CNN cycles=%d starts=%d reads=%d writes=%d",cycles,starts,reads,writes);
   $writememh("RESULTFILE",mem,4071424,4071431);$finish;
  end
  if(cycles>MAXCYCLES)$fatal(1,"cycle budget exceeded");
 end
end
initial begin for(i=0;i<4194304;i=i+1)mem[i]=0;INIT repeat(8)@(negedge clk);resetn=1;end
endmodule
"""
 tb=tb.replace('HEXFILE',hexfile.as_posix()).replace('INIT',init).replace('MINSTARTS','5' if a.scope=='kernel' else '1').replace('SCOPE',a.scope).replace('MAXCYCLES','1000000' if a.scope=='kernel' else '1450000000').replace('RESULTFILE',(out/'result.hex').as_posix())
 bench=out/'tb_joint.v';bench.write_text(tb);exe=out/'joint.vvp'
 sources=[RTL/n for n in ['bface_soc.v','bf_uart.v','bf_cache.v','bf_line_arbiter.v','bf_cnn_accel.v','bf_requant_pipe.v','bf_accel_mem.v']]+[AI/'third_party/picorv32/picorv32.v']
 c=subprocess.run([str(IV),'-g2012','-s','tb_joint','-o',str(exe),str(bench),*map(str,sources)],capture_output=True,text=True);(out/'compile.log').write_text(c.stdout+c.stderr);c.check_returncode()
 start=time.monotonic()
 with (out/'run.log').open('w') as log:p=subprocess.run([str(VVP),str(exe)],stdout=log,stderr=subprocess.STDOUT,timeout=a.timeout)
 text=(out/'run.log').read_text();print(text);p.check_returncode();assert 'tb_joint PASS' in text
 report={'passed':True,'scope':a.scope,'diagnostic_entrypoint':True,'production_C_units':{str(p.relative_to(AI)):hashlib.sha256(p.read_bytes()).hexdigest() for p in units if p.is_relative_to(AI)},'firmware_hex_sha256':hashlib.sha256(hexfile.read_bytes()).hexdigest(),'seconds':time.monotonic()-start,'limitations':'Does not test Flash boot, full production main or GPIO; no CNN result substitution.'}
 (out/'summary.json').write_text(json.dumps(report,indent=2))
if __name__=='__main__':main()
