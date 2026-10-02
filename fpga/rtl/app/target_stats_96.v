`include "xt_params.vh"
// Module: target_stats_96; frame-local count and bounding box for four-pixel masks.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Stream: RGB96 contract, I_mask[3:0].
// Resources: counters/comparators. TODO(阶段3): calibrate MIN_RED_PIXELS with recorded scenes.
module target_stats_96 #(parameter [11:0] IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,MIN_BOX_SIZE=`XT_MIN_BOX_SIZE,
 ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,
 parameter[19:0]MIN_RED_PIXELS=`XT_MIN_RED_PIXELS)(
 input wire I_clk,I_rst_n,I_tuser,I_tlast,I_tvalid,input wire[3:0]I_mask,output reg O_frame_done,O_target_valid,
 output reg[19:0]O_pixel_count,O_roi_pixel_count,output reg[11:0]O_min_x,O_max_x,O_min_y,O_max_y);
 reg[11:0]S_x,S_y,S_min_x,S_max_x,S_min_y,S_max_y;reg[19:0]S_count,S_roi_count;integer i;
 reg[11:0]N_min_x,N_max_x,N_min_y,N_max_y,N_x,N_y;reg[19:0]N_count,N_roi_count;reg N_valid;
 always@(*)begin
  N_x=S_x;N_y=S_y;N_min_x=S_min_x;N_max_x=S_max_x;N_min_y=S_min_y;N_max_y=S_max_y;N_count=S_count;N_roi_count=S_roi_count;
  if(I_tuser)begin N_x=0;N_y=0;N_min_x=IMG_WIDTH-1'b1;N_max_x=0;N_min_y=IMG_HEIGHT-1'b1;N_max_y=0;N_count=0;N_roi_count=0;end
  if(I_tvalid)begin for(i=0;i<4;i=i+1)if(I_mask[3-i])begin N_count=N_count+1'b1;
   if((N_x+i>=ROI_X0)&&(N_x+i<=ROI_X1)&&(N_y>=ROI_Y0)&&(N_y<=ROI_Y1))N_roi_count=N_roi_count+1'b1;
   if(N_x+i<N_min_x)N_min_x=N_x+i;if(N_x+i>N_max_x)N_max_x=N_x+i;if(N_y<N_min_y)N_min_y=N_y;if(N_y>N_max_y)N_max_y=N_y;end
   if(I_tlast)begin N_x=0;if(N_y<IMG_HEIGHT-1'b1)N_y=N_y+1'b1;end else N_x=N_x+12'd4;end
  N_valid=(N_count>=MIN_RED_PIXELS)&&((N_max_x-N_min_x+1'b1)>=MIN_BOX_SIZE)&&((N_max_y-N_min_y+1'b1)>=MIN_BOX_SIZE);
 end
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_x<=0;S_y<=0;S_count<=0;S_roi_count<=0;S_min_x<=IMG_WIDTH-1'b1;S_max_x<=0;S_min_y<=IMG_HEIGHT-1'b1;S_max_y<=0;O_frame_done<=0;O_target_valid<=0;O_pixel_count<=0;O_roi_pixel_count<=0;O_min_x<=0;O_max_x<=0;O_min_y<=0;O_max_y<=0;end
  // SOF is meaningful even on a bubble; don't retain the previous frame's
  // coordinates/counts. Only a valid final-row EOL publishes frame metadata.
  else begin O_frame_done<=0;if(I_tvalid||I_tuser)begin S_x<=N_x;S_y<=N_y;S_count<=N_count;S_roi_count<=N_roi_count;S_min_x<=N_min_x;S_max_x<=N_max_x;S_min_y<=N_min_y;S_max_y<=N_max_y;
   if(I_tvalid&&I_tlast&&((I_tuser?12'd0:S_y)==IMG_HEIGHT-1'b1))begin O_frame_done<=1;O_target_valid<=N_valid;O_pixel_count<=N_count;O_roi_pixel_count<=N_roi_count;O_min_x<=N_min_x;O_max_x<=N_max_x;O_min_y<=N_min_y;O_max_y<=N_max_y;end end end
 end
endmodule
