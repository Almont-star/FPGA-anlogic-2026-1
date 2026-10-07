`timescale 1ns/1ps
// Actual wrapper/core/diagnostic/OSD; ideal clocks and AWB/mixer boundary inputs.
// Vendor PHY/DDR blocks are intentionally unelaborated, not silicon models.
module tb_wrapper_chroma_stats;
 parameter integer STRENGTH=1,ROBUST_GATE=0;
 localparam integer W=32,H=8,HT=1650,L=1658,FINAL_L=1660,Q=1661;
 reg clk=0,hclk=0,rst=0,sw1=1,sw4=1;
 reg [3:0] keys=15;
 reg raw_user=0,raw_valid=0,user=0,valid=0,last=0;
 reg [95:0] rgb=0;
 reg vs=0,hs=0,de=0;
 reg [23:0] pixel=0,expected_pixel=0;
 reg [76:0] metadata=0;
 reg [1:0] expected_mode=0;
 reg [2:0] expected_style=0;
 reg [23:0] image[0:W*H-1];
 reg [2:0] syncq[0:Q-1];
 reg [23:0] dataq[0:Q-1];
 reg [1:0] modeq[0:Q-1];
 reg [2:0] styleq[0:Q-1];
 integer ticks=0,checks=0,active_checks=0,changed=0,alternate=0;
 integer release_age=0,release_checks=0;
 integer stats_checks=0,stats_snapshots=0,hud_latches=0;
 reg [119:0] previous_stats=0,previous_hud=0,stats_at_edge=0;
 reg stats_publish_edge=0,hud_latch_edge=0;
 integer qi,ci,fi,i,r,c,f,line,pos,old_mode,old_style;
 wire [3:0] led;wire buzz;
 always #5 clk=~clk;
 always #7 hclk=~hclk;
 design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(keys),
   .I_sw1(sw1),.I_sw4(sw4),.O_led(led),.O_buzzer_n(buzz));
 defparam dut.u_key_control.DEBOUNCE_CYCLES=2;
 defparam dut.u_key_control.COUNT_WIDTH=2;
 defparam dut.u_switch_control.DEBOUNCE_CYCLES=2;
 defparam dut.u_switch_control.COUNT_WIDTH=2;
 defparam dut.u_xt_chroma_denoise.IMG_WIDTH=W;
 defparam dut.u_xt_chroma_denoise.IMG_HEIGHT=H;
 defparam dut.u_xt_chroma_denoise.H_TOTAL=HT;
 defparam dut.u_xt_chroma_denoise.STRENGTH=STRENGTH;
 defparam dut.u_xt_chroma_denoise.ROBUST_GATE=ROBUST_GATE;
 defparam dut.u_xt_chroma_denoise.PROTECT_MIXER_OSD=0;
 always @(posedge clk) if(dut.S_alternate_key_press)alternate=alternate+1;

 // Public-count wiring and frame-snapshot checks supplement the independent
 // scalar video oracle. Exact counter classification is covered separately.
 always @(posedge hclk)begin
  stats_at_edge={dut.S_chroma_e,dut.S_chroma_a,dut.S_chroma_d,dut.S_chroma_l,dut.S_chroma_c,dut.S_chroma_r};
  stats_publish_edge=dut.u_xt_chroma_denoise.raw_pipe[5][26] && !dut.u_xt_chroma_denoise.stat_vs_d;
  hud_latch_edge=dut.u_xt_osd_overlay.S_vs && !dut.u_xt_osd_overlay.S_vs_d;
  #2;
  if(!rst)begin previous_stats=0;previous_hud=0;end
  else begin
   if(dut.u_xt_osd_overlay.I_chroma_stats!=={dut.S_chroma_e,dut.S_chroma_a,dut.S_chroma_d,dut.S_chroma_l,dut.S_chroma_c,dut.S_chroma_r})
    $fatal(1,"public count concatenation/wrapper wiring changed");
   if(dut.S_chroma_e!==dut.S_chroma_a+dut.S_chroma_l+dut.S_chroma_c+dut.S_chroma_r || dut.S_chroma_d>dut.S_chroma_a)
    $fatal(1,"public count partition invariant violated");
   if(stats_publish_edge && dut.S_chroma_e!=0)stats_snapshots=stats_snapshots+1;
   if(!stats_publish_edge && {dut.S_chroma_e,dut.S_chroma_a,dut.S_chroma_d,dut.S_chroma_l,dut.S_chroma_c,dut.S_chroma_r}!==previous_stats)
    $fatal(1,"public counts changed outside completed-frame publish");
   if(hud_latch_edge)begin
    if(dut.u_xt_osd_overlay.S_chroma_stats!==stats_at_edge)$fatal(1,"HUD did not latch public frame snapshot");
    hud_latches=hud_latches+1;
   end else if(dut.u_xt_osd_overlay.S_chroma_stats!==previous_hud)$fatal(1,"HUD snapshot changed mid-frame");
   previous_stats={dut.S_chroma_e,dut.S_chroma_a,dut.S_chroma_d,dut.S_chroma_l,dut.S_chroma_c,dut.S_chroma_r};
   previous_hud=dut.u_xt_osd_overlay.S_chroma_stats;
   stats_checks=stats_checks+1;
  end
 end

 function integer floor_half;
 input integer a;
 begin floor_half=(a<0)?-((-a+1)/2):(a/2);end
 endfunction
 // Independent scalar oracle: ordinary insertion sorting, integer lifting.
 function [23:0] oracle;
 input integer x,y,mode,style;
 integer k,a,b,rr,gg,bb,yy,tt,co,cg,dc,dg,miny,maxy,minco,maxco,mincg,maxcg;
 integer cy[0:8],cs[0:8],gs[0:8],v,tmp,centerco,centercg,centery;
 reg [23:0] color;
 begin
  color=image[y*W+x];oracle=color;
  if(x>0 && x<W-1 && y>0 && y<H-1)begin
   k=0;miny=999;maxy=-999;minco=999;maxco=-999;mincg=999;maxcg=-999;
   for(a=-1;a<=1;a=a+1)for(b=-1;b<=1;b=b+1)begin
    color=image[(y+a)*W+x+b];rr=color[23:16];gg=color[15:8];bb=color[7:0];
    tt=(rr+bb)/2;co=rr-bb;cg=gg-tt;yy=(rr+2*gg+bb)/4;
    cy[k]=yy;cs[k]=co;gs[k]=cg;
    if(yy<miny)miny=yy;if(yy>maxy)maxy=yy;
    if(co<minco)minco=co;if(co>maxco)maxco=co;
    if(cg<mincg)mincg=cg;if(cg>maxcg)maxcg=cg;
    k=k+1;
   end
   centerco=cs[4];centercg=gs[4];centery=cy[4];
   for(a=1;a<9;a=a+1)begin
    tmp=cy[a];b=a;while(b>0 && cy[b-1]>tmp)begin cy[b]=cy[b-1];b=b-1;end cy[b]=tmp;
    tmp=cs[a];b=a;while(b>0 && cs[b-1]>tmp)begin cs[b]=cs[b-1];b=b-1;end cs[b]=tmp;
    tmp=gs[a];b=a;while(b>0 && gs[b-1]>tmp)begin gs[b]=gs[b-1];b=b-1;end gs[b]=tmp;
   end
   if((!ROBUST_GATE && maxy-miny<=24 && maxco-minco<=96 && maxcg-mincg<=96) ||
      (ROBUST_GATE && cy[7]-cy[1]<=24 && cs[7]-cs[1]<=96 && gs[7]-gs[1]<=96))begin
    dc=(cs[4]-centerco)/(STRENGTH?2:4);dg=(gs[4]-centercg)/(STRENGTH?2:4);
    v=STRENGTH?16:8;
    if(dc>v)dc=v;if(dc< -v)dc=-v;if(dg>v)dg=v;if(dg< -v)dg=-v;
    co=centerco+dc;cg=centercg+dg;tt=centery-floor_half(cg);
    gg=cg+tt;bb=tt-floor_half(co);rr=bb+co;
    if(rr>=0 && rr<=255 && gg>=0 && gg<=255 && bb>=0 && bb<=255)
     oracle={rr[7:0],gg[7:0],bb[7:0]};
   end
  end
 end
 endfunction

 always @(posedge hclk)begin
  // Independent contract: two input edges after external reset release are
  // not accepted by the color core. This model does not read the DUT reset
  // to decide which pixels to enqueue.
  if(!rst || release_age<2)begin
   ticks=0;
   for(qi=0;qi<Q;qi=qi+1)begin syncq[qi]=0;dataq[qi]=0;modeq[qi]=0;styleq[qi]=0;end
   #1;
   if(dut.S_xt_hdmi_de!==0 || dut.S_xt_hdmi_vsync!==0)$fatal(1,"reset did not flush output");
   if(!rst)begin
    release_age=0;
    if(dut.S_chroma_reset_release!==2'b00)$fatal(1,"reset assertion not propagated");
   end else begin
    if(dut.S_chroma_reset_release!==(release_age==0?2'b01:2'b11))
     $fatal(1,"reset released at wrong HDMI edge");
    release_age=release_age+1;release_checks=release_checks+1;
   end
  end else begin
   qi=ticks%Q;
   syncq[qi]={vs,hs,de};dataq[qi]=de?expected_pixel:0;
   modeq[qi]=expected_mode;styleq[qi]=expected_style;
   ci=(ticks-L)%Q;fi=(ticks-FINAL_L)%Q;
   #1;
   if(ticks>=L)begin
    if({dut.S_detail_vsync,dut.S_detail_hsync,dut.S_detail_de}!==syncq[ci] ||
       dut.S_detail_data!==dataq[ci])
     $fatal(1,"core route mismatch tick=%0d got=%b/%h expected=%b/%h",ticks,
       {dut.S_detail_vsync,dut.S_detail_hsync,dut.S_detail_de},dut.S_detail_data,syncq[ci],dataq[ci]);
    checks=checks+1;
   end else if(dut.S_detail_de!==0)$fatal(1,"old RAM DE leaked after reset");
   if(ticks>=FINAL_L)begin
    if({dut.S_xt_hdmi_vsync,dut.S_xt_hdmi_hsync,dut.S_xt_hdmi_de}!==syncq[fi] ||
       dut.S_xt_hdmi_data!==dataq[fi])
     $fatal(1,"complete HDMI route mismatch tick=%0d got=%b/%h expected=%b/%h",ticks,
       {dut.S_xt_hdmi_vsync,dut.S_xt_hdmi_hsync,dut.S_xt_hdmi_de},dut.S_xt_hdmi_data,syncq[fi],dataq[fi]);
    if(syncq[fi][0])begin
     active_checks=active_checks+1;
     if(dut.u_xt_osd_overlay.S_mode!==modeq[fi] || dut.u_xt_osd_overlay.S_style!==styleq[fi])
      $fatal(1,"OSD metadata did not follow delayed frame");
    end
    checks=checks+1;
   end
   ticks=ticks+1;
  end
 end
 task press;
 input integer key;
 begin @(negedge clk);keys[key]=0;repeat(8)@(negedge clk);keys[key]=1;repeat(8)@(negedge clk);end
 endtask
 task sample_frame;
 input [23:0] color,want;
 begin
  rgb={4{color}};
  @(negedge clk);raw_user=1;raw_valid=0;
  @(negedge clk);raw_user=0;repeat(2)@(negedge clk);user=1;valid=1;last=0;
  @(negedge clk);user=0;repeat(4)@(negedge clk);
  if(!dut.u_isp_top.xt_O_tvalid || dut.u_isp_top.xt_O_tdata!=={4{want}})
   $fatal(1,"original ISP controls changed");
  valid=0;repeat(4)@(negedge clk);
 end
 endtask
 task drive_frame;
 input integer mode,style,reset_inside;
 begin
  expected_mode=mode;expected_style=style;
  for(i=0;i<W*H;i=i+1)image[i]=24'h808080;
  image[3*W+20]=24'ha06080;image[4*W+24]=24'h6080a0;
  image[5*W+15]=24'he04080;
  // Full native horizontal period; five-line VS and twenty-line back porch.
  for(line=0;line<38;line=line+1)for(pos=0;pos<HT;pos=pos+1)begin
   @(negedge hclk);
   vs=(line>=5 && line<10);hs=(pos>=1390 && pos<1430);
   de=(line>=30 && line<38 && pos<W);
   if(line==5 && pos==0)begin metadata=0;metadata[67:66]=mode;metadata[76:74]=style;metadata[72]=1;end
   if(line==33 && pos==12)begin metadata[67:66]=2;metadata[76:74]=4;end
   if(de)begin
    r=line-30;c=pos;pixel=image[r*W+c];expected_pixel=oracle(c,r,mode,style);
    if(pixel!=expected_pixel)changed=changed+1;
   end else begin pixel=0;expected_pixel=0;end
   if(reset_inside && line==33 && pos==14)begin
    rst=0;vs=0;hs=0;de=0;pixel=0;expected_pixel=0;
    repeat(3)@(negedge hclk);rst=1;
    // No new SOF: all remaining pixels must bypass rather than stale-filter.
    reset_inside=0;
    for(line=34;line<38;line=line+1)for(pos=0;pos<HT;pos=pos+1)begin
     @(negedge hclk);vs=0;hs=(pos>=1390 && pos<1430);de=(pos<W);
     pixel=de?image[(line-30)*W+pos]:0;expected_pixel=pixel;
    end
   end
  end
  @(negedge hclk);vs=0;hs=0;de=0;pixel=0;expected_pixel=0;
  repeat(5*HT)@(negedge hclk);
 end
 endtask
 initial begin
  force dut.S_hdmi_out_vsync=vs;force dut.S_hdmi_out_hsync=hs;
  force dut.S_hdmi_out_de=de;force dut.S_hdmi_out_data=pixel;
  force dut.S_csi_rx_clk=clk;force dut.S_hdmi_pixel_clk=hclk;force dut.S_pll_lock=rst;
  force dut.S_axis_tuser=raw_user;force dut.S_axis_tvalid=raw_valid;
  force dut.u_isp_top.awb_O_tdata=rgb;force dut.u_isp_top.awb_O_tuser=user;
  force dut.u_isp_top.awb_O_tlast=last;force dut.u_isp_top.awb_O_tvalid=valid;
  repeat(4)@(negedge clk);rst=1;
  sample_frame(24'hff0000,24'hff0000);
  press(0);sample_frame(24'hff0000,24'h3f3f3f);
  press(0);sample_frame(24'hff0000,24'h000000);
  press(0);sample_frame(24'hff0000,24'h20ff20);
  press(0);sample_frame(24'h404040,24'h404040);
  press(1);sample_frame(24'hff0000,24'h3f3f3f);
  press(1);sample_frame(24'hff0000,24'h000000);
  press(1);sample_frame(24'hff0000,24'hff0000);
  press(1);sample_frame(24'hff0000,24'h00ff00);
  press(1);sample_frame(24'hff0000,24'h192040);
  press(1);sample_frame(24'h404040,24'h404040);
  old_mode=dut.S_mode_requested;old_style=dut.S_style_requested;
  press(2);press(3);
  if(dut.S_mode_requested!==old_mode || dut.S_style_requested!==old_style)$fatal(1,"K3/K4 changed video mode");
  sw1=0;repeat(8)@(negedge clk);for(i=0;i<4;i=i+1)press(i);
  if(alternate!=4)$fatal(1,"alternate-bank keys changed");
  sw1=1;repeat(8)@(negedge clk);
  sw4=0;repeat(8)@(negedge clk);sample_frame(24'h404040,24'h303030);
  if(!dut.S_enhance_active)$fatal(1,"SW4 meaning changed");
  sw4=1;repeat(8)@(negedge clk);sample_frame(24'h404040,24'h404040);
  if(dut.S_enhance_active)$fatal(1,"SW4 disable changed");
  force dut.S_meta_hdmi=metadata;
  drive_frame(0,0,0);
  for(f=1;f<4;f=f+1)drive_frame(f,0,0);
  for(f=1;f<6;f=f+1)drive_frame(0,f,0);
  drive_frame(0,0,0);
  drive_frame(0,0,1);
  @(negedge hclk);rst=0;repeat(3)@(negedge hclk);rst=1;
  drive_frame(0,0,0);
  if(changed<4 || active_checks<2500)$fatal(1,"insufficient processing/active coverage");
  if(dut.S_armed || dut.S_alarm_active || dut.S_alarm_count || buzz!==1)$fatal(1,"alarm was enabled");
  if(release_checks<6)$fatal(1,"insufficient reset-release checks");
  if(stats_snapshots<2 || hud_latches<10 || stats_checks<800000)$fatal(1,"insufficient actual wrapper stats publication coverage");
  $display("WRAPPER_CHROMA_STATS_PASS strength=%0d robust=%0d video_checks=%0d active=%0d changed=%0d release_checks=%0d stats_checks=%0d snapshots=%0d hud_latches=%0d",STRENGTH,ROBUST_GATE,checks,active_checks,changed,release_checks,stats_checks,stats_snapshots,hud_latches);
  $finish;
 end
 initial begin #40000000;$fatal(1,"wrapper integration timeout");end
endmodule
