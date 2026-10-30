`timescale 1ns/1ps
// Real formal wrapper + real isp_top + app RTL. Only vendor PHY/DDR/ISP input
// generators are black boxes; inject an ideal AWB stream and ideal clocks.
// This validates actual wiring, NOT MIPI/DDR/HDMI electrical functionality.
module tb_design_top_wrapper_controls;
 localparam HDMI_EDGE_DELAY=1660;
 reg clk=0,hclk=0,ai_clk=0,rst=0,sw1=1,sw4=1;
 always #5.003 ai_clk=~ai_clk;
 wire [7:0] link_data;wire link_req,link_ack;wire legacy_return;reg link_return=1;
 wire [3:0] ai_led;
 reg[3:0]keys=15;reg raw_user=0,raw_valid=0,user=0,valid=0,last=0;
 reg[95:0]rgb=0;wire[3:0]led;wire buzz;
 integer r,c,alt_events=0;
 reg hdmi_vs=0,hdmi_de=0;reg[23:0]hdmi_data=24'h2e2e2e;
 reg [76:0] test_meta=0;
 integer m,s,px,channel_expected,drain_wait;
 always#5 clk=~clk;always#7 hclk=~hclk;
 design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(keys),.I_sw1(sw1),.I_sw4(sw4),.O_led(led),.O_buzzer_n(buzz),
 .O_link_data(link_data),.O_link_req(link_req),.I_link_ack(link_ack),.I_link_return(link_return));
 link_image_ai ai(.I_sys_clk(ai_clk),.I_rst_n(rst),.I_link_data(link_data),
 .I_link_req(link_req),.O_link_ack(link_ack),.O_link_return(legacy_return),.O_led(ai_led));

 // Preservation harness: translate the legacy peer's real scan/CNN completion
 // into v4 transport. New firmware/CNN joint validation is a separate test.
 reg[7:0]return_packet[0:55];reg[15:0]return_crc;
 integer ri,rj;reg[31:0]return_id,return_pixel_crc;
 function[15:0]return_crc16;input[15:0]v0;input[7:0]b;reg[15:0]v;integer k;
 begin v=v0^{b,8'b0};for(k=0;k<8;k=k+1)v=v[15]?(v<<1)^16'h1021:v<<1;return_crc16=v;end endfunction
 task return_byte;input[7:0]b;begin
  @(negedge ai_clk);link_return=0;repeat(434)@(negedge ai_clk);
  for(rj=0;rj<8;rj=rj+1)begin link_return=b[rj];repeat(434)@(negedge ai_clk);end
  link_return=1;repeat(434)@(negedge ai_clk);
 end endtask
 initial forever begin
  @(posedge ai.u_image.report_valid);
  return_id=ai.u_image.report_id;return_pixel_crc=ai.u_image.pixel_crc;
  for(ri=0;ri<56;ri=ri+1)return_packet[ri]=0;
  return_packet[0]=8'hd3;return_packet[1]=8'h91;return_packet[2]=2;return_packet[3]=7;
  for(ri=0;ri<4;ri=ri+1)return_packet[4+ri]=return_id>>(ri*8);
  return_packet[8]=43200%256;return_packet[9]=43200/256;return_packet[10]=1;
  return_crc=16'hffff;for(ri=2;ri<14;ri=ri+1)return_crc=return_crc16(return_crc,return_packet[ri]);
  return_packet[14]=return_crc>>8;return_packet[15]=return_crc;
  return_packet[16]=8'hd3;return_packet[17]=8'ha4;return_packet[18]=4;return_packet[19]=40;
  return_packet[20]=ai.u_image.cnn_label==1||ai.u_image.cnn_label==2?1:2;
  return_packet[21]=return_packet[20]==1?ai.u_image.cnn_label:0;
  return_packet[22]=return_packet[21]!=1;return_packet[23]=1;
  for(ri=0;ri<4;ri=ri+1)begin return_packet[24+ri]=return_id>>(ri*8);return_packet[48+ri]=return_pixel_crc>>(ri*8);end
  return_packet[28]=128;return_packet[29]=1;return_packet[30]=104;
  return_packet[32]=0;return_packet[33]=2;return_packet[34]=0;return_packet[35]=2;
  return_packet[40]=ai.u_image.cnn_margin;return_packet[52]=1;
  return_crc=16'hffff;for(ri=18;ri<54;ri=ri+1)return_crc=return_crc16(return_crc,return_packet[ri]);
  return_packet[54]=return_crc>>8;return_packet[55]=return_crc;
  for(ri=0;ri<56;ri=ri+1)return_byte(return_packet[ri]);
 end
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
 task detail_line;input integer mode,style;begin
  test_meta=0;test_meta[67:66]=mode;test_meta[76:74]=style;test_meta[72]=1;
  @(negedge hclk);hdmi_vs=1;hdmi_de=0;
  repeat(6)@(negedge hclk);hdmi_vs=0;
  repeat(6)@(negedge hclk);
  for(c=0;c<1280+HDMI_EDGE_DELAY;c=c+1)begin
   if(c==500)begin test_meta[67:66]=2;test_meta[76:74]=4;end
   hdmi_de=(c<1280);hdmi_data=(c%5==2)?24'h686868:24'h646464;
   @(posedge hclk);#1;
   if(c>=HDMI_EDGE_DELAY)begin
    if(dut.u_xt_osd_overlay.S_mode!==mode[1:0] || dut.u_xt_osd_overlay.S_style!==style[2:0])
     $fatal(1,"formal HDMI metadata changed inside a frame");
    px=c-HDMI_EDGE_DELAY;channel_expected=(px%5==2)?104:100;
    if(!dut.S_xt_hdmi_de || dut.S_xt_hdmi_data!=={3{channel_expected[7:0]}})
     $fatal(1,"formal detail route M%0d S%0d x%0d got=%h expect=%0d",mode,style,px,dut.S_xt_hdmi_data,channel_expected);
   end
   @(negedge hclk);
  end
  hdmi_de=0;repeat(8)@(negedge hclk);
 end endtask
 initial begin
  force dut.S_hdmi_out_vsync=hdmi_vs;force dut.S_hdmi_out_hsync=1'b0;
  force dut.S_hdmi_out_de=hdmi_de;force dut.S_hdmi_out_data=hdmi_data;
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
  press(1);sample_frame(24'hff0000,24'h00ff00);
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
  if(dut.S_armed||dut.S_alarm_active||dut.S_alarm_count||dut.S_original_alert_led[0]||dut.S_original_alert_led[3]||buzz!==1)
   $fatal(1,"alarm was re-enabled");
  // Constant/neutral route through the new fixed-delay pipeline.
  force dut.S_hdmi_rst_n=1'b1;
  @(negedge hclk);hdmi_vs=1;
  repeat(3)@(negedge hclk);hdmi_vs=0;
  repeat(3)@(negedge hclk);
  for(c=0;c<1280+HDMI_EDGE_DELAY;c=c+1)begin
   @(negedge hclk);hdmi_de=(c<1280);
   @(posedge hclk);#1;
   if(c>=HDMI_EDGE_DELAY)begin
    px=c-HDMI_EDGE_DELAY;channel_expected=46;
    if(!dut.S_xt_hdmi_de || dut.S_xt_hdmi_data!=={3{channel_expected[7:0]}})
     $fatal(1,"formal HDMI diagnostic split mismatch x=%0d got=%h",px,dut.S_xt_hdmi_data);
   end
  end
  @(negedge hclk);hdmi_de=0;
  @(posedge hclk);#1;
  if(dut.S_xt_hdmi_de)$fatal(1,"formal DE tail too long");
  if(dut.u_xt_rgb_diagnostic.O_valid!==0 || dut.u_xt_rgb_diagnostic.O_count!==0)
   $fatal(1,"one-row diagnostic input incorrectly marked complete");
  force dut.S_meta_hdmi=test_meta;
  for(m=0;m<4;m=m+1)detail_line(m,0);
  for(s=1;s<6;s=s+1)detail_line(0,s);
  // A full HDMI frame through the formal wiring measures the unmodified
  // 0x2e input. No left/right tone split is enabled in this integration.
  test_meta=0;test_meta[72]=1;hdmi_data=24'h2e2e2e;
  @(negedge hclk);hdmi_vs=1;hdmi_de=0;
  repeat(8)@(negedge hclk);hdmi_vs=0;
  repeat(8)@(negedge hclk);
  for(r=0;r<720;r=r+1)begin
   hdmi_de=1;repeat(1280)@(negedge hclk);
   hdmi_de=0;repeat(8)@(negedge hclk);
  end
  hdmi_vs=1;repeat(8)@(negedge hclk);hdmi_vs=0;
  repeat(HDMI_EDGE_DELAY+16)@(negedge hclk);
  if(dut.u_xt_rgb_diagnostic.O_valid!==1 || dut.u_xt_rgb_diagnostic.O_count!==1024 ||
     dut.u_xt_rgb_diagnostic.O_mean!==24'h2e2e2e || dut.u_xt_rgb_diagnostic.O_min!==24'h2e2e2e ||
     dut.u_xt_rgb_diagnostic.O_max!==24'h2e2e2e || dut.u_xt_rgb_diagnostic.O_dark!==0 || dut.u_xt_rgb_diagnostic.O_high!==0)
   $fatal(1,"formal diagnostic tap measures wrong stage or wrong sample count");
  release dut.S_meta_hdmi;
  // SW1 high must leave the preceding complete frame unsubmitted.
  if(dut.S_ai_mode_enabled || dut.S_image_busy || dut.S_ai_show || dut.S_ai_alarm_active || buzz!==1)
   $fatal(1,"L10 AI-off mode leaked submission/display/alarm");
  // Exercise the real key router and next full RGB frame, without bypassing
  // snapshot, session or TX authorization. Existing ISP injection stays above.
  sw1=0;repeat(40)@(negedge clk);
  if(!dut.S_ai_mode_enabled)$fatal(1,"SW1 low failed to enable automatic AI");
  press(0);repeat(40)@(negedge clk);
  if(dut.S_mode_requested!=0 || dut.S_style_requested!=0)
   $fatal(1,"manual K1 leaked into video controls");
  rgb={4{24'h404040}};start_frame();
  for(r=0;r<720;r=r+1)for(c=0;c<320;c=c+1)begin
   user=(r==0&&c==0);last=(c==319);@(negedge clk);
  end
  user=0;last=0;valid=0;repeat(80)@(negedge clk);
  if(!dut.S_image_busy || !dut.S_image_manual)
   $fatal(1,"real L10 manual frame was not claimed by TX");
  // Disable while active: the old transaction must drain normally, but its
  // result must never become visible or start the new AI buzzer.
  sw1=1;repeat(80)@(negedge clk);
  if(dut.S_ai_mode_enabled || dut.S_ai_show || dut.S_ai_alarm_active || buzz!==1)
   $fatal(1,"SW1 high did not suppress AI immediately after mode synchronization");
  // Complete actual AWB -> dual-bank snapshot -> wire -> AI RAM verification.
  drain_wait=0;
  while(dut.u_image_tx.O_good_count<1 && drain_wait<2000000)begin
   @(negedge clk);drain_wait=drain_wait+1;
  end
  if(ai.u_image.O_verified_count<1 || dut.u_image_tx.O_good_count<1)
   $fatal(1,"real wrapper image branch failed to confirm a full image");
  for(c=0;c<43200;c=c+1)begin
   if(ai.u_image.u_frame_rx.published_bank)begin
    if(ai.u_image.u_frame_rx.memory1[c]!==8'h40)$fatal(1,"AI image byte mismatch at %0d",c);
   end else if(ai.u_image.u_frame_rx.memory0[c]!==8'h40)$fatal(1,"AI image byte mismatch at %0d",c);
  end
  if(dut.u_image_tx.O_retry_count!==0 || ai.u_image.u_frame_rx.O_bad_count!==0)
   $fatal(1,"unexpected image retries/errors in clean wrapper run");
  if(dut.S_ai_show || dut.S_ai_alarm_active || buzz!==1)
   $fatal(1,"old epoch result escaped disabled session");
  $display("WRAPPER_L10_IMAGE_PASS bytes=43200 manual=1 disabled_drain=1");
  $display("tb_design_top_wrapper_controls PASS");$finish;
 end
 initial begin #80000000;$fatal(1,"formal wrapper test timeout");end
endmodule
