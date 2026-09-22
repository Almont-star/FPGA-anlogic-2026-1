`include "xt_params.vh"
// Module: xt_osd_overlay; HDMI-domain ROI/target/status overlay.
// Clock/reset: HDMI pixel I_clk, synchronous active-low I_rst_n. Input metadata is a stable HDMI snapshot.
// Timing: one-pixel registered video path; no division/modulo on pixel path. TODO(阶段3): add approved Anlogic logo bitmap.
module xt_osd_overlay #(parameter[11:0]ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1)(
 input wire I_clk,I_rst_n,I_video_vsync,I_video_hsync,I_video_de,input wire[23:0]I_video_data,
 input wire[1:0]I_mode,I_preset,input wire I_armed,I_detected,I_motion,I_alarm,input wire[11:0]I_alarm_bcd,
 input wire[11:0]I_min_x,I_max_x,I_min_y,I_max_y,output wire O_video_vsync,O_video_hsync,O_video_de,output wire[23:0]O_video_data);
 reg S_vs,S_hs,S_de,S_vs_d,S_de_d;reg[23:0]S_data;reg[11:0]S_x,S_y,S_min_x,S_max_x,S_min_y,S_max_y;reg[1:0]S_mode,S_preset;reg S_armed,S_detected,S_motion,S_alarm;reg[11:0]S_bcd;reg[3:0]S_digit;
 wire S_roi=((S_x>=ROI_X0)&&(S_x<=ROI_X1)&&((S_y==ROI_Y0)||(S_y==ROI_Y1)))||((S_y>=ROI_Y0)&&(S_y<=ROI_Y1)&&((S_x==ROI_X0)||(S_x==ROI_X1)));
 wire S_box=S_detected&&(((S_x>=S_min_x)&&(S_x<=S_max_x)&&((S_y==S_min_y)||(S_y==S_max_y)))||((S_y>=S_min_y)&&(S_y<=S_max_y)&&((S_x==S_min_x)||(S_x==S_max_x))));
 wire S_status=(S_x>=12'd16)&&(S_x<12'd96)&&(S_y>=12'd16)&&(S_y<12'd24);
 always@(*)case(S_x[5:3])0:S_digit={2'b0,S_mode};1:S_digit={2'b0,S_preset};2:S_digit={3'b0,S_armed};3:S_digit={3'b0,S_detected};4:S_digit={3'b0,S_motion};5:S_digit={3'b0,S_alarm};6:S_digit=S_bcd[11:8];7:S_digit=S_bcd[7:4];default:S_digit=S_bcd[3:0];endcase
 function[7:0]F_glyph;input[3:0]d;input[2:0]r;begin case(d)
 0:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h6e;3:F_glyph=8'h76;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 1:case(r)0:F_glyph=8'h18;1:F_glyph=8'h38;2:F_glyph=8'h18;3:F_glyph=8'h18;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 2:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h30;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 3:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 4:case(r)0:F_glyph=8'h0c;1:F_glyph=8'h1c;2:F_glyph=8'h3c;3:F_glyph=8'h6c;4:F_glyph=8'h7e;5:F_glyph=8'h0c;6:F_glyph=8'h0c;default:F_glyph=0;endcase
 5:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h60;2:F_glyph=8'h7c;3:F_glyph=8'h06;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 6:case(r)0:F_glyph=8'h1c;1:F_glyph=8'h30;2:F_glyph=8'h60;3:F_glyph=8'h7c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 7:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h0c;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h18;default:F_glyph=0;endcase
 8:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 default:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3e;4:F_glyph=8'h06;5:F_glyph=8'h0c;6:F_glyph=8'h38;default:F_glyph=0;endcase endcase end endfunction
 wire[7:0]S_glyph=F_glyph(S_digit,S_y[2:0]);
 wire S_text=S_status&&S_glyph[7-S_x[2:0]];
 always@(posedge I_clk)begin if(!I_rst_n)begin S_vs<=0;S_hs<=0;S_de<=0;S_vs_d<=0;S_de_d<=0;S_data<=0;S_x<=0;S_y<=0;S_mode<=0;S_preset<=0;S_armed<=0;S_detected<=0;S_motion<=0;S_alarm<=0;S_bcd<=0;S_min_x<=0;S_max_x<=0;S_min_y<=0;S_max_y<=0;end else begin
  S_vs<=I_video_vsync;S_hs<=I_video_hsync;S_de<=I_video_de;S_data<=I_video_data;S_vs_d<=S_vs;S_de_d<=S_de;
  if(S_vs&&!S_vs_d)begin S_x<=0;S_y<=0;S_mode<=I_mode;S_preset<=I_preset;S_armed<=I_armed;S_detected<=I_detected;S_motion<=I_motion;S_alarm<=I_alarm;S_bcd<=I_alarm_bcd;S_min_x<=I_min_x;S_max_x<=I_max_x;S_min_y<=I_min_y;S_max_y<=I_max_y;end else if(S_de&&!S_de_d)begin S_x<=1;S_y<=S_y+1'b1;end else if(S_de)S_x<=S_x+1'b1;end end
 assign O_video_vsync=S_vs;assign O_video_hsync=S_hs;assign O_video_de=S_de;assign O_video_data=!S_de?0:S_text?24'hffffff:S_box?(S_alarm?24'hff2020:24'h20ff20):S_roi?24'hffff00:S_data;
endmodule
