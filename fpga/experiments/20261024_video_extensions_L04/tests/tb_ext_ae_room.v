`timescale 1ns/1ps
module tb_ext_ae_room;
 reg clk=0,rst=0,en=1,done=1,sp=0;reg[7:0] mean=54;
 always #5 clk=~clk;
 wire req,old_req;wire[15:0] exp,gain,old_exp,old_gain;
 wire[2:0] status,old_status;wire[7:0] last_mean,old_mean;
 // Leave TARGET/DEADBAND at production defaults, not test overrides.
 xt_auto_exposure #(.UPDATE_FRAMES(1),.SETTLE_FRAMES(0),.TIMEOUT_CYCLES(80),.STATS_TIMEOUT_CYCLES(10000))
 dut(clk,rst,en,1'b1,done,sp,1'b1,mean,req,exp,gain,status,last_mean,1'b0);
 xt_auto_exposure #(.TARGET(96),.DEADBAND(8),.UPDATE_FRAMES(1),.SETTLE_FRAMES(0),.TIMEOUT_CYCLES(80),.STATS_TIMEOUT_CYCLES(10000))
 old_target(clk,rst,1'b1,1'b1,1'b1,sp,1'b1,mean,old_req,old_exp,old_gain,old_status,old_mean,1'b0);
 integer delay=0,writes=0,before_w,n;
 always @(posedge clk)begin
  if(!rst)begin done<=1;delay<=0;writes<=0;end
  else if(req)begin
   if(!done)$fatal(1,"overlapping config");
   done<=0;delay<=3;writes<=writes+1;
  end else if(!done)begin
   if(delay==0)done<=1;else delay<=delay-1;
  end
 end
 task stat;input integer y;begin
  @(negedge clk);mean=y;sp=1;@(negedge clk);sp=0;repeat(14)@(negedge clk);
 end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;repeat(6)@(negedge clk);
  for(n=0;n<6;n=n+1)stat(54);
  if(status!=2||writes!=0||exp!=1990||gain!=80||last_mean!=54)
   $fatal(1,"room mean 54 should HOLD, not request more exposure");
  if(old_status!=3||old_exp!=1990||old_gain!=80||old_req)
   $fatal(1,"old target should hit dark LIMIT at the same mean");
  stat(50);stat(62);
  if(writes!=0||status!=2)$fatal(1,"50..62 endpoints must hold");
  stat(63);
  if(writes!=1||gain!=76||exp!=1990)$fatal(1,"63 should reduce gain without strong light");
  before_w=writes;stat(62);
  if(writes!=before_w||status!=2||gain!=76)$fatal(1,"return to band must stop writes");
  stat(49);
  if(gain!=80||exp!=1990||writes!=before_w+1)$fatal(1,"49 should increase gain within original bounds");
  stat(54);stat(63);
  if(gain!=76)$fatal(1,"prepare fixed-restore comparison");
  @(negedge clk);en=0;repeat(30)@(negedge clk);
  if(status!=0||exp!=1990||gain!=80)$fatal(1,"K3 off must restore fixed baseline");
  before_w=writes;repeat(3)stat(70);
  if(writes!=before_w||status!=0)$fatal(1,"fixed mode must ignore bright statistics");
  en=1;repeat(6)@(negedge clk);stat(70);
  if(gain!=76||writes!=before_w+1)$fatal(1,"K3 on must resume room-light response");
  $display("ROOM_AE_DEFAULT target=56 band=50..62: Y54 HOLD; Y63 gain 80->76; fixed restore PASS");
  $display("tb_ext_ae_room PASS");$finish;
 end
 initial begin #100000;$fatal(1,"timeout");end
endmodule
