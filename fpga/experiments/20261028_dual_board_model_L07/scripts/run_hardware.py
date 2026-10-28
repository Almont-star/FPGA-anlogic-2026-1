import hashlib
"""L06 hardware regression: full GPIO image packets, SPI byte engine, actual RV32 MMIO."""
from pathlib import Path
import subprocess,struct,zlib,binascii,json,time
R=Path(__file__).resolve().parents[1];AI=R/'extracted/fpga2';RTL=AI/'fpga/rtl';OUT=R/'tests/hardware';OUT.mkdir(parents=True,exist_ok=True)
IV=Path('C:/iverilog/bin/iverilog.exe');VVP=IV.with_name('vvp.exe')
def packet(fid,bad=False):
 p=bytes((i*7+11)%256 for i in range(43200));h=struct.pack('<4sBBBBI10HI',bytes.fromhex('d9a6c35a'),2,32,1,0,fid,1280,720,160,90,0,0,1280,720,43200 &65535,0,0) if False else bytearray(32)
 h[:8]=bytes.fromhex('d9a6c35a02200100');struct.pack_into('<I8HI',h,8,fid,1280,720,160,90,0,0,1280,720,len(p));w=bytearray(h)
 for j,k in enumerate(range(0,len(p),512)):
  b=struct.pack('<HH',j,min(512,len(p)-k))+p[k:k+512];w+=b+struct.pack('>H',binascii.crc_hqx(b,65535))
 w+=struct.pack('<I',zlib.crc32(h[4:]+p)^(1 if bad else 0));return w,p
for name,fid,bad in [('bad',10,True),('good',11,False)]:
 wire,p=packet(fid,bad);(OUT/(name+'.hex')).write_text(''.join(f'{b:02x}\n' for b in wire))
