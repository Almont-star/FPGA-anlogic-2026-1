`timescale 1ns/1ps
module tb_ext_latency;
 reg sys=0,cap=0,ddr=0,hdmi=0,rst=0;
 always #10 sys=~sys;always #6.5 cap=~cap;always #4 ddr=~ddr;always #7 hdmi=~hdmi;
 reg rs=0,rv=0,re=0,ps=0,pv=0,we=0,rd=0,vs=0,de=0,display_error=0;reg[24:0] wa=0,ra=0;
 wire update,ok;wire[31:0] age,mn,mx,id;
 xt_video_latency #(.WIDTH(16),.HEIGHT(4),.MAX_AGE_US(1000)) dut(sys,rst,cap,rst,rs,rv,re,ps,pv,ddr,rst,we,rd,wa,ra,hdmi,rst,vs,de,display_error,update,ok,age,mn,mx,id);
 real started;integer first_age;integer i;
 task capture;begin
  @(negedge cap);rs=1;rv=1;started=$realtime;
  @(negedge cap);rs=0;rv=0;
  repeat(30)@(negedge cap);ps=1;pv=1;
  @(negedge cap);ps=0;pv=0;repeat(30)@(negedge cap);
 end endtask
 task write_frame;input[24:0] base;input integer words;input integer corrupt;integer n;begin
  for(n=0;n<words;n=n+1)begin @(negedge ddr);we=1;wa=base+8*n+((corrupt&&n==4)?8:0);end
  @(negedge ddr);we=0;repeat(6)@(negedge ddr);
 end endtask
 task display_frame;input[24:0] base;begin
  @(negedge hdmi);vs=1;de=0;repeat(8)@(negedge hdmi);vs=0;
  repeat(30)@(negedge ddr);rd=1;ra=base;@(negedge ddr);rd=0;
  repeat(30)@(negedge hdmi);de=1;@(negedge hdmi);de=0;
  repeat(5)@(negedge hdmi);
 end endtask
 initial begin
  repeat(10)@(negedge sys);rst=1;#5000;
  display_frame(0);if(ok)$fatal(1,"startup uninitialized slot valid");
  capture();write_frame(0,12,0);#10000;display_frame(0);
  if(!ok||id!=1)$fatal(1,"valid frame association ok%0d id%0d slot%b epoch%0d/%0d",ok,id,dut.slot_valid,dut.display_meta[95:64],dut.hdmi_epoch);
  if(age<9||age>14)$fatal(1,"wrong physical age %d",age);
  first_age=age;if(mn!=age||mx!=age)$fatal(1,"range initialize");
  #5000;display_frame(0);if(!ok||id!=1||age<=first_age||mn!=first_age||mx!=age)$fatal(1,"repeated frame age/range");
  capture();write_frame(7000000,6,0);display_frame(7000000);if(ok)$fatal(1,"incomplete write accepted");
  capture();write_frame(14000000,12,1);display_frame(14000000);if(ok)$fatal(1,"address discontinuity accepted");
  write_frame(21000000,12,0);display_frame(21000000);if(ok)$fatal(1,"reused capture metadata accepted");
  capture();write_frame(21000000,12,0);display_frame(21000000);if(!ok||id!=4)$fatal(1,"valid recovery");
  display_error=1;repeat(2)@(negedge hdmi);display_error=0;
  if(ok)$fatal(1,"display FIFO underflow not invalidated");
  display_frame(21000000);if(!ok)$fatal(1,"underflow did not recover on next display epoch");
  // Writing into the slot currently scanned invalidates the displayed result.
  capture();@(negedge ddr);we=1;wa=21000000;@(negedge ddr);we=0;
  repeat(50)@(negedge hdmi);if(ok)$fatal(1,"read/write collision not invalidated");
  // A frame whose metadata cannot be matched to this display epoch is invalid.
  display_frame(7000000);if(ok)$fatal(1,"bad slot remained valid");
  // Metadata arriving after the first displayed pixel may not retroactively
  // turn that frame into a valid timing sample.
  @(negedge hdmi);vs=1;repeat(8)@(negedge hdmi);vs=0;
  repeat(15)@(negedge hdmi);de=1;@(negedge hdmi);de=0;
  repeat(4)@(negedge hdmi);if(ok)$fatal(1,"missing epoch metadata accepted");
  // Reset trace state and place the 32-bit timebase just before wrap.
  rst=0;repeat(10)@(negedge sys);rst=1;
  force dut.sys_us=32'hfffffffc;force dut.sys_gray=32'h80000002;
  repeat(50)@(negedge sys);capture();write_frame(0,12,0);
  release dut.sys_us;release dut.sys_gray;
  #10000;display_frame(0);
  if(!ok||age>20||id!=1)$fatal(1,"microsecond wrap age %d",age);
  #1000100;display_frame(0);if(ok)$fatal(1,"stale repeated frame accepted");
  rst=0;repeat(10)@(negedge sys);rst=1;#2000;
  capture();write_frame(0,12,0);display_frame(0);if(!ok)$fatal(1,"reset recovery");
  re=1;repeat(3)@(negedge cap);re=0;repeat(20)@(negedge hdmi);
  if(ok)$fatal(1,"capture FIFO fault not propagated");
  $display("tb_ext_latency PASS");$finish;
 end
 initial begin #2000000;$fatal(1,"timeout");end
endmodule
