`timescale 1ns/1ps
module tb_xt_rgb_diagnostic_hdmi;
 reg clk=0,rst=0,vs=0,hs=0,de=0;
 reg [23:0] data=0;
 wire ovs,ohs,ode,valid;
 wire [23:0] out,mean,minimum,maximum;
 wire [10:0] count,dark,high;
 integer x,y,kind,checks=0,ar,ag,ab,rr,gg,bb,n,low_n,high_n,i,j;
 integer minr,ming,minb,maxr,maxg,maxb;
 reg [23:0] old_mean,old_min,old_max,pixel,expect_mean,expect_min,expect_max;
 reg [10:0] old_count,old_dark,old_high;
 reg old_valid;
 always #5 clk=~clk;
 xt_rgb_diagnostic_hdmi dut(.I_clk(clk),.I_rst_n(rst),.I_video_vsync(vs),.I_video_hsync(hs),
  .I_video_de(de),.I_video_data(data),.O_video_vsync(ovs),.O_video_hsync(ohs),.O_video_de(ode),
  .O_video_data(out),.O_valid(valid),.O_count(count),.O_dark(dark),.O_high(high),
  .O_mean(mean),.O_min(minimum),.O_max(maximum));
 // Mix in bright logo/counter values outside the sample region to prove that
 // overlays are excluded, and use independent indexed grid loops below.
 function [23:0] scene;
 input integer mode,xx,yy;
 begin
  case(mode)
   0:scene=24'h2e2e2e;
   1:scene=24'hffffff;
   2:scene=24'h000000;
   3:scene={8'(xx),8'(yy),8'(xx+yy)};
   4:scene=(xx==1136&&yy==688)?24'hffffff:24'd0;
   default:scene=24'h080f17;
  endcase
  if((xx<160&&yy<160)||(xx>=375&&xx<575&&yy>=120&&yy<144))scene=24'hffffff;
 end endfunction
 task tick;
 begin
  @(posedge clk);#1;
  if({ovs,ohs,ode}!=={vs,hs,de})$fatal(1,"diagnostic sync latency mismatch");
  if(!de&&out!==24'd0)$fatal(1,"diagnostic blanking nonzero");
  checks=checks+1;
  @(negedge clk);
 end endtask
 task start;
 begin vs=1;de=0;tick();tick();vs=0;tick();end
 endtask
 task reference_frame;
 input integer mode;
 begin
  ar=0;ag=0;ab=0;low_n=0;high_n=0;minr=255;ming=255;minb=255;maxr=0;maxg=0;maxb=0;
  for(j=0;j<32;j=j+1)for(i=0;i<32;i=i+1)begin
   pixel=scene(mode,144+32*i,192+16*j);rr=pixel[23:16];gg=pixel[15:8];bb=pixel[7:0];
   ar=ar+rr;ag=ag+gg;ab=ab+bb;
   if(rr<minr)minr=rr;if(gg<ming)ming=gg;if(bb<minb)minb=bb;
   if(rr>maxr)maxr=rr;if(gg>maxg)maxg=gg;if(bb>maxb)maxb=bb;
   if((rr+2*gg+bb)/4<=15)low_n=low_n+1;
   if(rr>=250||gg>=250||bb>=250)high_n=high_n+1;
  end
  expect_mean={8'(ar/1024),8'(ag/1024),8'(ab/1024)};
  expect_min={8'(minr),8'(ming),8'(minb)};expect_max={8'(maxr),8'(maxg),8'(maxb)};
 end endtask
 task frame;
 input integer mode,rows;
 begin
  old_mean=mean;old_min=minimum;old_max=maximum;old_count=count;old_dark=dark;old_high=high;old_valid=valid;
  for(y=0;y<rows;y=y+1)begin
   hs=y[0];de=1;
   for(x=0;x<1280;x=x+1)begin
    data=scene(mode,x,y);tick();
    if({valid,count,dark,high,mean,minimum,maximum}!=={old_valid,old_count,old_dark,old_high,old_mean,old_min,old_max})
     $fatal(1,"published diagnostics changed inside active frame x%0d y%0d",x,y);
    if(x>=800&&x<976&&y>=48&&y<144)begin
     if(out!==24'd0&&out!==24'hffffff)$fatal(1,"panel not opaque black/white");
     // Independent glyph probes: row-zero A has a blank corner and white top.
     if(y==48&&x==832&&out!==0)$fatal(1,"header glyph A corner");
     if(y==48&&x==834&&out!==24'hffffff)$fatal(1,"header glyph A top");
     if(y==64&&x==800&&out!==24'hffffff)$fatal(1,"R row label missing");
    end else if(x>=32&&x<128&&y>=176&&y<208)begin
     n=(x<56)?0:(x<80)?16:(x<104)?64:255;
     if(out!=={3{n[7:0]}})$fatal(1,"known level patch wrong x%0d",x);
    end else if(out!==data)$fatal(1,"diagnostic tap altered camera pixel x%0d y%0d",x,y);
   end
   de=0;tick();tick();
  end
 end endtask
 initial begin
  tick();tick();rst=1;start();
  if(valid!==0||count!==0)$fatal(1,"startup was treated as a complete frame");
  for(kind=0;kind<6;kind=kind+1)begin
   reference_frame(kind);frame(kind,720);start();
   if(valid!==1||count!==1024||mean!==expect_mean||minimum!==expect_min||maximum!==expect_max||dark!==low_n[10:0]||high!==high_n[10:0])
    $fatal(1,"frame%0d stats mismatch n%0d mean%h/%h min%h/%h max%h/%h dark%0d/%0d high%0d/%0d",kind,count,mean,expect_mean,minimum,expect_min,maximum,expect_max,dark,low_n,high,high_n);
  end
  // Partial frame must not divide by 1024 and present a false black result.
  frame(0,193);start();
  if(valid!==0||count!==32||mean!==0||minimum!==0||maximum!==0)$fatal(1,"partial frame publication");
  reference_frame(3);frame(3,720);start();
  if(valid!==1||mean!==expect_mean||minimum!==expect_min||maximum!==expect_max)$fatal(1,"recovery after partial frame");
  // Synchronous reset while statistics are nonzero clears video and state.
  rst=0;vs=0;de=1;data=24'hffffff;@(posedge clk);#1;
  if({ovs,ohs,ode,out,valid,count,dark,high,mean,minimum,maximum}!==0)$fatal(1,"reset left stale data");
  $display("tb_xt_rgb_diagnostic_hdmi PASS %0d checks 7 full frames mean/min/max/dark/high grid/lastsample/partial/reset/render/sync",checks);$finish;
 end
 initial begin #100000000;$fatal(1,"diagnostic test timeout");end
endmodule
