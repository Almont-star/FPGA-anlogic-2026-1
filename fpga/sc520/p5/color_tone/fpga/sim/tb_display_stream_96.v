`timescale 1ns/1ps
// Independent per-beat scoreboard across three pipeline registers. Exercises
// adjacent SOFs, bubbles, mid-frame requests, all styles and original red masks.
module tb_display_stream_96;
 reg clk=0,rst=0,user=0,last=0,valid=0,en=0;reg[1:0]mode=0;reg[2:0]style=0;reg[95:0]data=0;
 wire[95:0]out;wire ou,ol,ov;integer k,l;
 reg[95:0]q0=0,q1=0,expect_data;reg[2:0]f0=0,f1=0;
 reg[1:0]am=0;reg[2:0]as=0;reg ae=0;
 xt_video_pipeline_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(4))dut(.I_clk(clk),.I_rst_n(rst),.I_mode(mode),.I_style(style),.I_preset(2'd1),.I_enhance(en),.I_tdata(data),.I_tlast(last),.I_tuser(user),.I_tvalid(valid),.O_tdata(out),.O_tlast(ol),.O_tuser(ou),.O_tvalid(ov));
 always#5 clk=~clk;
 function[7:0]contrast;input[7:0]v;integer n;begin n=v+v/4-32;contrast=(n<0)?0:(n>255)?255:n;end endfunction
 function[7:0]poster;input[7:0]v;reg[1:0]q;begin q=v[7]?3:v[6:5];poster={4{q}};end endfunction
 function[23:0]pixel;input[23:0]p;reg[23:0]e;integer y;reg red;begin
  red=(p[23:16]>=150)&&(p[23:16]>=p[15:8]+60)&&(p[23:16]>=p[7:0]+60);
  e=ae?{contrast(p[23:16]),contrast(p[15:8]),contrast(p[7:0])}:p;
  y=e[23:16]/4+e[15:8]/2+e[7:0]/4;
  if(am==3)pixel=red?24'h20ff20:{3{8'(y)}};
  else if(am==1||as==1)pixel={3{8'(y)}};
  else case(as)
   2:pixel=(y>=72)?24'hffffff:0;
   3:pixel={poster(e[23:16]),poster(e[15:8]),poster(e[7:0])};
   4:case((y>=128)?7:(y/16))0:pixel=24'h000080;1:pixel=24'h0000ff;2:pixel=24'h00ffff;3:pixel=24'h00ff00;
    4:pixel=24'h80ff00;5:pixel=24'hffff00;6:pixel=24'hff8000;7:pixel=24'hff0000;endcase
   5:pixel=(y>=72)?24'hffe0a0:24'h192040;
   default:pixel=e;
  endcase
 end endfunction
 task beat;input[1:0]m;input[2:0]s;input enhance,u,v,ln;input[95:0]p;
 begin
  @(negedge clk);mode=m;style=s;en=enhance;user=u;valid=v;last=ln;data=p;
  if(u)begin am=m;as=s;ae=enhance;end
  for(l=0;l<4;l=l+1)expect_data[l*24+:24]=pixel(p[l*24+:24]);
  @(posedge clk);#1;
  if({ou,ov,ol}!==f1)$fatal(1,"stream flag alignment wrong");
  if(ov&&out!==q1)$fatal(1,"stream pixel mismatch: got=%h expected=%h",out,q1);
  q1=q0;f1=f0;q0=expect_data;f0={u,v,ln};
 end endtask
 initial begin
  repeat(2)@(negedge clk);rst=1;
  beat(0,0,0,1,1,0,{24'h123456,24'hfedcba,24'h950000,24'h960000});
  beat(0,1,0,1,1,1,{4{24'hff0000}});
  for(k=0;k<6;k=k+1)begin
   beat(0,k,k[0],1,0,0,0);
   beat(0,5,!k[0],0,1,0,{24'h123456,24'hfedcba,24'h950000,24'h960000});
   beat(0,0,!k[0],0,0,0,0);
   beat(0,0,!k[0],0,1,1,{24'hffffff,24'h000000,24'h008000,24'hff8000});
  end
  beat(3,0,1,1,1,0,{24'h950000,24'h960000,24'h00ff00,24'hffffff});
  beat(0,0,0,0,1,1,{24'hff0000,24'h00ff00,24'h0000ff,24'h123456});
  beat(1,0,0,1,1,0,{4{24'hff0000}});
  repeat(3)beat(0,0,0,0,0,0,0);
  $display("tb_display_stream_96 PASS");$finish;
 end
endmodule
