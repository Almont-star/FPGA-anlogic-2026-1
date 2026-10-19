`include "xt_params.vh"
// Two registered stages. SOF may be separate from valid. Selection travels with
// its beat, so the previous frame's final beat never uses next-frame controls.
module video_mode_mux_96 #(parameter[11:0]IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,parameter[7:0]EDGE_TH=`XT_EDGE_THRESHOLD,parameter SC520_TIMING=0)(
 input wire I_clk,I_rst_n,input wire[1:0]I_mode,input wire[2:0]I_style,input wire[3:0]I_red_mask,input wire[95:0]I_tdata,input wire I_tlast,I_tuser,I_tvalid,
 output reg[95:0]O_tdata,output reg O_tlast,O_tuser,O_tvalid,output wire[1:0]O_mode_active,output wire[2:0]O_style_active);
 wire[95:0]S_gray,S_edge,S_highlight,S_styled;wire S_edge_last,S_edge_user,S_edge_valid;
 reg[95:0]S_display_d;reg S_last_d,S_user_d,S_valid_d,S_edge_sel_d;reg[1:0]S_mode_active;reg[2:0]S_style_active;
 reg[95:0]S_display_d2;reg S_last_d2,S_user_d2,S_valid_d2,S_edge_sel_d2;
 wire[1:0]S_mode_now=I_tuser?I_mode:S_mode_active;
 wire[2:0]S_style_now=I_tuser?I_style:S_style_active;
 assign O_mode_active=S_mode_active;
 assign O_style_active=S_style_active;
 gray_96 u_gray(.I_tdata(I_tdata),.O_tdata(S_gray));
 red_highlight_96 u_highlight(.I_gray(S_gray),.I_red_mask(I_red_mask),.O_tdata(S_highlight));
 style_map_96 u_style(.I_tdata(I_tdata),.I_gray(S_gray),.I_style(S_style_now),.O_tdata(S_styled));
 edge_detect_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.EDGE_TH(EDGE_TH),.SC520_TIMING(SC520_TIMING))u_edge(.I_clk(I_clk),.I_rst_n(I_rst_n),.I_tlast(I_tlast),.I_tuser(I_tuser),.I_tdata(I_tdata),.I_tvalid(I_tvalid),.I_tready(1'b1),.O_tlast(S_edge_last),.O_tuser(S_edge_user),.O_tdata(S_edge),.O_tvalid(S_edge_valid),.O_tready());
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_display_d2<=0;S_last_d2<=0;S_user_d2<=0;S_valid_d2<=0;S_edge_sel_d2<=0;end
  else begin S_display_d2<=S_display_d;S_last_d2<=S_last_d;S_user_d2<=S_user_d;S_valid_d2<=S_valid_d;S_edge_sel_d2<=S_edge_sel_d;end
 end
 wire S_edge_select=SC520_TIMING ? S_edge_sel_d2:S_edge_sel_d;
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_display_d<=0;S_last_d<=0;S_user_d<=0;S_valid_d<=0;S_edge_sel_d<=0;S_mode_active<=`XT_MODE_RAW;S_style_active<=`XT_STYLE_RAW;O_tdata<=0;O_tlast<=0;O_tuser<=0;O_tvalid<=0;end
  else begin
   if(I_tuser)begin S_mode_active<=I_mode;S_style_active<=I_style;end
   S_display_d<=(S_mode_now==`XT_MODE_GRAY)?S_gray:(S_mode_now==`XT_MODE_SECURITY)?S_highlight:S_styled;
   S_last_d<=I_tlast;S_user_d<=I_tuser;S_valid_d<=I_tvalid;S_edge_sel_d<=(S_mode_now==`XT_MODE_EDGE);
   O_tdata<=S_edge_select?S_edge:(SC520_TIMING ? S_display_d2:S_display_d);O_tlast<=S_edge_select?S_edge_last:(SC520_TIMING ? S_last_d2:S_last_d);
   O_tuser<=S_edge_select?S_edge_user:(SC520_TIMING ? S_user_d2:S_user_d);O_tvalid<=S_edge_select?S_edge_valid:(SC520_TIMING ? S_valid_d2:S_valid_d);
  end
 end
endmodule
