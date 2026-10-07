`timescale 1ns/1ps
`ifndef ROBUST
`define ROBUST 0
`endif
`ifndef NATIVE
`define NATIVE 0
`endif
module tb_chroma_gate;
 localparam W=`NATIVE?1280:19,H=`NATIVE?720:11,HT=`NATIVE?1650:35,D=HT+8;
 localparam RG=`ROBUST,PROTECT=`NATIVE;
 reg clk=0,rst=0,vs=0,hs=0,de=0;
 reg [23:0]rgb=0,exp_pixel=0;
 reg [2:0]exp_class=0;
 reg [1:0]mode=0;reg [2:0]style=0;
 wire ov,oh,od,bv,bh,bd,rv,rh,rd;
 wire [23:0]op,bp,rp;
 wire [19:0]E,A,L,C,R,DC;
`ifdef EQUIV
 wire ev,eh,ed;wire [23:0]ep;
 xt_chroma_old14_hdmi #(.IMG_WIDTH(W),.IMG_HEIGHT(H),.H_TOTAL(HT),.STRENGTH(1),.PROTECT_MIXER_OSD(PROTECT))old14
 (.I_clk(clk),.I_rst_n(rst),.I_mode(mode),.I_style(style),.I_video_vsync(vs),.I_video_hsync(hs),.I_video_de(de),.I_video_data(rgb),
 .O_video_vsync(ev),.O_video_hsync(eh),.O_video_de(ed),.O_video_data(ep));
`endif
 reg [23:0]image[0:W*H-1],gold[0:W*H-1];
 reg [2:0]classes[0:W*H-1];
 reg [29:0]queue[0:D];reg [26:0]rawqueue[0:D],refqueue[0:D-4];
 integer ptr=0,rptr=0;
 reg [29:0]want;reg [26:0]original,refwant;
 integer accE=0,accA=0,accL=0,accC=0,accR=0,accD=0;
 integer pubE=0,pubA=0,pubL=0,pubC=0,pubR=0,pubD=0;
 integer checks=0,pixels=0,frames=0,snapshots=0,changed=0;
 integer pure_red=0,protected_count=0,noise_before=0,noise_after=0;
 integer pure_red_changed=0;
 integer red_count[0:39],red_changed_count[0:39];
 integer kind_queue[0:D],x_queue[0:D],y_queue[0:D];
 integer in_kind=0,in_x=0,in_y=0,next_x=0,next_y=0;
 integer totalL=0,totalC=0,totalR=0,totalA=0;
 integer symCo=0,symCg=0,current_kind=0;
 reg last_output_vs=0;
 always #5 clk=~clk;
 xt_chroma_denoise_hdmi #(.IMG_WIDTH(W),.IMG_HEIGHT(H),.H_TOTAL(HT),.STRENGTH(1),.ROBUST_GATE(RG),.PROTECT_MIXER_OSD(PROTECT))dut
 (.I_clk(clk),.I_rst_n(rst),.I_mode(mode),.I_style(style),.I_video_vsync(vs),.I_video_hsync(hs),.I_video_de(de),.I_video_data(rgb),
 .O_video_vsync(ov),.O_video_hsync(oh),.O_video_de(od),.O_video_data(op),
 .O_stat_eligible(E),.O_stat_accept(A),.O_stat_luma_reject(L),.O_stat_chroma_reject(C),.O_stat_range_reject(R),.O_stat_changed(DC));
 xt_chroma_denoise_hdmi #(.IMG_WIDTH(W),.IMG_HEIGHT(H),.H_TOTAL(HT),.STRENGTH(1),.ROBUST_GATE(RG),.PROTECT_MIXER_OSD(PROTECT))bypass
 (.I_clk(clk),.I_rst_n(rst),.I_mode(2'd3),.I_style(3'd5),.I_video_vsync(vs),.I_video_hsync(hs),.I_video_de(de),.I_video_data(rgb),
 .O_video_vsync(bv),.O_video_hsync(bh),.O_video_de(bd),.O_video_data(bp));
 xt_detail_enhance_hdmi #(.IMG_WIDTH(W),.PROTECT_MIXER_OSD(PROTECT))baseline09
 (.I_clk(clk),.I_rst_n(rst),.I_enable(1'b0),.I_video_vsync(vs),.I_video_hsync(hs),.I_video_de(de),.I_video_data(rgb),
 .O_video_vsync(rv),.O_video_hsync(rh),.O_video_de(rd),.O_video_data(rp));
 function integer half_floor;input integer a;begin half_floor=a<0?-((-a+1)/2):a/2;end endfunction
 function integer co;input [23:0]p;begin co=integer'(p[23:16])-integer'(p[7:0]);end endfunction
 function integer cg;input [23:0]p;begin cg=integer'(p[15:8])-(integer'(p[7:0])+half_floor(co(p)));end endfunction
 function integer ly;input [23:0]p;begin ly=integer'(p[7:0])+half_floor(co(p))+half_floor(cg(p));end endfunction
 function integer ab;input integer a;begin ab=a<0?-a:a;end endfunction
 function [23:0]yc_rgb;
 input integer y,a,b;integer t,r,g,bl;
 begin t=y-half_floor(b);g=b+t;bl=t-half_floor(a);r=bl+a;
 if(r<0||r>255||g<0||g>255||bl<0||bl>255)$fatal(1,"fixture RGB out of gamut y=%0d co=%0d cg=%0d",y,a,b);
 yc_rgb={r[7:0],g[7:0],bl[7:0]};end endfunction
 function integer guard;input integer x,y;
 begin guard=PROTECT&&((x<161&&y<161)||(x>=374&&x<576&&y>=119&&y<145));end endfunction
 function [23:0]scene;
 input integer x,y,kind;integer a,b,l,z,sel;
 begin
 z=(x*73+y*151+x*y*13+kind*29)%97;a=(z%7-3)*6;b=((z/7)%7-3)*6;l=120;
 case(kind)
  0:begin a=0;b=0;l=(x+y)%256;end
  1:begin end
  2:begin a=0;b=0;if(x%7==3&&y%5==2)begin a=150;b=-40;end end
  3:begin a=x>=W/2?130:-110;b=x>=W/2?-50:50;end
  4,5,6:begin a=0;b=0;l=120;end
  7:begin a=0;b=0;l=(x%8==2||y%7==2)?30:200;end
  8:begin a=-17+z%5;b=-9+z%7;l=70;end
  9:begin a=0;b=0;if(x==W/2&&y==H/2)begin a=96;b=96;end end
  10:begin a=0;b=0;if(x==W/2&&y==H/2)begin a=97;b=97;end end
  11:begin a=0;b=0;if(x==W/2&&y==H/2)begin l=96;b=24;end end
  12:begin a=0;b=0;if(x==W/2&&y==H/2)begin l=95;b=24;end end
  13:begin l=120;a=-128;b=100;if(x==W/2&&y==H/2)begin l=96;b=64;end end
  14:begin l=135;a=128;b=-100;if(x==W/2&&y==H/2)begin l=159;b=-64;end end
  15,16:begin z=(x*73+y*151+x*y*13+15*29)%97;a=(z%7-3)*6;b=((z/7)%7-3)*6;
   if(kind==16)begin a=-a;b=-b;end end
  17:begin a=14;b=-18;end
  18:begin a=-14;b=18;end
  19:begin a=0;b=0;l=120;if((x==W/2||x==W/2+1)&&y==H/2)begin a=150;b=-40;end end
  20:begin a=0;b=0;l=120;if((x>=W/2&&x<W/2+3)&&y==H/2)begin a=150;b=-40;end end
  32,33:begin a=0;b=0;if((x==W/2||x==W/2+1)&&y==H/2)begin a=kind==32?96:97;b=a;end end
  34,35:begin a=0;b=0;if((x==W/2||x==W/2+1)&&y==H/2)begin l=kind==34?96:95;b=24;end end
  36,37:begin a=0;b=0;if((x==W/2||x==W/2+1)&&y==H/2)b=kind==36?96:97;end
  38,39:begin a=0;b=0;if((x==W/2||x==W/2+1)&&y==H/2)a=kind==38?96:97;end
  default:begin
   sel=x/(W/4)+(y/(H/3))*4;
   case(sel)
    0:begin end
    1:begin a=0;b=0;if(x%13==0&&y%11==0)begin a=150;b=-40;end end
    2:begin a=x%64<32?-110:130;b=x%64<32?50:-50;end
    3:begin a=0;b=0;l=(x%8==2||y%7==2)?25:205;end
    4:begin a=0;b=0;l=(x+y)%256;end
    5:begin a=-17+z%5;b=-9+z%7;l=70;end
    6:begin a=0;b=0;l=x>y?190:30;end
    7:begin a=0;b=0;l=120;end
    8:begin l=x%64<32?100:120;end
    9:begin l=40;a=(z%7-3)*4;b=(z%7-3)*4;end
    10:begin l=200;a=(z%7-3)*4;b=(z%7-3)*4;end
    11:begin a=0;b=0;l=y%256;end
   endcase
  end
 endcase
 scene=yc_rgb(l,a,b);
 if(kind==4&&x==W/2)scene=24'hff0000;
 if(kind==5&&y==H/2)scene=24'hff0000;
 if(kind==6&&x==(y*3)%W)scene=24'hff0000;
 if((kind==30||kind==31)&&x>=W*3/4&&y>=H/3&&y<H*2/3&&(x%64==32||y%64==32||x==(y*3)%W))scene=24'hff0000;
 end endfunction
 // Independent insertion sorts of each scalar channel. A class result is
 // 0=ineligible, 1=luma reject, 2=chroma reject, 3=gamut reject, 4=accepted.
 function [26:0]oracle;
 input integer x,y,en;
 integer ca[0:8],cb[0:8],yy[0:8];integer i,j,n,t,k,lo,hi,l,a,b,da,db,r,g,bl;
 reg [23:0]center,p,result;reg [2:0]category;
 begin
 center=image[y*W+x];result=center;category=0;
 if(en&&x>0&&x<W-1&&y>0&&y<H-1&&!guard(x,y))begin
  n=0;
  for(i=-1;i<=1;i=i+1)for(j=-1;j<=1;j=j+1)begin p=image[(y+i)*W+x+j];ca[n]=co(p);cb[n]=cg(p);yy[n]=ly(p);n=n+1;end
  for(i=1;i<9;i=i+1)for(j=i;j>0;j=j-1)begin
   if(ca[j]<ca[j-1])begin t=ca[j];ca[j]=ca[j-1];ca[j-1]=t;end
   if(cb[j]<cb[j-1])begin t=cb[j];cb[j]=cb[j-1];cb[j-1]=t;end
   if(yy[j]<yy[j-1])begin t=yy[j];yy[j]=yy[j-1];yy[j-1]=t;end
  end
  lo=RG?1:0;hi=RG?7:8;
  if(yy[hi]-yy[lo]>24)category=1;
  else if(ca[hi]-ca[lo]>96||cb[hi]-cb[lo]>96)category=2;
  else begin
   l=ly(center);a=co(center);b=cg(center);da=(ca[4]-a)/2;db=(cb[4]-b)/2;
   if(da>16)da=16;if(da< -16)da=-16;if(db>16)db=16;if(db< -16)db=-16;
   a=a+da;b=b+db;t=l-half_floor(b);g=b+t;bl=t-half_floor(a);r=bl+a;
   if(r<0||r>255||g<0||g>255||bl<0||bl>255)category=3;
   else begin category=4;result={r[7:0],g[7:0],bl[7:0]};end
  end
 end
 oracle={category,result};
 end endfunction
 always @(posedge clk)begin
 if(!rst)begin
  ptr<=0;rptr<=0;for(integer i=0;i<=D;i=i+1)begin queue[i]<=0;rawqueue[i]<=0;kind_queue[i]<=0;x_queue[i]<=0;y_queue[i]<=0;end
  for(integer i=0;i<=D-4;i=i+1)refqueue[i]<=0;
 end else begin
  kind_queue[ptr]<=in_kind;x_queue[ptr]<=in_x;y_queue[ptr]<=in_y;
  queue[ptr]<={vs,hs,de,de?exp_class:3'd0,de?exp_pixel:24'd0};rawqueue[ptr]<={vs,hs,de,de?rgb:24'd0};ptr<=ptr==D?0:ptr+1;
  refqueue[rptr]<={rv,rh,rd,rd?rp:24'd0};rptr<=rptr==D-4?0:rptr+1;
 end
 #1;
 if(!rst)begin
  accE=0;accA=0;accL=0;accC=0;accR=0;accD=0;pubE=0;pubA=0;pubL=0;pubC=0;pubR=0;pubD=0;last_output_vs=0;
  if({E,A,L,C,R,DC}!==120'd0)$fatal(1,"stats reset not zero");
 end else begin
  want=queue[ptr];original=rawqueue[ptr];refwant=refqueue[rptr];checks=checks+1;
  if({ov,oh,od,op}!=={want[29:27],want[23:0]})$fatal(1,"pixel/sync mismatch check=%0d RG=%0d got=%h want=%h class=%0d",checks,RG,{ov,oh,od,op},{want[29:27],want[23:0]},want[26:24]);
`ifdef EQUIV
  if(RG==0&&{ov,oh,od,op}!=={ev,eh,ed,ep})$fatal(1,"diag15 changed old14 video check=%0d",checks);
`endif
  if({bv,bh,bd,bp}!==original||{bv,bh,bd,bp}!==refwant)$fatal(1,"bypass/09 alignment check=%0d",checks);
  if(want[29]&&!last_output_vs)begin
   pubE=accE;pubA=accA;pubL=accL;pubC=accC;pubR=accR;pubD=accD;
   accE=0;accA=0;accL=0;accC=0;accR=0;accD=0;snapshots=snapshots+1;
  end
  if({E,A,L,C,R,DC}!=={20'(pubE),20'(pubA),20'(pubL),20'(pubC),20'(pubR),20'(pubD)})
   $fatal(1,"stats mismatch check=%0d RG=%0d got E/A/L/C/R/D=%0d/%0d/%0d/%0d/%0d/%0d want=%0d/%0d/%0d/%0d/%0d/%0d",checks,RG,E,A,L,C,R,DC,pubE,pubA,pubL,pubC,pubR,pubD);
  if(E!=A+L+C+R||DC>A)$fatal(1,"partition invariant");
  last_output_vs=want[29];
  if(want[27])begin
   pixels=pixels+1;if(ly(op)!=ly(original[23:0]))$fatal(1,"lifting Y changed");
   if(op!=original[23:0])begin changed=changed+1;accD=accD+1;end
   if(want[26:24]!=0)accE=accE+1;
   case(want[26:24])
    1:begin accL=accL+1;totalL=totalL+1;end
    2:begin accC=accC+1;totalC=totalC+1;end
    3:begin accR=accR+1;totalR=totalR+1;end
    4:begin accA=accA+1;totalA=totalA+1;end
   endcase
   if(original[23:0]==24'hff0000)begin
    pure_red=pure_red+1;red_count[kind_queue[ptr]]=red_count[kind_queue[ptr]]+1;
    if(op!=original[23:0])begin
     pure_red_changed=pure_red_changed+1;red_changed_count[kind_queue[ptr]]=red_changed_count[kind_queue[ptr]]+1;
     $display("RED_CHANGE RG=%0d kind=%0d x=%0d y=%0d original=%h output=%h Y=%0d",RG,kind_queue[ptr],x_queue[ptr],y_queue[ptr],original[23:0],op,ly(op));
    end
   end
  end
 end
 end
 task beat;input v,h,d;input [23:0]p,e;input [2:0]category;
 begin @(negedge clk);in_kind=current_kind;in_x=next_x;in_y=next_y;vs=v;hs=h;de=d;rgb=p;exp_pixel=e;exp_class=category;end endtask
 task prepare;input integer kind,en;reg [26:0]v;
 begin
 current_kind=kind;
 for(integer y=0;y<H;y=y+1)for(integer x=0;x<W;x=x+1)image[y*W+x]=scene(x,y,kind);
 for(integer y=0;y<H;y=y+1)for(integer x=0;x<W;x=x+1)begin
  v=oracle(x,y,en);gold[y*W+x]=v[23:0];classes[y*W+x]=v[26:24];
  if(guard(x,y))begin protected_count=protected_count+1;if(v!={3'd0,image[y*W+x]})$fatal(1,"OSD protect oracle");end
  if((kind==0||kind==17||kind==18)&&gold[y*W+x]!=image[y*W+x])$fatal(1,"neutral/uniform changed");
  if(kind==15||kind==16)begin symCo=symCo+co(gold[y*W+x])-co(image[y*W+x]);symCg=symCg+cg(gold[y*W+x])-cg(image[y*W+x]);end
  if((kind>=30&&y<H/3&&x<W/2)||kind==1||kind==2)begin
   noise_before=noise_before+ab(co(image[y*W+x]))+ab(cg(image[y*W+x]));
   noise_after=noise_after+ab(co(gold[y*W+x]))+ab(cg(gold[y*W+x]));
  end
 end
 end endtask
 task emit_frame;input integer en,mid_switch,variant;integer length,gap;
 begin
 mode=en?0:2;style=0;beat(1,1,0,0,0,0);
 for(integer q=1;q<HT;q=q+1)beat(q<3,q<4,0,0,0,0);
 for(integer y=0;y<H;y=y+1)begin
  length=y==4&&variant==0?7:W;
  for(integer x=0;x<length;x=x+1)begin
   next_x=x;next_y=y;
   if(mid_switch&&y==H/2&&x==W/2)begin mode=3;style=5;end
   if(y==4&&variant==1&&x==7)beat(0,0,0,24'habcdff,0,0);
   beat(0,0,1,image[y*W+x],gold[y*W+x],classes[y*W+x]);
  end
  gap=HT-length;if(y==4&&variant==1)gap=gap-1;
  if(y==3&&variant==2)gap=gap+1;if(y==3&&variant==3)gap=gap-1;
  for(integer q=0;q<gap;q=q+1)beat(0,q>=2&&q<6,0,24'hffffab,0,0);
 end
 for(integer q=0;q<HT*2;q=q+1)beat(0,q%HT<4,0,0,0,0);
 frames=frames+1;
 end endtask
 task regular_frame;input integer kind,en,mid_switch;
 begin prepare(kind,en);emit_frame(en,mid_switch,-1);end endtask
 task malformed;input integer variant;
 begin prepare(1,1);
 for(integer y=3;y<H;y=y+1)for(integer x=0;x<W;x=x+1)
 if(y>=4||variant>=2||x>=6)begin gold[y*W+x]=image[y*W+x];classes[y*W+x]=0;end
 emit_frame(1,0,variant);end endtask
 task simultaneous_sof_frame;input integer en,hold;
 begin
 prepare(1,en);mode=en?0:2;style=0;
 for(integer y=0;y<H;y=y+1)begin
  for(integer x=0;x<W;x=x+1)begin next_x=x;next_y=y;beat(y==0&&x<hold,0,1,image[y*W+x],gold[y*W+x],classes[y*W+x]);end
  for(integer q=0;q<HT-W;q=q+1)beat(0,q>=2&&q<6,0,0,0,0);
 end
 for(integer q=0;q<HT*2;q=q+1)beat(0,q%HT<4,0,0,0,0);
 frames=frames+1;
 end endtask
 task threshold_frame;input integer kind;integer expected;
 begin prepare(kind,1);expected=(kind==33||kind==37||kind==39)?2:(kind==35?1:4);
 if(classes[(H/2)*W+W/2]!=expected)$fatal(1,"trim retained-boundary oracle coverage kind=%0d",kind);
 $display("TRIM_RETAINED_BOUNDARY RG=%0d kind=%0d center_class=%0d",RG,kind,expected);
 emit_frame(1,0,-1);
 end endtask
 task reset_now;
 begin @(negedge clk);rst=0;vs=0;hs=0;de=0;rgb=0;exp_pixel=0;exp_class=0;repeat(5)@(negedge clk);rst=1;end endtask
 initial begin
 for(integer q=0;q<40;q=q+1)begin red_count[q]=0;red_changed_count[q]=0;end
 reset_now();
 if(`NATIVE)begin regular_frame(30,1,0);regular_frame(31,1,1);end
 else begin
  for(integer k=0;k<=20;k=k+1)regular_frame(k,1,0);
  for(integer k=32;k<=39;k=k+1)threshold_frame(k);
  simultaneous_sof_frame(1,1);simultaneous_sof_frame(0,3);regular_frame(1,1,0);
  if(symCo!=0||symCg!=0)$fatal(1,"opposite chroma DC bias");
  regular_frame(1,1,1);regular_frame(1,0,0);
  for(integer k=0;k<4;k=k+1)begin malformed(k);regular_frame(2,1,0);end
  // Fresh SOF with partial row history, then reset midframe; old RAM must not leak.
  mode=0;style=0;beat(1,0,0,0,0,0);beat(0,0,0,0,0,0);
  for(integer q=0;q<W+5;q=q+1)beat(0,0,1,24'h88bbdd,24'h88bbdd,0);
  reset_now();regular_frame(1,1,0);regular_frame(4,1,0);regular_frame(0,0,0);
 end
 // A final output SOF publishes the last complete frame's counters.
 beat(1,1,0,0,0,0);for(integer q=0;q<D+16;q=q+1)beat(q<2,0,0,0,0,0);
 if(changed==0||noise_after>=noise_before||pure_red==0)$fatal(1,"coverage/noise failure");
 if(!`NATIVE&&(totalL==0||totalC==0||totalR<2||totalA==0))$fatal(1,"partition coverage missing");
`ifdef EQUIV
 $display("CHROMA_OLD14_EQUIVALENCE_PASS ROBUST=%0d NATIVE=%0d checks=%0d",RG,`NATIVE,checks);
`endif
 for(integer k=0;k<40;k=k+1)if(red_count[k]>0)$display("RED_CLASS RG=%0d kind=%0d count=%0d changed=%0d",RG,k,red_count[k],red_changed_count[k]);
 $display("CHROMA_GATE_PASS ROBUST=%0d NATIVE=%0d checks=%0d pixels=%0d frames=%0d snapshots=%0d changed=%0d protected=%0d pure_red=%0d pure_red_changed=%0d noise_before=%0d noise_after=%0d luma_reject=%0d chroma_reject=%0d gamut_reject=%0d accepted=%0d",RG,`NATIVE,checks,pixels,frames,snapshots,changed,protected_count,pure_red,pure_red_changed,noise_before,noise_after,totalL,totalC,totalR,totalA);$finish;
 end
 initial begin #200000000;$fatal(1,"timeout");end
endmodule