wirelen=len(wire)
bench=r"""`timescale 1ns/1ps
module tb_l06_hardware;
reg clk=0;always #10 clk=~clk;reg resetn=0;
reg [7:0] data=0;reg req=0,sel=0,wr=0;reg [7:0] addr=0;reg [31:0] wd=0;
wire ack,ret;wire [31:0] rd;wire pending,err;
l06_link #(.UART_DIVISOR(4)) dut(.clk(clk),.resetn(resetn),.link_data(data),.link_req(req),.link_ack(ack),.link_return(ret),.select(sel),.write(wr),.addr(addr),.wdata(wd),.rdata(rd),.pending(pending),.link_error(err));
reg ssel=0,swr=0;reg [7:0] sa=0;reg [31:0] swd=0;wire [31:0] srd;wire cs,sck,mosi;
l06_spi spi(.clk(clk),.resetn(resetn),.select(ssel),.write(swr),.addr(sa),.wdata(swd),.rdata(srd),.csn(cs),.sclk(sck),.mosi(mosi),.miso(mosi));
reg [7:0] bytes[0:43745];integer i,t,edges;reg [7:0] got;
task putreg;input[7:0]a;input[31:0]v;begin @(negedge clk);sel=1;wr=1;addr=a;wd=v;@(negedge clk);sel=0;wr=0;end endtask
task getreg;input[7:0]a;input[31:0]v;begin @(negedge clk);addr=a;repeat(3)@(negedge clk);if(rd!==v)$fatal(1,"MMIO addr%h wanted%h got%h",a,v,rd);end endtask
task putspi;input[7:0]a;input[31:0]v;begin @(negedge clk);ssel=1;swr=1;sa=a;swd=v;@(negedge clk);ssel=0;swr=0;end endtask
task sendbyte;input[7:0]b;begin
 @(negedge clk);data=b;repeat(4)@(negedge clk);req=1;t=0;
 while(!ack&&t<100)begin @(negedge clk);t=t+1;end
 if(!ack)$fatal(1,"GPIO ACK high timeout byte%d",i);req=0;t=0;
 while(ack&&t<100)begin @(negedge clk);t=t+1;end
 if(ack)$fatal(1,"GPIO ACK low timeout");repeat(5)@(negedge clk);
end endtask
always@(posedge sck)edges=edges+1;
initial begin
 edges=0;repeat(5)@(negedge clk);resetn=1;repeat(25)@(negedge clk);
 // No model ready: input request cannot get acknowledged.
 req=1;repeat(30)@(negedge clk);if(ack)$fatal(1,"disabled RX accepted byte");req=0;
 putreg(24,1);repeat(15)@(negedge clk);
 $readmemh("BAD_HEX",bytes);for(i=0;i<WIRELEN;i=i+1)sendbyte(bytes[i]);repeat(8)@(negedge clk);
 if(pending||!err)$fatal(1,"corrupt frame published or error missing");getreg(12,32'h10000);
 putreg(24,2);$readmemh("GOOD_HEX",bytes);for(i=0;i<WIRELEN;i=i+1)sendbyte(bytes[i]);repeat(8)@(negedge clk);
 if(!pending||err)$fatal(1,"good frame missing/sticky error");getreg(4,11);getreg(8,PIXELCRC);getreg(12,32'h10001);
 putreg(16,0);getreg(20,11);putreg(16,1);getreg(20,18);putreg(16,43199);getreg(20,LASTBYTE);
 // Freeze includes physical byte acceptance, not merely a firmware flag.
 req=1;data=8'hd9;repeat(40)@(negedge clk);if(ack)$fatal(1,"locked frame ACKed next byte");getreg(4,11);req=0;
 putreg(16,43200);if(!err)$fatal(1,"illegal buffer offset not flagged");putreg(24,3);
 // SPI byte mode0, full duplex, software-controlled CS.
 if(!cs||sck)$fatal(1,"SPI reset state");putspi(0,0);putspi(4,8'ha5);
 t=0;sa=8;#1;while(srd[0]&&t<100)begin @(negedge clk);t=t+1;end
 if(t!=79&&t!=80)$fatal(1,"SPI duration %d",t);sa=4;#1;if(srd!==32'ha5||edges!=8||cs||sck)$fatal(1,"SPI loopback/edges/CS");
 putspi(0,1);if(!cs)$fatal(1,"SPI CS release");
 @(negedge clk);resetn=0;repeat(4)@(negedge clk);resetn=1;repeat(5)@(negedge clk);if(pending||err||ack||!cs)$fatal(1,"cold reset");
 $display("tb_l06_hardware PASS full160x90 CRC bad+recovery locked MMIO SPI reset");$finish;
end
initial begin #100000000;$fatal(1,"global timeout");end
endmodule
"""
bench=bench.replace('BAD_HEX',(OUT/'bad.hex').resolve().as_posix()).replace('GOOD_HEX',(OUT/'good.hex').resolve().as_posix()).replace('WIRELEN',str(wirelen)).replace('PIXELCRC',"32'h%08x"%zlib.crc32(p)).replace('LASTBYTE',str(p[-1]))
(OUT/'tb_l06_hardware.v').write_text(bench)
sources=[RTL/n for n in ['l06_link.v','l06_gpio_byte_rx.v','image_frame_rx.v','bf_uart.v','l06_spi.v']]
def run(name,sources,bench):
 start=time.monotonic();exe=OUT/(name+'.vvp');cmd=[str(IV),'-g2012','-s',name,'-o',str(exe),str(bench),*map(str,sources)]
 c=subprocess.run(cmd,capture_output=True,text=True);(OUT/(name+'_compile.log')).write_text(c.stdout+c.stderr);c.check_returncode()
 p=subprocess.run([str(VVP),str(exe)],capture_output=True,text=True,timeout=180);(OUT/(name+'_run.log')).write_text(p.stdout+p.stderr);print(p.stdout+p.stderr,flush=True);p.check_returncode();assert name+' PASS' in p.stdout
 return {'name':name,'passed':True,'seconds':time.monotonic()-start}
