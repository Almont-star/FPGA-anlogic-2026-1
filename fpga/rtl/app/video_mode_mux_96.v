`include "xt_params.vh"
// Module: video_mode_mux_96; frame-selected raw/gray/edge output with display-side digital gain.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Stream ports follow RGB96 contract.
// Resources/timing: edge IP dominates; raw/gray are one pipeline cycle. TODO(阶段3): TD timing check.
// Brightness: xt_brightness_96 is purely combinational, so the register count is unchanged
//   (input reg -> output mux reg). EDGE mode is deliberately left un-gained (binary edge map).
//   The gain never reaches red_mask_96 / target_stats_96: detection still sees the raw picture.
module video_mode_mux_96 #(parameter[11:0]IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,parameter[7:0]EDGE_TH=`XT_EDGE_THRESHOLD,
 parameter[15:0]BRIGHT_1E8=`XT_BRIGHT_GAIN_1E8)(
 input wire I_clk,I_rst_n,input wire[1:0]I_mode,input wire[95:0]I_tdata,input wire I_tlast,I_tuser,I_tvalid,
 output reg[95:0]O_tdata,output reg O_tlast,O_tuser,O_tvalid);
 wire[95:0]S_gray,S_edge;wire S_edge_last,S_edge_user,S_edge_valid;reg[95:0]S_raw_d,S_gray_d;reg S_last_d,S_user_d,S_valid_d;reg[1:0]S_mode_active;
 wire[95:0]S_raw_lift,S_gray_lift;
 gray_96 u_gray(.I_tdata(I_tdata),.O_tdata(S_gray));
 edge_detect_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.EDGE_TH(EDGE_TH))u_edge(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_tlast(I_tlast),.I_tuser(I_tuser),.I_tdata(I_tdata),.I_tvalid(I_tvalid),.I_tready(1'b1),.O_tlast(S_edge_last),.O_tuser(S_edge_user),.O_tdata(S_edge),.O_tvalid(S_edge_valid),.O_tready());
 xt_brightness_96 #(.GAIN_1E8(BRIGHT_1E8))u_lift_raw(.I_tdata(I_tdata),.O_tdata(S_raw_lift));
 xt_brightness_96 #(.GAIN_1E8(BRIGHT_1E8))u_lift_gray(.I_tdata(S_gray),.O_tdata(S_gray_lift));
 always@(posedge I_clk)begin if(!I_rst_n)begin S_raw_d<=0;S_gray_d<=0;S_last_d<=0;S_user_d<=0;S_valid_d<=0;S_mode_active<=`XT_MODE_RAW;O_tdata<=0;O_tlast<=0;O_tuser<=0;O_tvalid<=0;end else begin
  if(I_tuser)S_mode_active<=I_mode;S_raw_d<=S_raw_lift;S_gray_d<=S_gray_lift;S_last_d<=I_tlast;S_user_d<=I_tuser;S_valid_d<=I_tvalid;
  if(S_mode_active==`XT_MODE_EDGE)begin O_tdata<=S_edge;O_tlast<=S_edge_last;O_tuser<=S_edge_user;O_tvalid<=S_edge_valid;end else begin O_tdata<=(S_mode_active==`XT_MODE_GRAY)?S_gray_d:S_raw_d;O_tlast<=S_last_d;O_tuser<=S_user_d;O_tvalid<=S_valid_d;end end end
endmodule
