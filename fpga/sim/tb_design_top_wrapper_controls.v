`timescale 1ns/1ps
// Real formal wrapper + real isp_top + app RTL. Only vendor PHY/DDR/ISP input
// generators are black boxes; inject an ideal AWB stream and ideal clocks.
// This validates actual wiring, NOT MIPI/DDR/HDMI electrical functionality.
module tb_design_top_wrapper_controls;
 reg clk=0,hclk=0,rst=0,sw1=1,sw4=1;
 reg[3:0]keys=15;reg raw_user=0,raw_valid=0,user=0,valid=0,last=0;
 reg[95:0]rgb=0;wire[3:0]led;wire buzz;
 integer r,c,alt_events=0;
 always#5 clk=~clk;always#7 hclk=~hclk;
 design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(keys),.I_sw1(sw1),.I_sw4(sw4),.O_led(led),.O_buzzer_n(buzz));
 defparam dut.u_key_control.DEBOUNCE_CYCLES=2;
 defparam dut.u_key_control.COUNT_WIDTH=2;
 defparam dut.u_switch_control.DEBOUNCE_CYCLES=2;
 defparam dut.u_switch_control.COUNT_WIDTH=2;
 always@(posedge clk)if(dut.S_alternate_key_press)alt_events=alt_events+1;
 task press;input integer key;begin
  @(negedge clk);keys[key]=0;repeat(8)@(negedge clk);keys[key]=1;repeat(8)@(negedge clk);
 end endtask
 task start_frame;begin
  @(negedge clk);raw_user=1;raw_valid=0;
  @(negedge clk);raw_user=0;
  repeat(2)@(negedge clk);
  user=1;valid=1;last=0;
 end endtask
 task sample_frame;input[23:0]pixel,expected;begin
  rgb={4{pixel}};start_frame();
  @(negedge clk);user=0;
  repeat(4)@(negedge clk);
  if(!dut.u_isp_top.xt_O_tvalid||dut.u_isp_top.xt_O_tdata!=={4{expected}})
   $fatal(1,"formal ISP chain mismatch got=%h expect=%h",dut.u_isp_top.xt_O_tdata,expected);
  valid=0;repeat(4)@(negedge clk);
 end endtask
 initial begin
  force dut.S_csi_rx_clk=clk;force dut.S_hdmi_pixel_clk=hclk;force dut.S_pll_lock=rst;
  force dut.S_axis_tuser=raw_user;force dut.S_axis_tvalid=raw_valid;
  force dut.u_isp_top.awb_O_tdata=rgb;force dut.u_isp_top.awb_O_tuser=user;
  force dut.u_isp_top.awb_O_tlast=last;force dut.u_isp_top.awb_O_tvalid=valid;
  repeat(3)@(negedge clk);rst=1;
  sample_frame(24'hff0000,24'hff0000);
  press(0);sample_frame(24'hff0000,24'h3f3f3f);
  press(0);sample_frame(24'hff0000,24'h000000);
  press(0);sample_frame(24'hff0000,24'h20ff20);
  press(1);sample_frame(24'hff0000,24'h3f3f3f);
  press(1);sample_frame(24'hff0000,24'h000000);
  press(1);sample_frame(24'hff0000,24'hff0000);
  press(1);sample_frame(24'hff0000,24'h0000ff);
  press(1);sample_frame(24'hff0000,24'h192040);
  press(1);sample_frame(24'h404040,24'h404040);
  sw1=0;repeat(8)@(negedge clk);
  for(c=0;c<4;c=c+1)press(c);
  if(alt_events!=4||dut.S_mode_requested!=0||dut.S_style_requested!=0)$fatal(1,"SW1 alternate functions leaked into display");
  @(negedge clk);keys[1]=0;repeat(8)@(negedge clk);
  sw1=1;repeat(8)@(negedge clk);
  if(dut.S_style_requested!=0)$fatal(1,"bank flip retriggered held key");
  keys[1]=1;repeat(8)@(negedge clk);
  sw4=0;repeat(8)@(negedge clk);
  sample_frame(24'h404040,24'h303030);
  if(!dut.S_enhance_active)$fatal(1,"formal SW4 enable missing");
  // One complete native-size frame verifies original stats, applied display
  // metadata, ISP-width conversion and mailbox publication in the real chain.
  rgb={4{24'h404040}};start_frame();
  for(r=0;r<720;r=r+1)for(c=0;c<320;c=c+1)begin
   user=(r==0&&c==0);last=(c==319);
   @(negedge clk);
  end
  user=0;last=0;valid=0;repeat(24)@(negedge clk);
  if(dut.S_meta_hdmi[76:74]!=0||!dut.S_meta_hdmi[73]||!dut.S_meta_hdmi[72]||dut.S_meta_hdmi[67:66]!=0)
   $fatal(1,"formal CDC display metadata incorrect");
  if(dut.S_armed||dut.S_alarm_active||dut.S_alarm_count||led[0]||led[3]||buzz!==1)
   $fatal(1,"alarm was re-enabled");
  $display("tb_design_top_wrapper_controls PASS");$finish;
 end
 initial begin #10000000;$fatal(1,"formal wrapper test timeout");end
endmodule
