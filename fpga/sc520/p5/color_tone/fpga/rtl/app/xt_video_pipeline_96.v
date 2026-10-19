`include "xt_params.vh"
// Module: xt_video_pipeline_96; display processing plus red-target statistics.
// Clock/reset: ISP I_clk, synchronous active-low I_rst_n. Stream: RGB96 / 4 pixels per cycle.
// Resources: mode pipeline, mask comparators, per-frame counters. TODO(阶段3): full TD timing signoff.
module xt_video_pipeline_96 #(parameter[11:0]IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,MIN_BOX_SIZE=`XT_MIN_BOX_SIZE,
 ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,parameter[19:0]MIN_RED_PIXELS=`XT_MIN_RED_PIXELS,parameter SC520_TIMING=0)(
 input wire I_clk,I_rst_n,input wire[1:0]I_mode,I_preset,input wire[2:0]I_style,input wire I_enhance,input wire[95:0]I_tdata,input wire I_tlast,I_tuser,I_tvalid,
 output wire[95:0]O_tdata,output wire O_tlast,O_tuser,O_tvalid,O_frame_done,O_target_valid,
 output wire[19:0]O_pixel_count,O_roi_pixel_count,output wire[11:0]O_min_x,O_max_x,O_min_y,O_max_y,
 output wire[1:0]O_mode_displayed,output wire[2:0]O_style_displayed,output wire O_enhance_active);
 wire[3:0]S_mask;red_mask_96 u_red(.I_tdata(I_tdata),.I_preset(I_preset),.O_mask(S_mask));
 reg[3:0]S_stats_mask;reg S_stats_user,S_stats_last,S_stats_valid;
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_stats_mask<=0;S_stats_user<=0;S_stats_last<=0;S_stats_valid<=0;end
  else begin S_stats_mask<=S_mask;S_stats_user<=I_tuser;S_stats_last<=I_tlast;S_stats_valid<=I_tvalid;end
 end
 target_stats_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.MIN_BOX_SIZE(MIN_BOX_SIZE),.MIN_RED_PIXELS(MIN_RED_PIXELS),
 .ROI_X0(ROI_X0),.ROI_X1(ROI_X1),.ROI_Y0(ROI_Y0),.ROI_Y1(ROI_Y1))u_stats(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_tuser(SC520_TIMING ? S_stats_user:I_tuser),.I_tlast(SC520_TIMING ? S_stats_last:I_tlast),.I_tvalid(SC520_TIMING ? S_stats_valid:I_tvalid),.I_mask(SC520_TIMING ? S_stats_mask:S_mask),.O_frame_done(O_frame_done),.O_target_valid(O_target_valid),.O_pixel_count(O_pixel_count),.O_roi_pixel_count(O_roi_pixel_count),.O_min_x(O_min_x),.O_max_x(O_max_x),.O_min_y(O_min_y),.O_max_y(O_max_y));
 wire[95:0]S_pre_data;wire S_pre_last,S_pre_user,S_pre_valid;
 reg[3:0]S_mask_d;reg[1:0]S_mode_d;reg[2:0]S_style_d;
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_mask_d<=0;S_mode_d<=0;S_style_d<=0;end
  else begin S_mask_d<=S_mask;S_mode_d<=I_mode;S_style_d<=I_style;end
 end
 contrast_enhance_96 u_enhance(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_enable(I_enhance),.I_tdata(I_tdata),
  .I_tlast(I_tlast),.I_tuser(I_tuser),.I_tvalid(I_tvalid),.O_tdata(S_pre_data),.O_tlast(S_pre_last),
  .O_tuser(S_pre_user),.O_tvalid(S_pre_valid),.O_enable_active(O_enhance_active));
 video_mode_mux_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.SC520_TIMING(SC520_TIMING))u_mode(.I_clk(I_clk),.I_rst_n(I_rst_n),
  .I_mode(S_mode_d),.I_style(S_style_d),.I_red_mask(S_mask_d),.I_tdata(S_pre_data),.I_tlast(S_pre_last),
  .I_tuser(S_pre_user),.I_tvalid(S_pre_valid),.O_tdata(O_tdata),.O_tlast(O_tlast),.O_tuser(O_tuser),
  .O_tvalid(O_tvalid),.O_mode_active(O_mode_displayed),.O_style_active(O_style_displayed));
endmodule
