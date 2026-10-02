`timescale 1ns/1ps
module tb_style_map_96;
 reg[95:0]rgb=0,gray=0;reg[2:0]style=0;wire[95:0]out;
 integer s,y,l;reg[23:0]p;reg[7:0]v;reg[23:0]expected;
 style_map_96 dut(.I_tdata(rgb),.I_gray(gray),.I_style(style),.O_tdata(out));
 function[23:0]palette;input[7:0]x;begin
  case(x/32)0:palette=24'h000080;1:palette=24'h0000ff;2:palette=24'h00ffff;3:palette=24'h00ff00;
   4:palette=24'h80ff00;5:palette=24'hffff00;6:palette=24'hff8000;7:palette=24'hff0000;endcase
 end endfunction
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
     1:expected={v,v,v};2:expected=(v>=128)?24'hffffff:0;
     3:expected={8'((p[23:16]/64)*85),8'((p[15:8]/64)*85),8'((p[7:0]/64)*85)};
     4:expected=palette(v);5:expected=(v>=128)?24'hffe0a0:24'h192040;
     default:expected=p;
    endcase
    if(out[l*24+:24]!==expected)$fatal(1,"style %d y=%d lane=%d wrong",s,y,l);
   end
  end
  $display("tb_style_map_96 PASS");$finish;
 end
endmodule
