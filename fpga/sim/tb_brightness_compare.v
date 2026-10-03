`timescale 1ns/1ps
module tb_brightness_compare;
 reg clk=0,rst_n=0,vs=0,hs=0,de=0;
 reg[23:0]data=0;
 wire ovs,ohs,ode;
 wire[23:0]out;
 always #5 clk=~clk;

 xt_osd_overlay #(.BRIGHTNESS_COMPARE(1'b1)) dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.I_mode(2'd0),.I_preset(2'd1),
  .I_armed(1'b0),.I_detected(1'b0),.I_motion(1'b0),.I_alarm(1'b0),
  .I_alarm_count(16'd0),.I_min_x(12'd0),.I_max_x(12'd0),
  .I_min_y(12'd0),.I_max_y(12'd0),
  .O_video_vsync(ovs),.O_video_hsync(ohs),.O_video_de(ode),.O_video_data(out));

 initial begin
  repeat(2)@(negedge clk);rst_n=1;de=1;data=24'h2e2e2e;
  @(posedge clk);#1;
  dut.S_y=12'd100;dut.S_x=12'd100;#1;
  if(out!==24'h2e2e2e)$fatal(1,"left half changed");
  dut.S_x=12'd640;#1;
  if(out!==24'hffffff)$fatal(1,"split marker absent");
  dut.S_x=12'd900;#1;
  if(out!==24'h757575)$fatal(1,"right half curve mismatch: %h",out);
  @(negedge clk);data=24'h000000;
  @(posedge clk);#1;dut.S_y=12'd100;dut.S_x=12'd900;#1;
  if(out!==24'h000000)$fatal(1,"black level changed");
  @(negedge clk);data=24'hffffff;
  @(posedge clk);#1;dut.S_y=12'd100;dut.S_x=12'd900;#1;
  if(out!==24'hffffff)$fatal(1,"white level changed");
  $display("tb_brightness_compare PASS");$finish;
 end
endmodule
