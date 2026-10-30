`timescale 1ns/1ps
module tb_switch_control;
 reg clk=0,rst=0;reg[1:0]sw=3;wire[1:0]out;
 always#5 clk=~clk;
 switch_control #(.DEBOUNCE_CYCLES(3),.COUNT_WIDTH(2))dut(.I_clk(clk),.I_rst_n(rst),.I_switch(sw),.O_switch(out));
 initial begin
  repeat(2)@(negedge clk);rst=1;
  @(negedge clk);sw=0;
  @(negedge clk);sw=3;
  repeat(8)@(negedge clk);
  if(out!==3)$fatal(1,"short switch glitch passed filter");
  sw=2;repeat(8)@(negedge clk);if(out!==2)$fatal(1,"SW1 did not settle independently");
  sw=0;repeat(8)@(negedge clk);if(out!==0)$fatal(1,"SW4 did not settle");
  sw=3;repeat(8)@(negedge clk);if(out!==3)$fatal(1,"switch return incorrect");
  $display("tb_switch_control PASS");$finish;
 end
endmodule
