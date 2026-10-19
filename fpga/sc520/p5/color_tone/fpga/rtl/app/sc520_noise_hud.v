// Fixed diagnostic ROI overlay. M/D/X are hex mean, mean absolute frame
// difference (floor), and maximum absolute frame difference. No video feedback.
module sc520_noise_hud(
 input wire I_clk,I_rst_n,I_vs,I_hs,I_de,
 input wire [23:0] I_rgb,
 input wire [799:0] I_stats,
 input wire I_stats_valid,
 output reg O_vs,O_hs,O_de,
 output reg [23:0] O_rgb
);
 reg vs_d,de_d,line_seen;
 reg [11:0] x,y;
 reg [799:0] snapshot;
 reg snapshot_valid;
 wire [11:0] px=I_de&&!de_d ? 12'd0:x;
 wire [11:0] py=I_de&&!de_d ? (line_seen ? y+1'b1:12'd0):y;
 wire panel=I_de && px>=16 && px<656 && py>=384 && py<704;
 wire [11:0] lx=px-16,ly=py-384;
 wire [5:0] column=lx[9:4];
 wire [4:0] row=ly[8:4];
 wire [2:0] stage=row[4:2];
 wire [1:0] field=row[1:0];
 wire [5:0] value_column=column-6'd3;
 reg [159:0] selected;
 reg [7:0] character;
 reg [9:0] number;
 reg [3:0] digit;
 function [7:0] hexchar;
 input [3:0] n;
 begin hexchar=n<10 ? 8'h30+n:8'h41+n-10;end
 endfunction
    function [63:0] glyph;
        input [7:0] c;
        begin case(c)
            "0":glyph=64'h3c666e7666663c00; "1":glyph=64'h1838181818187e00;
            "2":glyph=64'h3c66061c30607e00; "3":glyph=64'h3c66061c06663c00;
            "4":glyph=64'h0c1c3c6c7e0c0c00; "5":glyph=64'h7e607c0606663c00;
            "6":glyph=64'h1c30607c66663c00; "7":glyph=64'h7e66060c18181800;
            "8":glyph=64'h3c66663c66663c00; "9":glyph=64'h3c66663e060c3800;
            "A":glyph=64'h183c66667e666600; "B":glyph=64'h7c66667c66667c00;
            "C":glyph=64'h3c66606060663c00; "D":glyph=64'h786c6666666c7800;
            "E":glyph=64'h7e60607c60607e00; "F":glyph=64'h7e60607c60606000;
            "M":glyph=64'h63777f6b63636300; "X":glyph=64'h66663c183c666600;
            "H":glyph=64'h6666667e66666600; "I":glyph=64'h7e18181818187e00;
            "L":glyph=64'h6060606060607e00; "N":glyph=64'h66767e7e6e666600;
            "P":glyph=64'h7c66667c60606000; "R":glyph=64'h7c66667c786c6600;
            "S":glyph=64'h3c66603c06663c00; "V":glyph=64'h66666666663c1800;
            "T":glyph=64'h7e18181818181800;
            "W":glyph=64'h6363636b7f776300; "Z":glyph=64'h7e060c1830607e00;
            "=":glyph=64'h00007e007e000000; default:glyph=0;
        endcase end
    endfunction

 always @* begin
   selected=0;
   case(stage)
    0:selected=snapshot[0+:160];1:selected=snapshot[160+:160];
    2:selected=snapshot[320+:160];3:selected=snapshot[480+:160];
    4:selected=snapshot[640+:160];default:selected=0;
   endcase
   character=" ";number=0;digit=0;
   if(field==0) begin
     case(column)
      0:character=stage<3 ? "R":"C";
      1:character=hexchar(stage<3 ? stage:stage-3);
      3:character="V";4:character=hexchar({3'd0,selected[136]&&snapshot_valid});
      6:character="N";
      7:character=hexchar({2'd0,selected[146:145]});
      8:character=hexchar(selected[144:141]);
      9:character=hexchar(selected[140:137]);
      11:character="F";
      12:character=hexchar(selected[135:132]);
      13:character=hexchar(selected[131:128]);
      14:character=hexchar(selected[127:124]);
      15:character=hexchar(selected[123:120]);
      17:character="E";
      18:character=hexchar({3'd0,selected[151]});
      19:character=hexchar(selected[150:147]);
      default:character=" ";
     endcase
   end else begin
     if(column==0) character=field==1 ? "M":field==2 ? "D":"X";
     else if(column==1) character="=";
     else if(column>=3 && column<19 && value_column[1:0]!=3) begin
       case({value_column[3:2],field})
         4'h1:number=selected[0+:10];  4'h2:number=selected[10+:10]; 4'h3:number=selected[20+:10];
         4'h5:number=selected[30+:10]; 4'h6:number=selected[40+:10]; 4'h7:number=selected[50+:10];
         4'h9:number=selected[60+:10]; 4'ha:number=selected[70+:10]; 4'hb:number=selected[80+:10];
         4'hd:number=selected[90+:10]; 4'he:number=selected[100+:10];4'hf:number=selected[110+:10];
         default:number=0;
       endcase
       case(value_column[1:0])
         0:digit={2'd0,number[9:8]};
         1:digit=number[7:4];
         2:digit=number[3:0];
         default:digit=0;
       endcase
       character=hexchar(digit);
     end
   end
 end
 wire [63:0] bitmap=glyph(character);
 wire ink=bitmap[63-{ly[3:1],lx[3:1]}];
 wire roi_center=I_de && px>=624 && px<656 && py>=352 && py<368 &&
                 (px==624||px==655||py==352||py==367);
 wire roi_edge=I_de && px>=1216 && px<1248 && py>=352 && py<368 &&
                 (px==1216||px==1247||py==352||py==367);
 always @(posedge I_clk) begin
   if(!I_rst_n) begin
     vs_d<=0;de_d<=0;line_seen<=0;x<=0;y<=0;snapshot<=0;snapshot_valid<=0;
     O_vs<=0;O_hs<=0;O_de<=0;O_rgb<=0;
   end else begin
     vs_d<=I_vs;de_d<=I_de;
     if(I_vs&&!vs_d) begin
       x<=0;y<=0;line_seen<=0;snapshot<=I_stats;snapshot_valid<=I_stats_valid;
     end else if(I_de&&!de_d) begin x<=1;y<=py;line_seen<=1;end
     else if(I_de) x<=x+1'b1;
     O_vs<=I_vs;O_hs<=I_hs;O_de<=I_de;
     O_rgb<=!I_de ? 24'd0:panel ? (ink ? 24'hffff00:24'h101820):
             roi_center ? 24'h00ffff:roi_edge ? 24'hff8000:I_rgb;
   end
 end
endmodule
