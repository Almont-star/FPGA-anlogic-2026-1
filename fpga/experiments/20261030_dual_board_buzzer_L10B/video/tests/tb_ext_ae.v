`timescale 1ns/1ps
module tb_ext_ae;
 reg clk=0,rst=0,en=1,cam=0,done=1,sp=0,sv=1;reg[7:0] mean=96;always #5 clk=~clk;
 reg cfg_error=0;wire req;wire[15:0] exp,gain;wire[2:0] status;wire[7:0] measured;
 xt_auto_exposure #(.TARGET(96),.DEADBAND(8),.UPDATE_FRAMES(2),.SETTLE_FRAMES(2),.TIMEOUT_CYCLES(80),.STATS_TIMEOUT_CYCLES(5000))
 dut(clk,rst,en,cam,done,sp,sv,mean,req,exp,gain,status,measured,cfg_error);
 integer writes=0,delay=0;reg hang=0;reg[31:0] held;
 always @(posedge clk)begin
  if(!rst)begin done<=1;delay<=0;writes<=0;held<=0;end
  else if(req)begin
   if(!done)$fatal(1,"overlapping config");
   cfg_error<=0;done<=0;delay<=5;held<={exp,gain};writes<=writes+1;
  end else if(!done)begin
   if({exp,gain}!==held)$fatal(1,"live config bus changed");
   if(!hang)begin if(delay==0)done<=1;else delay<=delay-1;end
  end
 end
 task stat;input integer y;begin
  @(negedge clk);mean=y;sp=1;@(negedge clk);sp=0;repeat(14)@(negedge clk);
 end endtask
 integer n,before_w;
 initial begin
  repeat(4)@(negedge clk);rst=1;repeat(10)@(negedge clk);
  if(writes!=0||exp!=1990||gain!=80)$fatal(1,"baseline/init");cam=1;
  for(n=0;n<4;n=n+1)stat(10);
  if(writes!=0||status!=3)$fatal(1,"dark saturation limit");
  stat(200);if(writes!=0)$fatal(1,"interval early");stat(200);
  if(writes!=1||gain!=76||exp!=1990)$fatal(1,"bright gain first %d %d",writes,gain);
  before_w=writes;stat(200);stat(200);stat(200);if(writes!=before_w)$fatal(1,"settling interval");
  stat(200);if(writes!=before_w+1||gain!=72)$fatal(1,"settling resume");
  // Reach minimum gain, then exposure must decrease without crossing bounds.
  repeat(15)begin repeat(4)stat(220);end
  if(gain!=16||exp>=1990||exp<2)$fatal(1,"exposure stage %d %d",exp,gain);
  before_w=exp;repeat(4)stat(10);if(exp<=before_w||exp>1990)$fatal(1,"dark exposure first");
  @(negedge clk);en=0;repeat(35)@(negedge clk);
  if(exp!=1990||gain!=80||status!=0)$fatal(1,"fixed restore");
  before_w=writes;repeat(5)stat(200);if(writes!=before_w)$fatal(1,"fixed changed");
  en=1;repeat(5)@(negedge clk);repeat(4)stat(96);if(status!=2)$fatal(1,"deadband");
  hang=1;repeat(2)stat(200);repeat(100)@(negedge clk);
  if(status!=5)$fatal(1,"config timeout");before_w=writes;repeat(4)stat(200);
  if(writes!=before_w)$fatal(1,"fault issued new request");
  // Reinitialize to test invalid-frame stop and missing-statistics stop.
  rst=0;repeat(4)@(negedge clk);rst=1;hang=0;sv=0;repeat(4)stat(96);
  repeat(3)@(negedge clk);if(status!=5)$fatal(1,"invalid frames fault");
  rst=0;repeat(4)@(negedge clk);rst=1;sv=1;repeat(5010)@(negedge clk);
  if(status!=5)$fatal(1,"statistics timeout");
  rst=0;repeat(4)@(negedge clk);rst=1;repeat(6)stat(200);
  cfg_error=1;repeat(8)@(negedge clk);if(status!=5)$fatal(1,"sensor NACK fault");
  before_w=writes;repeat(4)stat(200);if(writes!=before_w)$fatal(1,"NACK write spam");
  en=0;repeat(46)@(negedge clk);
  if(status!=0||exp!=1990||gain!=80)$fatal(1,"fault fixed restore");
  $display("tb_ext_ae PASS");$finish;
 end
 initial begin #500000;$fatal(1,"timeout");end
endmodule
