`timescale 1ns/1ps
module tb_ext_controls_mailbox;
 reg clk=0,dc=0,rst=0;always #5 clk=~clk;always #8.5 dc=~dc;
 reg[3:0] keys=0;wire ae;wire[1:0] hud;
 xt_ext_controls controls(clk,rst,keys,ae,hud);
 reg pub=0;reg[31:0] payload=0;wire busy,overrun,pulse;wire[31:0] out;
 xt_ext_mailbox #(.WIDTH(32)) box(clk,rst,pub,payload,busy,overrun,dc,rst,pulse,out);
 integer received=0,overruns=0;
 always @(posedge dc)if(pulse)begin if(out!==32'h12345678)$fatal(1,"torn mailbox %h",out);received=received+1;end
 always @(posedge clk)if(overrun)overruns=overruns+1;
 task key;input[3:0] k;begin @(negedge clk);keys=k;@(negedge clk);keys=0;end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;repeat(3)@(negedge clk);
  if(!ae||hud!=0)$fatal(1,"defaults");
  key(4'b0101);if(!ae)$fatal(1,"K1 priority");key(4'b0110);if(!ae)$fatal(1,"K2 priority");
  key(4'b1100);if(ae||hud!=0)$fatal(1,"K3 priority");
  key(8);if(hud!=1)$fatal(1,"detail");key(8);if(hud!=2)$fatal(1,"hidden");key(8);if(hud!=0)$fatal(1,"compact");
  key(4);if(!ae)$fatal(1,"toggle AE");
  @(negedge clk);payload=32'h12345678;pub=1;
  @(negedge clk);pub=0;payload=32'hdeadbeef;
  @(negedge clk);pub=1;@(negedge clk);pub=0;
  repeat(30)@(negedge clk);
  if(received!=1||overruns!=1||busy)$fatal(1,"mailbox accounting %0d %0d",received,overruns);
  $display("tb_ext_controls_mailbox PASS");$finish;
 end
 initial begin #100000;$fatal(1,"timeout");end
endmodule
