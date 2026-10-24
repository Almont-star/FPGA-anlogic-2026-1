`include "xt_params.vh"
// Module: motion_intrusion; tracks motion and confirms ROI occupancy per frame.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Inputs are valid at I_frame_done.
// Resources: coordinate registers/adders. TODO(阶段3): tune ROI and motion threshold on board.
module motion_intrusion #(parameter [11:0] MOTION_DELTA=`XT_MOTION_DELTA,
 parameter [19:0] MIN_ROI_RED_PIXELS=`XT_MIN_ROI_RED_PIXELS,
 parameter integer CONFIRM_FRAMES=`XT_INTRUSION_CONFIRM_FRAMES)(
 input wire I_clk,I_rst_n,I_frame_done,I_armed,I_target_valid,input wire[19:0]I_roi_pixel_count,
 input wire[11:0]I_min_x,I_max_x,I_min_y,I_max_y,
 output reg O_detected,O_motion,O_intrusion);
 reg S_prev_valid;reg[11:0]S_prev_cx,S_prev_cy;reg[31:0]S_roi_streak;
 wire[12:0]S_cx_sum={1'b0,I_min_x}+{1'b0,I_max_x},S_cy_sum={1'b0,I_min_y}+{1'b0,I_max_y};
 wire[11:0]S_cx=S_cx_sum[12:1],S_cy=S_cy_sum[12:1];
 wire[11:0]S_dx=(S_cx>=S_prev_cx)?S_cx-S_prev_cx:S_prev_cx-S_cx,S_dy=(S_cy>=S_prev_cy)?S_cy-S_prev_cy:S_prev_cy-S_cy;
 wire[12:0]S_motion_sum={1'b0,S_dx}+{1'b0,S_dy};
 wire S_roi_hit=I_target_valid&&(I_roi_pixel_count>=MIN_ROI_RED_PIXELS);
 always@(posedge I_clk)begin if(!I_rst_n)begin S_prev_valid<=0;S_prev_cx<=0;S_prev_cy<=0;S_roi_streak<=0;O_detected<=0;O_motion<=0;O_intrusion<=0;end
 else begin
  if(!I_armed)begin S_roi_streak<=0;O_intrusion<=0;end
  if(I_frame_done)begin
   O_detected<=I_target_valid;O_motion<=I_target_valid&&S_prev_valid&&(S_motion_sum>=MOTION_DELTA);
   S_prev_valid<=I_target_valid;if(I_target_valid)begin S_prev_cx<=S_cx;S_prev_cy<=S_cy;end
   if(!I_armed||!S_roi_hit)begin S_roi_streak<=0;O_intrusion<=0;end
   else if(S_roi_streak<CONFIRM_FRAMES)begin S_roi_streak<=S_roi_streak+1'b1;O_intrusion<=(S_roi_streak==CONFIRM_FRAMES-1);end
   else O_intrusion<=1;
  end
 end end
endmodule
