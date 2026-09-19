`timescale 1ns/1ps
module tb_bitblt_full;
 localparam W=16, H=8, STRIDE=W*2, FRAME=H*STRIDE, SRC=0, DST=FRAME;
 reg clk=0,resetn=0,vblank=0;
 reg [15:0] apb_paddr=0; reg apb_psel=0,apb_penable=0,apb_pwrite=0; reg [31:0] apb_pwdata=0;
 wire [31:0] apb_prdata;wire apb_pready,apb_pslverror;
 wire mem_valid,mem_write;wire [31:0] mem_addr;wire [15:0] mem_wdata;wire [15:0] mem_rdata;wire mem_ready;
 wire [31:0] display_base;wire busy,done,error;
 reg [15:0] mem [0:255]; integer i,errors=0;
 always #5 clk=~clk;
 assign mem_ready=1'b1; assign mem_rdata=mem[mem_addr>>1];
 always @(posedge clk) if(mem_valid&&mem_write&&mem_ready) mem[mem_addr>>1]<=mem_wdata;
 bitblt_full dut(.clk(clk),.resetn(resetn),.vblank(vblank),.apb_paddr(apb_paddr),.apb_psel(apb_psel),.apb_penable(apb_penable),.apb_pwrite(apb_pwrite),.apb_pwdata(apb_pwdata),.apb_prdata(apb_prdata),.apb_pready(apb_pready),.apb_pslverror(apb_pslverror),.mem_valid(mem_valid),.mem_write(mem_write),.mem_addr(mem_addr),.mem_wdata(mem_wdata),.mem_rdata(mem_rdata),.mem_ready(mem_ready),.display_base(display_base),.busy(busy),.done(done),.error(error));
 task write_reg(input [15:0] a,input [31:0] d); begin
  @(negedge clk);apb_paddr=a;apb_pwdata=d;apb_psel=1;apb_pwrite=1;apb_penable=0;
  @(negedge clk);apb_penable=1;
  @(negedge clk);apb_psel=0;apb_penable=0;apb_pwrite=0;apb_paddr=0;apb_pwdata=0;
 end endtask
 task wait_done; begin while(!done) @(posedge clk); @(posedge clk); end endtask
 task program_common(input [31:0] s,input [31:0] d,input [15:0] w,input [15:0] h); begin
  write_reg(16'h08,s);write_reg(16'h0c,d);write_reg(16'h10,STRIDE);write_reg(16'h14,STRIDE);write_reg(16'h18,{h,w});
 end endtask
 task check_pixel(input integer index,input [15:0] value,input [255:0] name); begin
  if(mem[index]!==value)begin $display("FAIL %s got=%h expect=%h",name,mem[index],value);errors=errors+1;end
 end endtask
 initial begin
  for(i=0;i<256;i=i+1)mem[i]=0;
  repeat(3)@(posedge clk);resetn=1;
  // Fill a 4x2 red rectangle in the back frame.
  program_common(0,DST+2*(2*W+3),4,2);write_reg(16'h1c,16'hf800);write_reg(16'h00,32'h1);wait_done;
  check_pixel((DST>>1)+2*W+3,16'hf800,"fill first pixel");check_pixel((DST>>1)+3*W+6,16'hf800,"fill last pixel");
  // Copy it to a non-overlapping position.
  program_common(DST+2*(2*W+3),DST+2*(4*W+8),4,2);write_reg(16'h00,32'h3);wait_done;
  check_pixel((DST>>1)+4*W+8,16'hf800,"copy first pixel");check_pixel((DST>>1)+5*W+11,16'hf800,"copy last pixel");
  // 50% alpha red over blue produces approximately 0x780f in RGB565.
  mem[(SRC>>1)+0]=16'hf800;mem[(DST>>1)+0]=16'h001f;
  program_common(SRC,DST,1,1);write_reg(16'h28,8'd128);write_reg(16'h00,32'h5);wait_done;
  check_pixel(DST>>1,16'h780f,"alpha blend");
  // Transparent magenta must leave the destination untouched.
  mem[(SRC>>1)+1]=16'hf81f;mem[(DST>>1)+1]=16'h07e0;
  program_common(SRC+2,DST+2,1,1);write_reg(16'h2c,16'hf81f);write_reg(16'h00,32'h7);wait_done;
  check_pixel((DST>>1)+1,16'h07e0,"color key skip");
  // Display base changes only when vblank is observed.
  write_reg(16'h24,DST);repeat(3)@(posedge clk);if(display_base!==0)begin $display("FAIL swapped outside vblank");errors=errors+1;end
  @(negedge clk);vblank=1;@(negedge clk);vblank=0;repeat(2)@(posedge clk);
  if(display_base!==DST)begin $display("FAIL vblank swap");errors=errors+1;end
  if(errors==0)$display("ALL FULL BITBLT TESTS PASS");else $fatal(1,"full bitblt errors=%0d",errors);
  $finish;
 end
endmodule
