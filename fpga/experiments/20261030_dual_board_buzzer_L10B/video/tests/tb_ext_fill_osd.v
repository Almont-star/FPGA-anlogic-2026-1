`timescale 1ns/1ps
module tb_ext_fill_osd;
 reg clk=0,rst=0,vs=0,de=0;reg[1:0] mode=0;wire ov,oh,od;wire[23:0] out;
 always #5 clk=~clk;
 xt_osd_overlay #(.EXT_HUD(1),.ROI_X0(0),.ROI_X1(7),.ROI_Y0(0),.ROI_Y1(3)) dut(
 .I_clk(clk),.I_rst_n(rst),.I_video_vsync(vs),.I_video_hsync(1'b0),.I_video_de(de),.I_video_data(24'h123456),
 .I_style(3'd0),.I_enhance(1'b0),.I_key_bank(1'b1),.I_mode(mode),.I_preset(2'd1),
 .I_armed(1'b0),.I_detected(1'b1),.I_motion(1'b0),.I_alarm(1'b0),.I_alarm_count(16'd0),
 .I_min_x(12'd2),.I_max_x(12'd6),.I_min_y(12'd1),.I_max_y(12'd3),.I_chroma_stats(120'd0),
 .O_video_vsync(ov),.O_video_hsync(oh),.O_video_de(od),.O_video_data(out));
 integer m,x,y,filled=0;
 initial begin
  repeat(3)@(negedge clk);rst=1;
  for(m=0;m<4;m=m+1)begin
   @(negedge clk);mode=m;vs=1;de=0;repeat(4)@(negedge clk);vs=0;repeat(4)@(negedge clk);
   for(y=0;y<4;y=y+1)begin
    for(x=0;x<10;x=x+1)begin
     @(negedge clk);de=1;@(posedge clk);#1;
     if(m!=3&&out!==24'h123456)$fatal(1,"non-FILL contaminated by ROI/box M%d x%d y%d",m,x,y);
     if(m==3&&out==24'h20ff20)filled=filled+1;
     if(out==24'h00ffff)$fatal(1,"persistent ROI border");
    end
    @(negedge clk);de=0;repeat(3)@(negedge clk);
   end
  end
  if(filled==0)$fatal(1,"FILL target box absent");
  $display("tb_ext_fill_osd PASS");$finish;
 end
endmodule
