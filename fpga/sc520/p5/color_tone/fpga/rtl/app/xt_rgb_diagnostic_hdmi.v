// HDMI-domain diagnostic tap, before display gamma and new overlays.
// The 32 x 32 sample grid avoids the fixed mixer logo and counter. These
// are post-ISP RGB measurements, not sensor RAW black-level calibration.
module xt_rgb_diagnostic_hdmi(
 input wire I_clk,I_rst_n,I_video_vsync,I_video_hsync,I_video_de,
 input wire [23:0] I_video_data,
 output reg O_video_vsync,O_video_hsync,O_video_de,
 output reg [23:0] O_video_data,
 output reg O_valid,
 output reg [10:0] O_count,O_dark,O_high,
 output reg [23:0] O_mean,O_min,O_max
);
 reg vs_d,de_d,line_seen,frame_seen,bad;
 reg [11:0] x,y;
 reg [10:0] count,dark,high;
 reg [17:0] sum_r,sum_g,sum_b;
 reg [23:0] min_rgb,max_rgb;
 wire frame_start=I_video_vsync&&!vs_d;
 wire line_start=I_video_de&&!de_d;
 wire [11:0] px=line_start?12'd0:x;
 wire [11:0] py=line_start?(line_seen?y+12'd1:12'd0):y;
 wire sample=I_video_de&&frame_seen&&
     px>=12'd144&&px<=12'd1136&&px[4:0]==5'd16&&
     py>=12'd192&&py<=12'd688&&py[3:0]==4'd0;
 wire [7:0] r=I_video_data[23:16],g=I_video_data[15:8],b=I_video_data[7:0];
 wire [9:0] luma_sum={2'b0,r}+{1'b0,g,1'b0}+{2'b0,b};
 wire [7:0] luma=luma_sum[9:2];

 // 5 x 7 font, enlarged to 10 x 14 within a 16 x 16 character cell.
 function [34:0] glyph;
 input [4:0] c;
 begin case(c)
  0:glyph=35'b01110_10001_10011_10101_11001_10001_01110;
  1:glyph=35'b00100_01100_00100_00100_00100_00100_01110;
  2:glyph=35'b01110_10001_00001_00010_00100_01000_11111;
  3:glyph=35'b11110_00001_00001_01110_00001_00001_11110;
  4:glyph=35'b00010_00110_01010_10010_11111_00010_00010;
  5:glyph=35'b11111_10000_10000_11110_00001_00001_11110;
  6:glyph=35'b01110_10000_10000_11110_10001_10001_01110;
  7:glyph=35'b11111_00001_00010_00100_01000_01000_01000;
  8:glyph=35'b01110_10001_10001_01110_10001_10001_01110;
  9:glyph=35'b01110_10001_10001_01111_00001_00001_01110;
  10:glyph=35'b01110_10001_10001_11111_10001_10001_10001;
  11:glyph=35'b11110_10001_10001_11110_10001_10001_11110;
  12:glyph=35'b01111_10000_10000_10000_10000_10000_01111;
  13:glyph=35'b11110_10001_10001_10001_10001_10001_11110;
  14:glyph=35'b11111_10000_10000_11110_10000_10000_11111;
  15:glyph=35'b11111_10000_10000_11110_10000_10000_10000;
  16:glyph=35'b11110_10001_10001_11110_10100_10010_10001; // R
  17:glyph=35'b01111_10000_10000_10111_10001_10001_01111; // G
  18:glyph=35'b10001_11001_10101_10011_10001_10001_10001; // N
  19:glyph=35'b10001_10001_10001_10001_10001_01010_00100; // V
  20:glyph=35'b10001_10001_10001_11111_10001_10001_10001; // H
  21:glyph=35'b10000_10000_10000_10000_10000_10000_11111; // L
  default:glyph=0;
 endcase end
 endfunction
 wire panel=px>=12'd800&&px<12'd976&&py>=12'd48&&py<12'd144;
 wire [11:0] tx=px-12'd800,ty=py-12'd48;
 wire [3:0] col=tx[7:4];
 wire [2:0] row=ty[6:4];
 reg [4:0] ch;
 reg [7:0] avg_value,lo_value,hi_value;
 always @(*) begin
  avg_value=0;lo_value=0;hi_value=0;ch=31;
  case(row)
   1:begin avg_value=O_mean[23:16];lo_value=O_min[23:16];hi_value=O_max[23:16];end
   2:begin avg_value=O_mean[15:8];lo_value=O_min[15:8];hi_value=O_max[15:8];end
   3:begin avg_value=O_mean[7:0];lo_value=O_min[7:0];hi_value=O_max[7:0];end
   default:begin end
  endcase
  if(row==0) case(col) 2:ch=10;5:ch=21;8:ch=20;default:ch=31;endcase
  else if(row<=3) case(col)
   0:ch=(row==1)?5'd16:(row==2)?5'd17:5'd11;
   2:ch={1'b0,avg_value[7:4]};3:ch={1'b0,avg_value[3:0]};
   5:ch={1'b0,lo_value[7:4]};6:ch={1'b0,lo_value[3:0]};
   8:ch={1'b0,hi_value[7:4]};9:ch={1'b0,hi_value[3:0]};default:ch=31;
  endcase
  else if(row==4) case(col)
   0:ch=18;2:ch={2'b0,O_count[10:8]};3:ch={1'b0,O_count[7:4]};4:ch={1'b0,O_count[3:0]};
   6:ch=19;8:ch={4'b0,O_valid};default:ch=31;
  endcase
  else if(row==5) case(col)
   0:ch=13;2:ch={2'b0,O_dark[10:8]};3:ch={1'b0,O_dark[7:4]};4:ch={1'b0,O_dark[3:0]};
   6:ch=20;8:ch={2'b0,O_high[10:8]};9:ch={1'b0,O_high[7:4]};10:ch={1'b0,O_high[3:0]};default:ch=31;
  endcase
 end
 wire [34:0] bits=glyph(ch);
 wire ink=tx[3:1]<5&&ty[3:1]<7&&bits[34-(ty[3:1]*5+tx[3:1])];
 wire patches=px>=12'd32&&px<12'd128&&py>=12'd176&&py<12'd208;
 wire [7:0] patch_value=(px<12'd56)?8'd0:(px<12'd80)?8'd16:(px<12'd104)?8'd64:8'd255;
 always @(posedge I_clk) begin
  if(!I_rst_n) begin
   vs_d<=0;de_d<=0;line_seen<=0;frame_seen<=0;bad<=0;x<=0;y<=0;
   count<=0;dark<=0;high<=0;sum_r<=0;sum_g<=0;sum_b<=0;
   min_rgb<=24'hffffff;max_rgb<=0;
   O_valid<=0;O_count<=0;O_dark<=0;O_high<=0;O_mean<=0;O_min<=0;O_max<=0;
   O_video_vsync<=0;O_video_hsync<=0;O_video_de<=0;O_video_data<=0;
  end else begin
   vs_d<=I_video_vsync;de_d<=I_video_de;
   O_video_vsync<=I_video_vsync;O_video_hsync<=I_video_hsync;O_video_de<=I_video_de;
   O_video_data<=!I_video_de?24'd0:panel?(ink?24'hffffff:24'd0):
                  patches?{3{patch_value}}:I_video_data;
   if(frame_start) begin
    O_valid<=frame_seen&&!bad&&(count==11'd1024);
    O_count<=count;O_dark<=dark;O_high<=high;
    if(frame_seen&&!bad&&count==11'd1024) begin
     O_mean<={sum_r[17:10],sum_g[17:10],sum_b[17:10]};
     O_min<=min_rgb;O_max<=max_rgb;
    end else begin O_mean<=0;O_min<=0;O_max<=0;end
    frame_seen<=1;line_seen<=0;x<=0;y<=0;bad<=0;
    count<=0;dark<=0;high<=0;sum_r<=0;sum_g<=0;sum_b<=0;
    min_rgb<=24'hffffff;max_rgb<=0;
   end else if(I_video_de) begin
    x<=px+12'd1;y<=py;line_seen<=1;
    if(sample) begin
     if(count<11'd1024) begin
      count<=count+11'd1;sum_r<=sum_r+{10'd0,r};sum_g<=sum_g+{10'd0,g};sum_b<=sum_b+{10'd0,b};
      if(luma<=8'd15)dark<=dark+11'd1;
      if(r>=8'd250||g>=8'd250||b>=8'd250)high<=high+11'd1;
      if(r<min_rgb[23:16])min_rgb[23:16]<=r;if(g<min_rgb[15:8])min_rgb[15:8]<=g;if(b<min_rgb[7:0])min_rgb[7:0]<=b;
      if(r>max_rgb[23:16])max_rgb[23:16]<=r;if(g>max_rgb[15:8])max_rgb[15:8]<=g;if(b>max_rgb[7:0])max_rgb[7:0]<=b;
     end else bad<=1;
    end
   end
  end
 end
endmodule
