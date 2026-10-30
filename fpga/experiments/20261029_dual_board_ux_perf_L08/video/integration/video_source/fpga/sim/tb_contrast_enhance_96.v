`timescale 1ns/1ps
module tb_contrast_enhance_96;
 reg clk=0,rst=0,en=0,last=0,user=0,valid=0;reg[95:0]data=0;
 wire[95:0]out;wire ol,ou,ov,active;integer x,c,exp;
 always#5 clk=~clk;
 contrast_enhance_96 dut(.I_clk(clk),.I_rst_n(rst),.I_enable(en),.I_tdata(data),.I_tlast(last),.I_tuser(user),.I_tvalid(valid),.O_tdata(out),.O_tlast(ol),.O_tuser(ou),.O_tvalid(ov),.O_enable_active(active));
 initial begin
  repeat(2)@(negedge clk);rst=1;
  @(negedge clk);en=1;user=1;valid=0;
  @(posedge clk);#1;if(!active||!ou||ov)$fatal(1,"enhance SOF without pixel ignored");
  for(x=0;x<256;x=x+1)begin
   @(negedge clk);user=0;valid=1;last=x[0];data={12{8'(x)}};
   @(posedge clk);#1;
   exp=x+x/4-32;if(exp<0)exp=0;if(exp>255)exp=255;
   for(c=0;c<12;c=c+1)if(out[c*8+:8]!==8'(exp))$fatal(1,"contrast x=%d c=%d wrong",x,c);
   if(!ov||ou||ol!==last)$fatal(1,"enhance flags misaligned");
  end
  @(negedge clk);en=0;data={12{8'd64}};
  @(posedge clk);#1;if(out!=={12{8'd48}}||!active)$fatal(1,"enhance changed mid-frame");
  @(negedge clk);user=1;
  @(posedge clk);#1;if(out!==data||active||!ou)$fatal(1,"bypass SOF failed");
  @(negedge clk);valid=0;user=0;
  @(posedge clk);#1;if(ov||ou)$fatal(1,"bubble flags wrong");
  $display("tb_contrast_enhance_96 PASS");$finish;
 end
endmodule
