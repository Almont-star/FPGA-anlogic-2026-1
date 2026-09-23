`include "xt_params.vh"
// Module: xt_video_pipeline_96; display processing plus red-target statistics.
// Clock/reset: ISP I_clk, synchronous active-low I_rst_n. Stream: RGB96 / 4 pixels per cycle.
// Resources: mode pipeline, mask comparators, per-frame counters. TODO(阶段3): full TD timing signoff.
module xt_video_pipeline_96 #(parameter[11:0]IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,MIN_BOX_SIZE=`XT_MIN_BOX_SIZE,
 ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,parameter[19:0]MIN_RED_PIXELS=`XT_MIN_RED_PIXELS)(
 input wire I_clk,I_rst_n,input wire[1:0]I_mode,I_preset,input wire[95:0]I_tdata,input wire I_tlast,I_tuser,I_tvalid,
 output wire[95:0]O_tdata,output wire O_tlast,O_tuser,O_tvalid,O_frame_done,O_target_valid,
 output wire[19:0]O_pixel_count,O_roi_pixel_count,output wire[11:0]O_min_x,O_max_x,O_min_y,O_max_y);
 wire[3:0]S_mask;red_mask_96 u_red(.I_tdata(I_tdata),.I_preset(I_preset),.O_mask(S_mask));
 target_stats_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.MIN_BOX_SIZE(MIN_BOX_SIZE),.MIN_RED_PIXELS(MIN_RED_PIXELS),
 .ROI_X0(ROI_X0),.ROI_X1(ROI_X1),.ROI_Y0(ROI_Y0),.ROI_Y1(ROI_Y1))u_stats(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_tuser(I_tuser),.I_tlast(I_tlast),.I_tvalid(I_tvalid),.I_mask(S_mask),.O_frame_done(O_frame_done),.O_target_valid(O_target_valid),.O_pixel_count(O_pixel_count),.O_roi_pixel_count(O_roi_pixel_count),.O_min_x(O_min_x),.O_max_x(O_max_x),.O_min_y(O_min_y),.O_max_y(O_max_y));
 video_mode_mux_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT))u_mode(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_mode(I_mode),.I_tdata(I_tdata),.I_tlast(I_tlast),.I_tuser(I_tuser),.I_tvalid(I_tvalid),.O_tdata(O_tdata),.O_tlast(O_tlast),.O_tuser(O_tuser),.O_tvalid(O_tvalid));
endmodule
