`include "xt_params.vh"
// Module: xt_osd_overlay; HDMI-domain ROI/target/status overlay.
// Clock/reset: HDMI pixel I_clk, synchronous active-low I_rst_n. Input metadata is a stable HDMI snapshot.
// Timing: one-pixel registered video path; status lives clear of the mixer logo.
module xt_osd_overlay #(parameter[11:0]ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,
 parameter BRIGHTNESS_COMPARE=1'b0,BRIGHTNESS_FULL=1'b0,BRIGHTNESS_MILD_COMPARE=1'b0,
 parameter EXT_HUD=1'b0,parameter CHROMA_STATS=1'b0,parameter[7:0]CHROMA_VERSION=8'h15,parameter[11:0]BRIGHT_SPLIT_X=12'd640)(
 input wire I_clk,I_rst_n,I_video_vsync,I_video_hsync,I_video_de,input wire[23:0]I_video_data,
 input wire[2:0]I_style,input wire I_enhance,I_key_bank,
 input wire[1:0]I_mode,I_preset,input wire I_armed,I_detected,I_motion,I_alarm,input wire[15:0]I_alarm_count,
 input wire[11:0]I_min_x,I_max_x,I_min_y,I_max_y,input wire[119:0]I_chroma_stats,
 output wire O_video_vsync,O_video_hsync,O_video_de,output wire[23:0]O_video_data);
 reg S_vs,S_hs,S_de,S_vs_d,S_de_d,S_line_seen;reg[23:0]S_data,S_bright;reg[11:0]S_x,S_y,S_min_x,S_max_x,S_min_y,S_max_y;reg[1:0]S_mode,S_preset;reg[2:0]S_style;reg S_enhance,S_key_bank;reg S_armed,S_detected,S_motion,S_alarm;reg[15:0]S_count;reg[4:0]S_char;
 // Same display-only curve as the 2026-10-03 board comparison.
 function[7:0]F_srgb8;input[7:0]x;reg[7:0]base,step;reg[11:0]fraction;begin
  case(x[7:4])
   4'd0:begin base=0;step=71;end 4'd1:begin base=71;step=28;end
   4'd2:begin base=99;step=21;end 4'd3:begin base=120;step=17;end
   4'd4:begin base=137;step=15;end 4'd5:begin base=152;step=13;end
   4'd6:begin base=165;step=12;end 4'd7:begin base=177;step=11;end
   4'd8:begin base=188;step=10;end 4'd9:begin base=198;step=10;end
   4'd10:begin base=208;step=8;end 4'd11:begin base=216;step=9;end
   4'd12:begin base=225;step=8;end 4'd13:begin base=233;step=8;end
   4'd14:begin base=241;step=7;end default:begin base=248;step=7;end
  endcase
  fraction=step*x[3:0]+12'd8;
  F_srgb8=base+fraction[11:4];
 end endfunction
 // Half-strength correction retains more highlight contrast than the diagnostic.
 function[7:0]F_mild8;input[7:0]x;reg[8:0]blend;begin
  blend={1'b0,x}+{1'b0,F_srgb8(x)}+9'd1;
  F_mild8=blend[8:1];
 end endfunction
 wire[23:0]S_camera_data=(BRIGHTNESS_FULL||((BRIGHTNESS_COMPARE||BRIGHTNESS_MILD_COMPARE)&&(S_x>=BRIGHT_SPLIT_X)))?S_bright:S_data;
 wire S_compare_split=!BRIGHTNESS_FULL&&(BRIGHTNESS_COMPARE||BRIGHTNESS_MILD_COMPARE)&&(S_x==BRIGHT_SPLIT_X);
 wire S_roi=((S_x>=ROI_X0)&&(S_x<=ROI_X1)&&((S_y==ROI_Y0)||(S_y==ROI_Y1)))||((S_y>=ROI_Y0)&&(S_y<=ROI_Y1)&&((S_x==ROI_X0)||(S_x==ROI_X1)));
 wire S_box=S_detected&&(((S_x>=S_min_x)&&(S_x<=S_max_x)&&((S_y==S_min_y)||(S_y==S_max_y)))||((S_y>=S_min_y)&&(S_y<=S_max_y)&&((S_x==S_min_x)||(S_x==S_max_x))));
 wire S_status=(S_x>=12'd800)&&(S_x<12'd1056)&&(S_y>=12'd16)&&(S_y<12'd24);
 wire[11:0]S_status_x=S_x-12'd800;
 always@(*)case(S_status_x[11:3])
 0:S_char=5'd16;1:S_char={3'b0,S_mode};2:S_char=5'd31;
 3:S_char=5'd17;4:S_char={3'b0,S_preset};5:S_char=5'd31;
 6:S_char=5'd10;7:S_char={4'b0,S_armed};8:S_char=5'd31;
 9:S_char=5'd18;10:S_char={4'b0,S_detected};11:S_char=5'd31;
 12:S_char=5'd19;13:S_char={4'b0,S_motion};14:S_char=5'd31;
 15:S_char=5'd20;16:S_char={4'b0,S_alarm};17:S_char=5'd31;
 18:S_char=5'd12;19:S_char={1'b0,S_count[15:12]};20:S_char={1'b0,S_count[11:8]};
 21:S_char={1'b0,S_count[7:4]};22:S_char={1'b0,S_count[3:0]};23:S_char=5'd31;24:S_char=5'd21;25:S_char={2'b0,S_style};
 26:S_char=5'd31;27:S_char=5'd14;28:S_char={4'b0,S_enhance};29:S_char=5'd31;30:S_char=5'd11;31:S_char={4'b0,S_key_bank};default:S_char=5'd31;
 endcase
 function[7:0]F_glyph;input[4:0]d;input[2:0]r;begin case(d)
 0:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h6e;3:F_glyph=8'h76;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 1:case(r)0:F_glyph=8'h18;1:F_glyph=8'h38;2:F_glyph=8'h18;3:F_glyph=8'h18;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 2:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h30;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 3:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h1c;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 4:case(r)0:F_glyph=8'h0c;1:F_glyph=8'h1c;2:F_glyph=8'h3c;3:F_glyph=8'h6c;4:F_glyph=8'h7e;5:F_glyph=8'h0c;6:F_glyph=8'h0c;default:F_glyph=0;endcase
 5:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h60;2:F_glyph=8'h7c;3:F_glyph=8'h06;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 6:case(r)0:F_glyph=8'h1c;1:F_glyph=8'h30;2:F_glyph=8'h60;3:F_glyph=8'h7c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 7:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h66;2:F_glyph=8'h06;3:F_glyph=8'h0c;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h18;default:F_glyph=0;endcase
 8:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 9:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h3e;4:F_glyph=8'h06;5:F_glyph=8'h0c;6:F_glyph=8'h38;default:F_glyph=0;endcase
 10:case(r)0:F_glyph=8'h18;1:F_glyph=8'h3c;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h7e;5:F_glyph=8'h66;6:F_glyph=8'h66;default:F_glyph=0;endcase
 11:case(r)0:F_glyph=8'h7c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h7c;4:F_glyph=8'h66;5:F_glyph=8'h66;6:F_glyph=8'h7c;default:F_glyph=0;endcase
 12:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h60;3:F_glyph=8'h60;4:F_glyph=8'h60;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 13:case(r)0:F_glyph=8'h78;1:F_glyph=8'h6c;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h66;5:F_glyph=8'h6c;6:F_glyph=8'h78;default:F_glyph=0;endcase
 14:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h60;2:F_glyph=8'h60;3:F_glyph=8'h7c;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 15:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h60;2:F_glyph=8'h60;3:F_glyph=8'h7c;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h60;default:F_glyph=0;endcase
 16:case(r)0:F_glyph=8'h63;1:F_glyph=8'h77;2:F_glyph=8'h7f;3:F_glyph=8'h6b;4:F_glyph=8'h63;5:F_glyph=8'h63;6:F_glyph=8'h63;default:F_glyph=0;endcase
 17:case(r)0:F_glyph=8'h7c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h7c;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h60;default:F_glyph=0;endcase
 18:case(r)0:F_glyph=8'h7e;1:F_glyph=8'h18;2:F_glyph=8'h18;3:F_glyph=8'h18;4:F_glyph=8'h18;5:F_glyph=8'h18;6:F_glyph=8'h18;default:F_glyph=0;endcase
 19:case(r)0:F_glyph=8'h66;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h66;4:F_glyph=8'h66;5:F_glyph=8'h3c;6:F_glyph=8'h18;default:F_glyph=0;endcase
 20:case(r)0:F_glyph=8'h60;1:F_glyph=8'h60;2:F_glyph=8'h60;3:F_glyph=8'h60;4:F_glyph=8'h60;5:F_glyph=8'h60;6:F_glyph=8'h7e;default:F_glyph=0;endcase
 21:case(r)0:F_glyph=8'h3c;1:F_glyph=8'h66;2:F_glyph=8'h60;3:F_glyph=8'h3c;4:F_glyph=8'h06;5:F_glyph=8'h66;6:F_glyph=8'h3c;default:F_glyph=0;endcase
 22:case(r)0:F_glyph=8'h7c;1:F_glyph=8'h66;2:F_glyph=8'h66;3:F_glyph=8'h7c;4:F_glyph=8'h78;5:F_glyph=8'h6c;6:F_glyph=8'h66;default:F_glyph=0;endcase
 default:F_glyph=0;endcase end endfunction
 // Two rows of completed-frame hex counters, outside the existing RGB panel.
 // E = A + L + C + R; D counts actual RGB changes and is a subset of A.
 reg [119:0] S_chroma_stats;
 wire S_stat_panel=CHROMA_STATS && S_x>=800 && S_x<968 &&
                    ((S_y>=28 && S_y<36)||(S_y>=40 && S_y<48));
 wire S_stat_version=CHROMA_STATS && S_x>=1000 && S_x<1024 && S_y>=28 && S_y<36;
 wire [11:0] S_stat_x=S_x-12'd800;
 wire [11:0] S_version_x=S_x-12'd1000;
 wire [2:0] S_stat_row=(S_y<40)?(S_y-28):(S_y-40);
 wire [5:0] S_stat_col=S_stat_x[8:3];
 reg [19:0] S_stat_word;
 reg [4:0] S_stat_label,S_stat_char;
 reg [2:0] S_stat_digit;
 always @* begin
  S_stat_word=0;S_stat_label=31;S_stat_digit=7;S_stat_char=31;
  if(S_stat_col<7) begin
   S_stat_word=(S_y<40)?S_chroma_stats[119:100]:S_chroma_stats[59:40];
   S_stat_label=(S_y<40)?5'd14:5'd20;S_stat_digit=S_stat_col;
  end else if(S_stat_col<14) begin
   S_stat_word=(S_y<40)?S_chroma_stats[99:80]:S_chroma_stats[39:20];
   S_stat_label=(S_y<40)?5'd10:5'd12;S_stat_digit=S_stat_col-7;
  end else begin
   S_stat_word=(S_y<40)?S_chroma_stats[79:60]:S_chroma_stats[19:0];
   S_stat_label=(S_y<40)?5'd13:5'd22;S_stat_digit=S_stat_col-14;
  end
  case(S_stat_digit)
   0:S_stat_char=S_stat_label;
   1:S_stat_char={1'b0,S_stat_word[19:16]};2:S_stat_char={1'b0,S_stat_word[15:12]};
   3:S_stat_char={1'b0,S_stat_word[11:8]};4:S_stat_char={1'b0,S_stat_word[7:4]};
   5:S_stat_char={1'b0,S_stat_word[3:0]};default:S_stat_char=31;
  endcase
  if(S_stat_version) case(S_version_x[4:3])
   0:S_stat_char=15;1:S_stat_char={1'b0,CHROMA_VERSION[7:4]};
   2:S_stat_char={1'b0,CHROMA_VERSION[3:0]};default:S_stat_char=31;
  endcase
 end
 wire [7:0] S_stat_bits=F_glyph(S_stat_char,S_stat_version?(S_y-28):S_stat_row);
 wire S_stat_ink=S_stat_bits[7-(S_stat_version?S_version_x[2:0]:S_stat_x[2:0])];
 always @(posedge I_clk) begin
  if(!I_rst_n) S_chroma_stats<=0;
  else if(S_vs && !S_vs_d) S_chroma_stats<=I_chroma_stats;
 end
 wire[7:0]S_glyph=F_glyph(S_char,S_y[2:0]);
 wire S_text=S_status&&S_glyph[7-S_status_x[2:0]];
 always@(posedge I_clk)begin if(!I_rst_n)begin S_vs<=0;S_hs<=0;S_de<=0;S_vs_d<=0;S_line_seen<=0;S_data<=0;S_bright<=0;S_x<=0;S_y<=0;S_mode<=0;S_preset<=0;S_style<=0;S_enhance<=0;S_key_bank<=1;S_armed<=0;S_detected<=0;S_motion<=0;S_alarm<=0;S_count<=0;S_min_x<=0;S_max_x<=0;S_min_y<=0;S_max_y<=0;end else begin
  S_vs<=I_video_vsync;S_hs<=I_video_hsync;S_de<=I_video_de;S_data<=I_video_data;S_vs_d<=S_vs;S_de_d<=S_de;
  if(BRIGHTNESS_FULL||BRIGHTNESS_MILD_COMPARE)S_bright<={F_mild8(I_video_data[23:16]),F_mild8(I_video_data[15:8]),F_mild8(I_video_data[7:0])};
  else if(BRIGHTNESS_COMPARE)S_bright<={F_srgb8(I_video_data[23:16]),F_srgb8(I_video_data[15:8]),F_srgb8(I_video_data[7:0])};
  if(S_vs&&!S_vs_d)begin S_x<=0;S_y<=0;S_line_seen<=0;S_mode<=I_mode;S_preset<=I_preset;S_style<=I_style;S_enhance<=I_enhance;S_key_bank<=I_key_bank;S_armed<=I_armed;S_detected<=I_detected;S_motion<=I_motion;S_alarm<=I_alarm;S_count<=I_alarm_count;S_min_x<=I_min_x;S_max_x<=I_max_x;S_min_y<=I_min_y;S_max_y<=I_max_y;end
  else if(I_video_de&&!S_de)begin S_x<=0;S_y<=S_line_seen?S_y+1'b1:12'd0;S_line_seen<=1;end
  else if(I_video_de)S_x<=S_x+1'b1;end end
 assign O_video_vsync=S_vs;assign O_video_hsync=S_hs;assign O_video_de=S_de;assign O_video_data=!S_de?0:EXT_HUD?((S_mode==2'd3&&S_box)?24'h20ff20:S_camera_data):S_text?24'hfff200:(S_stat_panel||S_stat_version)?(S_stat_ink?24'hfff200:24'h000000):S_box?(S_alarm?24'hff2020:24'h20ff20):S_roi?24'h00ffff:S_compare_split?24'hffffff:S_camera_data;
endmodule
