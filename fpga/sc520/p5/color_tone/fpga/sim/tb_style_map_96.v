`timescale 1ns/1ps
module tb_style_map_96;
 reg[95:0]rgb=0,gray=0;reg[2:0]style=0;wire[95:0]out;
 integer s,y,l;reg[23:0]p;reg[7:0]v;reg[23:0]expected;
 style_map_96 dut(.I_tdata(rgb),.I_gray(gray),.I_style(style),.O_tdata(out));
 function[23:0]palette;input[7:0]x;reg[2:0]idx;begin
  idx=x[7]?7:x[6:4];
  case(idx)0:palette=24'h000080;1:palette=24'h0000ff;2:palette=24'h00ffff;3:palette=24'h00ff00;
   4:palette=24'h80ff00;5:palette=24'hffff00;6:palette=24'hff8000;7:palette=24'hff0000;endcase
 end endfunction
 function[7:0]poster;input[7:0]x;reg[1:0]q;begin q=x[7]?3:x[6:5];poster={4{q}};end endfunction
 initial begin
  for(s=0;s<8;s=s+1)for(y=0;y<256;y=y+1)begin
   style=s;
   for(l=0;l<4;l=l+1)begin
    rgb[l*24+:24]={8'(y),8'(255-y),8'((y+l*37)%256)};
    gray[l*24+:24]={3{8'((y+l*17)%256)}};
   end
   #1;
   for(l=0;l<4;l=l+1)begin
    p=rgb[l*24+:24];v=gray[l*24+:8];
    case(s)
     1:expected={v,v,v};2:expected=(v>=72)?24'hffffff:0;
     3:expected={poster(p[23:16]),poster(p[15:8]),poster(p[7:0])};
     4:expected=palette(v);5:expected=(v>=72)?24'hffe0a0:24'h192040;
     default:expected=p;
    endcase
    if(out[l*24+:24]!==expected)$fatal(1,"style %d y=%d lane=%d wrong",s,y,l);
   end
  end
  // Hardware-oriented low-dynamic-range checks. These prevent a regression
  // to mappings where only a white lamp/paper patch remains visible.
  rgb={24'h606040,24'h504030,24'h403020,24'h201810};
  gray={24'h606060,24'h505050,24'h404040,24'h202020};
  style=2;#1;
  if(out!=={24'hffffff,24'hffffff,24'h000000,24'h000000})
   $fatal(1,"low-range binary did not split the scene: %h",out);
  style=3;#1;
  if(out[95:72]===24'h000000||out[71:48]===24'h000000)
   $fatal(1,"low-range poster collapsed useful midtones: %h",out);
  style=4;#1;
  if(out[95:72]===out[71:48]||out[71:48]===out[47:24]||out[47:24]===out[23:0])
   $fatal(1,"low-range pseudo palette did not separate luminance bands: %h",out);
  style=5;#1;
  if(out!=={24'hffe0a0,24'hffe0a0,24'h192040,24'h192040})
   $fatal(1,"low-range duotone did not split the scene: %h",out);
  $display("tb_style_map_96 PASS");$finish;
 end
endmodule
