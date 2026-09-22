`include "xt_params.vh"
// Module: motion_intrusion; compares frame-to-frame target centres inside an ROI.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Inputs are valid at I_frame_done.
// Resources: coordinate registers/adders. TODO(阶段3): tune ROI and motion threshold on board.
module motion_intrusion #(parameter [11:0] ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,MOTION_DELTA=`XT_MOTION_DELTA)(
 input wire I_clk,I_rst_n,I_frame_done,I_armed,I_target_valid,input wire[11:0]I_min_x,I_max_x,I_min_y,I_max_y,
 output reg O_detected,O_motion,O_intrusion);
 reg S_prev_valid;reg[11:0]S_prev_cx,S_prev_cy;wire[11:0]S_cx=(I_min_x+I_max_x)>>1,S_cy=(I_min_y+I_max_y)>>1;
 wire[11:0]S_dx=(S_cx>=S_prev_cx)?S_cx-S_prev_cx:S_prev_cx-S_cx,S_dy=(S_cy>=S_prev_cy)?S_cy-S_prev_cy:S_prev_cy-S_cy;
 wire S_in_roi=(I_max_x>=ROI_X0)&&(I_min_x<=ROI_X1)&&(I_max_y>=ROI_Y0)&&(I_min_y<=ROI_Y1);
 always@(posedge I_clk)begin if(!I_rst_n)begin S_prev_valid<=0;S_prev_cx<=0;S_prev_cy<=0;O_detected<=0;O_motion<=0;O_intrusion<=0;end
 else if(I_frame_done)begin O_detected<=I_target_valid;O_motion<=I_target_valid&&S_prev_valid&&((S_dx+S_dy)>=MOTION_DELTA);O_intrusion<=I_armed&&I_target_valid&&S_prev_valid&&S_in_roi&&((S_dx+S_dy)>=MOTION_DELTA);S_prev_valid<=I_target_valid;if(I_target_valid)begin S_prev_cx<=S_cx;S_prev_cy<=S_cy;end end end
endmodule