results=[run('tb_l06_hardware',sources,OUT/'tb_l06_hardware.v')]
(OUT/'summary.json').write_text(json.dumps({'passed':True,'scope':'full GPIO image/locked MMIO/SPI module test; not whole CNN inference','tests':results,'sources_sha256':{str(p.relative_to(R)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sources if p.is_file()}},indent=2))
def ins_i(op,rd,f3,rs1,imm):return ((imm&4095)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def sw(rs2,rs1,imm):return ((imm&4064)<<20)|(rs2<<20)|(rs1<<15)|(2<<12)|((imm&31)<<7)|35
def branch(rs1,rs2,off):return (((off>>12)&1)<<31)|(((off>>5)&63)<<25)|(rs2<<20)|(rs1<<15)|(1<<12)|(((off>>1)&15)<<8)|(((off>>11)&1)<<7)|99
prog=[];fix=[]
def emit(v):prog.append(v)
def bne(a,b,label):fix.append((len(prog),a,b,label));emit(0)
emit(0x200002b7) # lui t0,0x20000
emit(ins_i(19,6,0,0,0));emit(sw(6,5,768));emit(ins_i(3,7,2,5,768));bne(7,0,'fail')
emit(ins_i(19,6,0,0,165));emit(sw(6,5,772));poll=len(prog)
emit(ins_i(3,7,2,5,776));emit(ins_i(19,7,7,7,1));bne(7,0,'poll')
emit(ins_i(3,7,2,5,772));bne(7,6,'fail')
emit(ins_i(19,6,0,0,1));emit(sw(6,5,536));emit(ins_i(3,7,2,5,512));emit(ins_i(19,7,7,7,16));emit(ins_i(19,6,0,0,16));bne(7,6,'fail')
emit(0x12345337);emit(ins_i(19,6,0,6,0x678));emit(sw(6,5,12));emit(0x0000006f);fail=len(prog)
emit(ins_i(19,6,0,0,-1));emit(sw(6,5,12));emit(0x0000006f)
for n,a,b,label in fix:prog[n]=branch(a,b,4*((poll if label=='poll' else fail)-n))
fw=OUT/'cpu_mmio.hex';fw.write_text(''.join(f'{v:08x}\n' for v in prog+[0]*(6144-len(prog))))
cpu=r'''`timescale 1ns/1ps
module tb_l06_cpu;
reg clk=0;always #10 clk=~clk;reg resetn=0;wire ev,ew;wire[8:0]ea;wire[31:0]ed,er,lr,sr;wire[31:0]progress;wire trap,fault,started;wire cs,sck,mosi;integer spi_writes=0,link_writes=0;
bface_soc #(.FIRMWARE("CPU_HEX"),.CNN_MAX_K(16)) soc(.clk(clk),.resetn(resetn),.uart_rx(1'b1),.uart_tx(),.ddr_ready(1'b1),.ddr_error(1'b0),.line_req(),.line_write(),.line_addr(),.line_wdata(),.line_done(1'b0),.line_rdata(128'b0),.line_error(1'b0),.ext_valid(ev),.ext_write(ew),.ext_addr(ea),.ext_wdata(ed),.ext_rdata(er),.trap(trap),.progress(progress),.fault(fault),.firmware_started(started));
assign er=ea[8]?sr:lr;
l06_link link(.clk(clk),.resetn(resetn),.link_data(8'b0),.link_req(1'b0),.link_ack(),.link_return(),.select(ev&&!ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(lr),.pending(),.link_error());
l06_spi spi(.clk(clk),.resetn(resetn),.select(ev&&ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(sr),.csn(cs),.sclk(sck),.mosi(mosi),.miso(mosi));
always@(posedge clk)if(resetn)begin
 if(ev&&ew&&ea==9'h104)spi_writes<=spi_writes+1;
 if(ev&&ew&&ea==9'h018)link_writes<=link_writes+1;
 if(trap||fault)$fatal(1,"CPU fault/trap progress%h",progress);
 if(progress==32'hffffffff)$fatal(1,"CPU MMIO check failed");
 if(progress==32'h12345678)begin if(spi_writes!=1||link_writes!=1||!started)$fatal(1,"MMIO writes duplicated");$display("tb_l06_cpu PASS actual RV32 executes SPI polling/read and link control/status, no duplicate side effects");$finish;end
end
initial begin repeat(6)@(negedge clk);resetn=1;end
initial begin #2000000;$fatal(1,"CPU timeout progress%h",progress);end
endmodule
'''.replace('CPU_HEX',fw.resolve().as_posix())
(OUT/'tb_l06_cpu.v').write_text(cpu)
cpu_sources=sources+[RTL/n for n in ['bface_soc.v','bf_cache.v','bf_line_arbiter.v','bf_cnn_accel.v','bf_requant_pipe.v','bf_accel_mem.v']]+[AI/'third_party/picorv32/picorv32.v']
results.append(run('tb_l06_cpu',cpu_sources,OUT/'tb_l06_cpu.v'))
(OUT/'summary.json').write_text(json.dumps({'passed':True,'scope':'full GPIO image/locked MMIO/SPI + actual RV32 MMIO test; not whole CNN inference','tests':results,'sources_sha256':{str(p.relative_to(R)):hashlib.sha256(p.read_bytes()).hexdigest() for p in cpu_sources if p.is_file()}},indent=2))
