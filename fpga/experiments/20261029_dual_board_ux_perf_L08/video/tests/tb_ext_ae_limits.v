`timescale 1ns/1ps
module tb_ext_ae_limits;
 reg clk=0,rst=0,en=1,cam=1,done=1,sp=0;reg[7:0] mean=96;
 always #5 clk=~clk;wire req;wire[15:0] exp,gain;wire[2:0] status;wire[7:0] last_mean;
 xt_auto_exposure #(.TARGET(96),.DEADBAND(8),.EXP_MIN(2),.EXP_MAX(30),.BASE_EXP(30),.GAIN_MIN(16),.GAIN_MAX(24),.BASE_GAIN(24),.UPDATE_FRAMES(1),.SETTLE_FRAMES(0),.TIMEOUT_CYCLES(20),.STATS_TIMEOUT_CYCLES(10000))
 dut(clk,rst,en,cam,done,sp,1'b1,mean,req,exp,gain,status,last_mean,1'b0);
 integer delay=0,writes=0;
 always @(posedge clk)begin
  if(!rst)begin done<=1;delay<=0;writes<=0;end
  else if(req)begin if(!done)$fatal(1,"overlap");done<=0;delay<=2;writes<=writes+1;end
  else if(!done)begin if(delay==0)done<=1;else delay<=delay-1;end
  if(rst&&(exp<2||exp>30||gain<16||gain>24))$fatal(1,"out of bounds");
 end
 task stat;input integer y;begin @(negedge clk);mean=y;sp=1;@(negedge clk);sp=0;repeat(10)@(negedge clk);end endtask
 integer n,before_w;
 initial begin
  repeat(4)@(negedge clk);rst=1;
  stat(255);if(exp!=30||gain!=20)$fatal(1,"gain step first");
  stat(255);if(gain!=16||exp!=30)$fatal(1,"gain floor first");
  stat(255);if(exp!=27||gain!=16)$fatal(1,"exposure 1/8 step");
  repeat(30)stat(255);if(exp!=2||gain!=16||status!=3)$fatal(1,"bright limit");
  before_w=writes;stat(255);if(writes!=before_w)$fatal(1,"limited write spam");
  stat(0);if(exp!=4||gain!=16)$fatal(1,"minimum exposure step");
  repeat(30)stat(0);if(exp!=30||gain!=24||status!=3)$fatal(1,"dark limit");
  before_w=writes;stat(96);if(writes!=before_w||status!=2)$fatal(1,"stable write spam");
  stat(88);stat(104);if(writes!=before_w)$fatal(1,"deadband endpoints");
  force done=0;repeat(25)@(negedge clk);if(status!=5)$fatal(1,"unexpected configuration busy timeout");
  $display("tb_ext_ae_limits PASS");$finish;
 end
 initial begin #200000;$fatal(1,"timeout");end
endmodule
