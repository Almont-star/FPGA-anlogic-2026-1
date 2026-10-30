`timescale 1ns/1ps
module tb_ext_hud;
 reg clk=0,rst=0,vs=0,hs=0,de=0;reg[23:0] data=24'h556677;reg[1:0] hud=0;wire ovs,ohs,ode;wire[23:0] out;
 always #5 clk=~clk;
 xt_ext_hud dut(clk,rst,vs,hs,de,data,hud,2'd3,3'd4,3'd2,8'd96,16'd1990,16'd80,1'b1,32'd123456,32'd100000,32'd234567,ovs,ohs,ode,out);
 task sync;begin @(negedge clk);vs=1;repeat(3)@(negedge clk);vs=0;repeat(220)@(negedge clk);end endtask
 integer x,y,ink=0;reg[23:0] compact_detail;
 initial begin
  repeat(4)@(negedge clk);rst=1;sync();
  if(dut.digits[0]!==40'h0000123456||dut.digits[4]!==40'h0000001990||dut.digits[5]!==40'h0000000080)$fatal(1,"decimal format %h %h",dut.digits[0],dut.digits[4]);
  for(y=0;y<33;y=y+1)begin
   for(x=0;x<1100;x=x+1)begin
    @(negedge clk);de=1;@(posedge clk);#1;
    if(!ode||ovs||ohs)$fatal(1,"video control delay");
    if((x<176||y<16||y>=32)&&out!==data)$fatal(1,"compact overwrote non-HUD/logo %d %d",x,y);
    if(x>=176&&x<1072&&y>=16&&y<32&&out==24'hfff200)ink=ink+1;
   end
   @(negedge clk);de=0;repeat(3)@(negedge clk);
  end
  if(ink<100)$fatal(1,"no text");
  hud=2;sync();
  for(x=0;x<1100;x=x+1)begin @(negedge clk);de=1;@(posedge clk);#1;if(out!==data)$fatal(1,"hidden not transparent");end
  @(negedge clk);de=0;hud=1;sync();
  if(dut.hud!=1)$fatal(1,"detail selection");
  $display("tb_ext_hud PASS");$finish;
 end
 initial begin #1000000;$fatal(1,"timeout");end
endmodule
