`timescale 1ns/1ps
// Actual wrapper OSD wiring, controlled stats/output boundary; no forced coords.
module tb_chroma_stats_hud;
 parameter integer VERSION=21;
 reg clk=0,rst=0,vs=0,hs=0,de=0;
 reg [23:0] pixel=24'h507090;
 reg [19:0] e=0,a=0,d=0,l=0,c=0,r=0;
 reg [119:0] expected_stats=0;
 wire refvs,refhs,refde;wire [23:0] refdata;
 integer frame,y,x,ticks=0,checks=0,glyph_checks=0,outside_checks=0;
 integer qx[0:1],qy[0:1];reg qvalid[0:1];
 reg [4:0] character;reg [19:0] word;
 reg [63:0] bitmap;
 reg [23:0] wanted;
 integer col,digit,row,bitcol;
 always #7 clk=~clk;
 design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(4'hf),.I_sw1(1'b1),.I_sw4(1'b1));
 xt_osd_overlay #(.CHROMA_STATS(0)) reference_osd(
  .I_clk(clk),.I_rst_n(rst),.I_video_vsync(dut.S_diag_vsync),.I_video_hsync(dut.S_diag_hsync),
  .I_video_de(dut.S_diag_de),.I_video_data(dut.S_diag_data),
  .I_style(dut.S_detail_meta[76:74]),.I_enhance(dut.S_detail_meta[73]),.I_key_bank(dut.S_detail_meta[72]),
  .I_mode(dut.S_detail_meta[67:66]),.I_preset(dut.S_detail_meta[65:64]),.I_armed(dut.S_detail_meta[71]),
  .I_detected(dut.S_detail_meta[70]),.I_motion(dut.S_detail_meta[69]),.I_alarm(dut.S_detail_meta[68]),
  .I_alarm_count(dut.S_detail_meta[63:48]),.I_min_x(dut.S_detail_meta[47:36]),.I_max_x(dut.S_detail_meta[35:24]),
  .I_min_y(dut.S_detail_meta[23:12]),.I_max_y(dut.S_detail_meta[11:0]),.I_chroma_stats(120'b0),
  .O_video_vsync(refvs),.O_video_hsync(refhs),.O_video_de(refde),.O_video_data(refdata));
 function [63:0] glyph;
 input integer ch;
 begin case(ch)
  0:glyph=64'h3c666e7666663c00;1:glyph=64'h1838181818187e00;
  2:glyph=64'h3c66061c30607e00;3:glyph=64'h3c66061c06663c00;
  4:glyph=64'h0c1c3c6c7e0c0c00;5:glyph=64'h7e607c0606663c00;
  6:glyph=64'h1c30607c66663c00;7:glyph=64'h7e66060c18181800;
  8:glyph=64'h3c66663c66663c00;9:glyph=64'h3c66663e060c3800;
  10:glyph=64'h183c66667e666600;11:glyph=64'h7c66667c66667c00;
  12:glyph=64'h3c66606060663c00;
  13:glyph=64'h786c6666666c7800;14:glyph=64'h7e60607c60607e00;
  15:glyph=64'h7e60607c60606000;20:glyph=64'h6060606060607e00;
  22:glyph=64'h7c66667c786c6600;default:glyph=0;
 endcase end
 endfunction
 task tick;
  begin
   @(posedge clk);#1;
   if({dut.S_xt_hdmi_vsync,dut.S_xt_hdmi_hsync,dut.S_xt_hdmi_de}!=={refvs,refhs,refde})
    $fatal(1,"HUD changed synchronous route");
   // Two downstream registers: sample edge k is displayed at edge k+1.
   if(qvalid[0] && qx[0]>=800 && qx[0]<968 &&
      ((qy[0]>=28 && qy[0]<36)||(qy[0]>=40 && qy[0]<48)))begin
    col=(qx[0]-800)/8;digit=col%7;
    case(col/7)
     0:begin word=(qy[0]<40)?expected_stats[119:100]:expected_stats[59:40];character=(qy[0]<40)?14:20;end
     1:begin word=(qy[0]<40)?expected_stats[99:80]:expected_stats[39:20];character=(qy[0]<40)?10:12;end
     2:begin word=(qy[0]<40)?expected_stats[79:60]:expected_stats[19:0];character=(qy[0]<40)?13:22;end
    endcase
    if(digit>=1 && digit<=5)character=(word>>((5-digit)*4))&15;
    if(digit==6)character=31;
    row=(qy[0]<40)?qy[0]-28:qy[0]-40;bitcol=(qx[0]-800)%8;
    bitmap=glyph(character);wanted=bitmap[63-row*8-bitcol]?24'hfff200:0;
    if(dut.S_xt_hdmi_data!==wanted)$fatal(1,"stats HUD glyph mismatch x%0d y%0d char%0d got%h want%h",qx[0],qy[0],character,dut.S_xt_hdmi_data,wanted);
    glyph_checks=glyph_checks+1;
   end else if(qvalid[0] && qx[0]>=1000 && qx[0]<1024 && qy[0]>=28 && qy[0]<36)begin
    col=(qx[0]-1000)/8;character=col==0?15:col==1?(VERSION>>4)&15:VERSION&15;
    row=qy[0]-28;bitcol=(qx[0]-1000)%8;bitmap=glyph(character);
    wanted=bitmap[63-row*8-bitcol]?24'hfff200:0;
    if(dut.S_xt_hdmi_data!==wanted)$fatal(1,"version glyph mismatch version%h x%0d y%0d",VERSION,qx[0],qy[0]);
    glyph_checks=glyph_checks+1;
   end else begin
    if(dut.S_xt_hdmi_data!==refdata)$fatal(1,"outside stats panel modified video x%0d y%0d",qx[0],qy[0]);
    outside_checks=outside_checks+1;
   end
   qx[1]=qx[0];qy[1]=qy[0];qvalid[1]=qvalid[0];
   qx[0]=x;qy[0]=y;qvalid[0]=de;
   checks=checks+1;
   @(negedge clk);
  end
 endtask
 initial begin
  qvalid[0]=0;qvalid[1]=0;qx[0]=0;qx[1]=0;qy[0]=0;qy[1]=0;
  force dut.S_hdmi_pixel_clk=clk;force dut.S_csi_rx_clk=clk;force dut.S_pll_lock=rst;
  force dut.S_detail_vsync=vs;force dut.S_detail_hsync=hs;force dut.S_detail_de=de;force dut.S_detail_data=pixel;
  force dut.S_chroma_e=e;force dut.S_chroma_a=a;force dut.S_chroma_d=d;
  force dut.S_chroma_l=l;force dut.S_chroma_c=c;force dut.S_chroma_r=r;
  force dut.S_detail_meta=77'h1000000000000000000;
  repeat(4)@(negedge clk);rst=1;
  for(frame=0;frame<2;frame=frame+1)begin
   e=20'habcde;a=20'h12345;d=20'h06789;l=20'h23456;c=20'h34567;r=20'h267dc;
   if(frame==1)begin e=20'hfffff;a=20'h5a5a5;d=20'h13579;l=20'h00001;c=20'h44444;r=20'h61615;end
   expected_stats={e,a,d,l,c,r};
   x=0;y=0;vs=1;de=0;repeat(4)tick();vs=0;repeat(4)tick();
   if(dut.u_xt_osd_overlay.S_chroma_stats!==expected_stats)$fatal(1,"HUD snapshot field ordering/wiring wrong");
   for(y=0;y<48;y=y+1)begin
    for(x=0;x<1280;x=x+1)begin
     de=1;hs=0;
     if(y==25 && x==500)begin e=0;a=0;d=0;l=0;c=0;r=0;end
     tick();
     if(dut.u_xt_osd_overlay.S_chroma_stats!==expected_stats)$fatal(1,"stats changed mid-frame");
    end
    de=0;repeat(370)tick();
   end
   de=0;repeat(5)tick();
  end
  rst=0;repeat(3)tick();
  if(dut.u_xt_osd_overlay.S_chroma_stats!==0)$fatal(1,"HUD reset snapshot retained");
  if(glyph_checks!=5760)$fatal(1,"HUD glyph coverage incomplete got%0d",glyph_checks);
  $display("CHROMA_STATS_HUD_PASS version=%h checks=%0d glyphs=%0d outside=%0d",VERSION,checks,glyph_checks,outside_checks);$finish;
 end
 initial begin #4000000;$fatal(1,"HUD timeout");end
endmodule
