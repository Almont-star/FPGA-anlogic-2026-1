// HDMI-only status overlay, one pixel latency. No writes to image/AI streams.
// Decimal formatting uses one shared 32-cycle double-dabble converter in blanking.
module xt_ext_hud(
 input wire I_clk,I_rst_n,I_vsync,I_hsync,I_de,input wire[23:0] I_data,
 input wire[1:0] I_hud_mode,I_mode,input wire[2:0] I_style,I_ae_status,
 input wire[7:0] I_mean,input wire[15:0] I_exp,I_gain,
 input wire I_latency_valid,input wire[31:0] I_latency_us,I_min_us,I_max_us,
 output reg O_vsync,O_hsync,O_de,output reg[23:0] O_data);
 reg vs_d,de_d,line_seen;reg[11:0] x,y;
 wire[11:0] px=I_de&&!de_d?12'd0:x;
 wire[11:0] py=I_de&&!de_d?(line_seen?y+1'b1:12'd0):y;
 reg[1:0] hud,mode;reg[2:0] style,ae;reg latency_valid;
 reg[31:0] samples[0:5];reg[39:0] digits[0:5];
 reg formatting;reg[2:0] field;reg[5:0] bits_left;
 reg[31:0] binary;reg[39:0] bcd;
 reg[39:0] adjusted;integer j;
 always @*begin
  adjusted=bcd;
  for(j=0;j<10;j=j+1)if(bcd[j*4+:4]>=5)adjusted[j*4+:4]=bcd[j*4+:4]+4'd3;
 end
 wire[39:0] shifted={adjusted[38:0],binary[31]};
 integer k;
 always @(posedge I_clk)begin
  if(!I_rst_n)begin
   vs_d<=0;de_d<=0;line_seen<=0;x<=0;y<=0;hud<=0;mode<=0;style<=0;ae<=4;latency_valid<=0;
   formatting<=0;field<=0;bits_left<=0;binary<=0;bcd<=0;
   for(k=0;k<6;k=k+1)begin samples[k]<=0;digits[k]<=0;end
  end else begin
   vs_d<=I_vsync;de_d<=I_de;
   if(I_vsync&&!vs_d)begin
    x<=0;y<=0;line_seen<=0;hud<=I_hud_mode;mode<=I_mode;style<=I_style;ae<=I_ae_status;latency_valid<=I_latency_valid;
    samples[0]<=I_latency_us;samples[1]<=I_min_us;samples[2]<=I_max_us;
    samples[3]<={24'b0,I_mean};samples[4]<={16'b0,I_exp};samples[5]<={16'b0,I_gain};
    binary<=I_latency_us;bcd<=0;field<=0;bits_left<=32;formatting<=1;
   end else begin
    if(I_de&&!de_d)begin x<=1;y<=py;line_seen<=1;end
    else if(I_de)x<=x+1'b1;
    if(formatting)begin
     binary<={binary[30:0],1'b0};bcd<=shifted;
     if(bits_left==1)begin
      digits[field]<=shifted;
      if(field==5)formatting<=0;
      else begin field<=field+1'b1;binary<=samples[field+1'b1];bcd<=0;bits_left<=32;end
     end else bits_left<=bits_left-1'b1;
    end
   end
  end
 end
 function[7:0] digit;input[3:0] n;begin digit=8'd48+{4'b0,n};end endfunction
 function[7:0] string_char;input[127:0] text;input[3:0] pos;begin string_char=text[(15-pos)*8+:8];end endfunction
 reg[7:0] ch;reg[6:0] col;reg[1:0] row;reg[39:0] num;
 // 56 characters at x=176 avoids the unchanged 160x160 Anlogic logo.
 wire panel=I_de&&hud!=2&&px>=176&&px<1072&&py>=16&&py<(hud==1?64:32);
 always @*begin
  col=(px-176)>>4;row=(py-16)>>4;ch=" ";num=0;
  if(row==0)begin
   case(col)
    0:ch="M";1:ch=digit({2'b0,mode});
    3,4,5,6:case(mode)
     0:ch=string_char("RAW             ",col-3);
     1:ch=string_char("GRAY            ",col-3);
     2:ch=string_char("EDGE            ",col-3);
     3:ch=string_char("FILL            ",col-3);
    endcase
    8:ch="S";9:ch=digit({1'b0,style});
    12:ch="A";13:ch="E";14:ch=":";
    15,16,17,18,19:case(ae)
     0:ch=string_char("FIXED           ",col-15);
     1:ch=string_char("ADJ             ",col-15);
     2:ch=string_char("HOLD            ",col-15);
     3:ch=string_char("LIMIT           ",col-15);
     4:ch=string_char("WAIT            ",col-15);
     default:ch=string_char("FAULT           ",col-15);
    endcase
    22:ch="L";23:ch="A";24:ch="T";25:ch=":";
    26:ch=latency_valid?digit(digits[0][23:20]):"-";
    27:ch=latency_valid?digit(digits[0][19:16]):"-";
    28:ch=latency_valid?digit(digits[0][15:12]):"-";
    29:ch=".";30:ch=latency_valid?digit(digits[0][11:8]):"-";
    32:ch="M";33:ch="S";
    36,37,38,39:ch=string_char("LAST            ",col-36);
    default:ch=" ";
   endcase
  end else if(row==1)begin
   case(col)
    0:ch="Y";1:ch=":";2:ch=digit(digits[3][11:8]);3:ch=digit(digits[3][7:4]);4:ch=digit(digits[3][3:0]);
    7:ch="E";8:ch="X";9:ch="P";10:ch=":";
    11:ch=digit(digits[4][15:12]);12:ch=digit(digits[4][11:8]);13:ch=digit(digits[4][7:4]);14:ch=digit(digits[4][3:0]);
    17:ch="G";18:ch="A";19:ch="I";20:ch="N";21:ch=":";
    22:ch=digit(digits[5][11:8]);23:ch=digit(digits[5][7:4]);24:ch=digit(digits[5][3:0]);
    28,29,30,31,32:ch=string_char("INDEX           ",col-28);
    default:ch=" ";
   endcase
  end else if(row==2)begin
   num=col<16?digits[1]:digits[2];
   case(col)
    0:ch="M";1:ch="I";2:ch="N";3:ch=":";
    4,20:ch=latency_valid?digit(num[23:20]):"-";
    5,21:ch=latency_valid?digit(num[19:16]):"-";
    6,22:ch=latency_valid?digit(num[15:12]):"-";
    7,23:ch=".";8,24:ch=latency_valid?digit(num[11:8]):"-";
    10,26:ch="M";11,27:ch="S";
    16:ch="M";17:ch="A";18:ch="X";19:ch=":";
    default:ch=" ";
   endcase
  end
 end
 function[7:0] glyph;input[7:0] c;input[2:0] r;reg[55:0] bitmap;begin
  case(c)
   8'd48:bitmap=56'h38444c54644438;
   8'd49:bitmap=56'h10301010101038;
   8'd50:bitmap=56'h3844040810207c;
   8'd51:bitmap=56'h78040438040478;
   8'd52:bitmap=56'h081828487c0808;
   8'd53:bitmap=56'h7c404078040478;
   8'd54:bitmap=56'h38404078444438;
   8'd55:bitmap=56'h7c040810202020;
   8'd56:bitmap=56'h38444438444438;
   8'd57:bitmap=56'h3844443c040438;
   8'd65:bitmap=56'h3844447c444444;
   8'd66:bitmap=56'h78444478444478;
   8'd68:bitmap=56'h78444444444478;
   8'd69:bitmap=56'h7c40407840407c;
   8'd70:bitmap=56'h7c404078404040;
   8'd71:bitmap=56'h3844405c444438;
   8'd72:bitmap=56'h4444447c444444;
   8'd73:bitmap=56'h38101010101038;
   8'd76:bitmap=56'h4040404040407c;
   8'd77:bitmap=56'h446c5454444444;
   8'd78:bitmap=56'h4464544c444444;
   8'd79:bitmap=56'h38444444444438;
   8'd80:bitmap=56'h78444478404040;
   8'd82:bitmap=56'h78444478504844;
   8'd83:bitmap=56'h3c404038040478;
   8'd84:bitmap=56'h7c101010101010;
   8'd85:bitmap=56'h44444444444438;
   8'd86:bitmap=56'h44444444442810;
   8'd87:bitmap=56'h44444454545428;
   8'd88:bitmap=56'h44442810284444;
   8'd89:bitmap=56'h44442810101010;
   8'd58:bitmap=56'h00101000101000;
   8'd46:bitmap=56'h00000000001010;
   8'd45:bitmap=56'h0000007c000000;
   8'd47:bitmap=56'h04080810202040;
   default:bitmap=0;
  endcase
  glyph=r<7?bitmap[(6-r)*8+:8]:8'b0;
 end endfunction
 wire[7:0] ink=glyph(ch,(py-16)>>1);
 wire on_pixel=ink[7-((px-176)>>1&7)];
 always @(posedge I_clk)begin
  if(!I_rst_n)begin O_vsync<=0;O_hsync<=0;O_de<=0;O_data<=0;end
  else begin O_vsync<=I_vsync;O_hsync<=I_hsync;O_de<=I_de;
   O_data<=!I_de?24'b0:panel?(on_pixel?24'hfff200:24'h102030):I_data;
  end
 end
endmodule
