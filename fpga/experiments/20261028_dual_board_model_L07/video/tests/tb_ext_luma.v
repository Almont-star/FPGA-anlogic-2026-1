`timescale 1ns/1ps
module tb_ext_luma;
 reg clk=0,rst=0,sof=0,valid=0,err=0;reg[95:0] rgb=0;always #5 clk=~clk;
 wire pub,ok;wire[7:0] mean;
 xt_luma_meter_96 #(.WIDTH(16),.HEIGHT(4)) dut(clk,rst,sof,valid,err,rgb,pub,ok,mean);
 integer results=0;reg last_ok;reg[7:0] last_mean;
 always @(posedge clk)if(pub)begin results=results+1;last_ok=ok;last_mean=mean;end
 task frame;input integer beats;input[23:0] pixel;input integer inject;integer n;begin
  @(negedge clk);sof=1;valid=0;@(negedge clk);sof=0;
  for(n=0;n<beats;n=n+1)begin valid=1;rgb={4{pixel}};err=inject&&n==3;@(negedge clk);end
  valid=0;err=0;repeat(12)@(negedge clk);
 end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;
  frame(16,24'h606060,0);frame(16,24'hff0000,0);
  if(results!=1||!last_ok||last_mean!=96)$fatal(1,"mean96 %d %d",results,last_mean);
  frame(15,24'hffffff,0);if(!last_ok||last_mean!=63)$fatal(1,"RGB weights");
  frame(17,24'hffffff,0);if(last_ok)$fatal(1,"short accepted");
  frame(16,24'h010101,1);if(last_ok)$fatal(1,"long accepted");
  frame(16,24'hffffff,0);if(last_ok)$fatal(1,"error accepted");
  // SOF shares the first valid beat, with the next SOF separated from valid.
  @(negedge clk);sof=1;valid=1;rgb={4{24'h000000}};
  @(negedge clk);sof=0;repeat(15)@(negedge clk);valid=0;repeat(12)@(negedge clk);
  if(!last_ok||last_mean!=255)$fatal(1,"mean255");
  frame(16,24'h010101,0);if(!last_ok||last_mean!=0)$fatal(1,"SOF valid accounting");
  $display("tb_ext_luma PASS");$finish;
 end
 initial begin #100000;$fatal(1,"timeout");end
endmodule
