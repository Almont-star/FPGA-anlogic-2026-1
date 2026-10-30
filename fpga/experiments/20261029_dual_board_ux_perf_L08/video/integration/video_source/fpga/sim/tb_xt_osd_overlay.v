`timescale 1ns/1ps
module tb_xt_osd_overlay;
 reg clk=0,rst_n=0,vs=0,hs=0,de=0,armed=0,det=0,motion=0,alarm=0;reg[23:0]data=0;reg[1:0]mode=0,preset=0;reg[2:0]style=5;reg enhance=1,bank=0;reg[15:0]count=16'hbeef;reg[11:0]x0=0,x1=3,y0=0,y1=1;wire ovs,ohs,ode;wire[23:0]od;always#5 clk=~clk;
 xt_osd_overlay #(.ROI_X0(0),.ROI_X1(3),.ROI_Y0(0),.ROI_Y1(1))dut(.I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),.I_video_de(de),.I_video_data(data),.I_style(style),.I_enhance(enhance),.I_key_bank(bank),.I_mode(mode),.I_preset(preset),.I_armed(armed),.I_detected(det),.I_motion(motion),.I_alarm(alarm),.I_alarm_count(count),.I_min_x(x0),.I_max_x(x1),.I_min_y(y0),.I_max_y(y1),.O_video_vsync(ovs),.O_video_hsync(ohs),.O_video_de(ode),.O_video_data(od));
 initial begin
  repeat(2)@(posedge clk);@(negedge clk);rst_n=1;
  @(negedge clk);vs=1;@(negedge clk);vs=0;de=1;data=24'h123456;
  repeat(3)@(posedge clk);#1;
  if(dut.S_count!==16'hbeef)$fatal(1,"status snapshot missed count");
  if(dut.S_style!==5||dut.S_enhance!==1||dut.S_key_bank!==0)$fatal(1,"style/enhance/bank snapshot missed");
  @(negedge clk);dut.S_x=12'd16;dut.S_y=12'd16;dut.S_de=1;dut.S_data=24'h123456;
  #1;if(od!==24'h123456)$fatal(1,"status obscures logo region");
  dut.S_x=12'd801;#1;if(od!==24'hfff200)$fatal(1,"M label absent");
  dut.S_x=12'd953;#1;if(od!==24'hfff200)$fatal(1,"high count nibble absent");
  dut.S_x=12'd961;#1;if(od!==24'hfff200)$fatal(1,"second count nibble absent");
  dut.S_x=12'd977;#1;if(od!==24'hfff200)$fatal(1,"low count nibble absent");
  dut.S_x=12'd994;#1;if(od!==24'hfff200)$fatal(1,"S label absent");
  dut.S_x=12'd1017;#1;if(od!==24'hfff200)$fatal(1,"E label absent");
  dut.S_x=12'd1041;#1;if(od!==24'hfff200)$fatal(1,"B label absent");
  $display("tb_xt_osd_overlay PASS");$finish;
 end
endmodule
