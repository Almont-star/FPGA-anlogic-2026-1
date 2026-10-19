`timescale 1ns/1ps
module tb_brightness_compare;
 reg clk=0,rst_n=0,vs=0,hs=0,de=0;
 reg[23:0]data=0;
 wire ovs,ohs,ode,bvs,bhs,bde,mvs,mhs,mde;
 wire[23:0]out,bypass,mild_out;
 wire dvs,dhs,dde;wire[23:0]diagnostic_out;
 integer x,row,n,previous,value,reference_value,mild_previous,mild_value;
 reg[23:0]expected,mild_expected;
 real linear,encoded;
 always #5 clk=~clk;

 xt_osd_overlay #(.BRIGHTNESS_COMPARE(1'b1),.ROI_Y0(12'd100),.ROI_Y1(12'd200)) dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.I_mode(2'd0),.I_preset(2'd1),
  .I_style(3'd0),.I_enhance(1'b0),.I_key_bank(1'b1),
  .I_armed(1'b0),.I_detected(1'b0),.I_motion(1'b0),.I_alarm(1'b0),
  .I_alarm_count(16'd0),.I_min_x(12'd0),.I_max_x(12'd0),
  .I_min_y(12'd0),.I_max_y(12'd0),
  .O_video_vsync(ovs),.O_video_hsync(ohs),.O_video_de(ode),.O_video_data(out));
 xt_osd_overlay #(.ROI_Y0(12'd100),.ROI_Y1(12'd200)) plain(
  .I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.I_mode(2'd0),.I_preset(2'd1),
  .I_style(3'd0),.I_enhance(1'b0),.I_key_bank(1'b1),
  .I_armed(1'b0),.I_detected(1'b0),.I_motion(1'b0),.I_alarm(1'b0),
  .I_alarm_count(16'd0),.I_min_x(12'd0),.I_max_x(12'd0),
  .I_min_y(12'd0),.I_max_y(12'd0),
  .O_video_vsync(bvs),.O_video_hsync(bhs),.O_video_de(bde),.O_video_data(bypass));
 xt_osd_overlay #(.BRIGHTNESS_FULL(1'b1),.ROI_Y0(12'd100),.ROI_Y1(12'd200)) mild(
  .I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.I_mode(2'd0),.I_preset(2'd1),
  .I_style(3'd0),.I_enhance(1'b0),.I_key_bank(1'b1),
  .I_armed(1'b0),.I_detected(1'b0),.I_motion(1'b0),.I_alarm(1'b0),
  .I_alarm_count(16'd0),.I_min_x(12'd0),.I_max_x(12'd0),
  .I_min_y(12'd0),.I_max_y(12'd0),
  .O_video_vsync(mvs),.O_video_hsync(mhs),.O_video_de(mde),.O_video_data(mild_out));
 xt_osd_overlay #(.BRIGHTNESS_MILD_COMPARE(1'b1),.ROI_Y0(12'd100),.ROI_Y1(12'd200)) diagnostic(
  .I_clk(clk),.I_rst_n(rst_n),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.I_mode(2'd0),.I_preset(2'd1),
  .I_style(3'd0),.I_enhance(1'b0),.I_key_bank(1'b1),
  .I_armed(1'b0),.I_detected(1'b0),.I_motion(1'b0),.I_alarm(1'b0),
  .I_alarm_count(16'd0),.I_min_x(12'd0),.I_max_x(12'd0),
  .I_min_y(12'd0),.I_max_y(12'd0),
  .O_video_vsync(dvs),.O_video_hsync(dhs),.O_video_de(dde),.O_video_data(diagnostic_out));
 initial begin
  previous=0;mild_previous=0;
  for(n=0;n<256;n=n+1)begin
   value=dut.F_srgb8(n);
   linear=n/255.0;
   encoded=(linear<=0.0031308)?12.92*linear:1.055*(linear**(1.0/2.4))-0.055;
   reference_value=$rtoi(encoded*255.0+0.5);
   if(value<previous||value<0||value>255||value-reference_value>16||reference_value-value>16)
    $fatal(1,"curve monotonic/range/approximation failed x=%0d got=%0d ref=%0d",n,value,reference_value);
   previous=value;
   mild_value=mild.F_mild8(n);
   if(mild_value!==((n+value+1)/2)||mild_value<mild_previous||mild_value<n||mild_value>value)
    $fatal(1,"mild curve overflow/monotonic/blend failed x=%0d got=%0d",n,mild_value);
   mild_previous=mild_value;
  end
  if(dut.F_srgb8(0)!==8'd0||dut.F_srgb8(255)!==8'd255||dut.F_srgb8(46)!==8'd117)
   $fatal(1,"curve endpoints or established board sample changed");
  if(mild.F_mild8(0)!==8'd0||mild.F_mild8(255)!==8'd255||mild.F_mild8(46)!==8'd82||
     mild.F_mild8(128)!==8'd158||mild.F_mild8(208)-mild.F_mild8(192)<=dut.F_srgb8(208)-dut.F_srgb8(192))
   $fatal(1,"mild endpoints/samples/highlight contrast failed");
  repeat(2)@(negedge clk);rst_n=1;
  @(negedge clk);vs=1;
  repeat(3)@(negedge clk);vs=0;
  repeat(3)@(negedge clk);
  // Two full scanlines: exercise natural DE coordinates, per-channel data,
  // the split boundary and unchanged one-cycle sync without forcing registers.
  for(row=0;row<2;row=row+1)begin
   for(x=0;x<1280;x=x+1)begin
    @(negedge clk);de=1;hs=row[0];
    case(x%4)
     0:data=24'h2e2e2e;1:data=24'h002eff;
     2:data=24'h808080;default:data=24'hffffff;
    endcase
    expected=(x<640)?data:(x==640)?24'hffffff:
     (x%4==0)?24'h757575:(x%4==1)?24'h0075ff:(x%4==2)?24'hbcbcbc:24'hffffff;
    mild_expected=(x%4==0)?24'h525252:(x%4==1)?24'h0052ff:(x%4==2)?24'h9e9e9e:24'hffffff;
    @(posedge clk);#1;
    if(out!==expected||bypass!==data||{ovs,ohs,ode}!=={vs,hs,de}||{bvs,bhs,bde}!=={vs,hs,de})
     $fatal(1,"scanline mismatch row=%0d x=%0d got=%h expect=%h bypass=%h",row,x,out,expected,bypass);
    if(mild_out!==mild_expected||{mvs,mhs,mde}!=={vs,hs,de})
     $fatal(1,"mild full-frame mismatch row=%0d x=%0d got=%h expect=%h",row,x,mild_out,mild_expected);
    if(diagnostic_out!==((x<640)?data:(x==640)?24'hffffff:mild_expected)||{dvs,dhs,dde}!=={vs,hs,de})
     $fatal(1,"diagnostic mild split mismatch row%0d x%0d got%h",row,x,diagnostic_out);
   end
   @(negedge clk);de=0;
   @(posedge clk);#1;if(ode||out!==0||bde||bypass!==0||mde||mild_out!==0||dde||diagnostic_out!==0)$fatal(1,"blanking mismatch");
   repeat(3)@(negedge clk);
  end
  // Exercise every input value through the actual registered mild video path.
  for(n=0;n<256;n=n+1)begin
   @(negedge clk);de=1;data={n[7:0],n[7:0],n[7:0]};
   mild_value=(n+dut.F_srgb8(n)+1)/2;
   @(posedge clk);#1;
   if(mild_out!=={mild_value[7:0],mild_value[7:0],mild_value[7:0]})
    $fatal(1,"mild registered ramp mismatch input=%0d got=%h",n,mild_out);
  end
  $display("tb_brightness_compare PASS strong/mild curve256 pixels2560 full-frame/split/sync/bypass/channels ramp256");$finish;
 end
 initial begin #100000;$fatal(1,"brightness test timeout");end
endmodule
