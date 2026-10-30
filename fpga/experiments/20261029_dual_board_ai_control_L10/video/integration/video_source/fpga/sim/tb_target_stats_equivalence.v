`timescale 1ns/1ps
module tb_target_stats_equivalence;
 reg clk=0,rst_n=0,user=0,last=0,valid=0;reg[3:0]mask=0;always#5 clk=~clk;
 wire nd,nh,rd,rh;wire[19:0]nc,nrc,rc,rrc;wire[11:0]nx0,nx1,ny0,ny1,rx0,rx1,ry0,ry1;
 integer frame,row,group,seed=32'h51a72e19,checks=0;
 target_stats_96 #(.IMG_WIDTH(16),.IMG_HEIGHT(7),.MIN_RED_PIXELS(3),.MIN_BOX_SIZE(2),
  .ROI_X0(3),.ROI_X1(11),.ROI_Y0(1),.ROI_Y1(5))dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_tlast(last),.I_tvalid(valid),.I_mask(mask),
  .O_frame_done(nd),.O_target_valid(nh),.O_pixel_count(nc),.O_roi_pixel_count(nrc),
  .O_min_x(nx0),.O_max_x(nx1),.O_min_y(ny0),.O_max_y(ny1));
 target_stats_96_reference #(.IMG_WIDTH(16),.IMG_HEIGHT(7),.MIN_RED_PIXELS(3),.MIN_BOX_SIZE(2),
  .ROI_X0(3),.ROI_X1(11),.ROI_Y0(1),.ROI_Y1(5))ref_dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_tlast(last),.I_tvalid(valid),.I_mask(mask),
  .O_frame_done(rd),.O_target_valid(rh),.O_pixel_count(rc),.O_roi_pixel_count(rrc),
  .O_min_x(rx0),.O_max_x(rx1),.O_min_y(ry0),.O_max_y(ry1));
 task compare;begin #1;checks=checks+1;
  if({nd,nh,nc,nrc,nx0,nx1,ny0,ny1}!=={rd,rh,rc,rrc,rx0,rx1,ry0,ry1})
   $fatal(1,"target stats mismatch check=%0d new=%h/%h/%h/%h/%h/%h/%b/%b ref=%h/%h/%h/%h/%h/%h/%b/%b",
    checks,nc,nrc,nx0,nx1,ny0,ny1,nh,nd,rc,rrc,rx0,rx1,ry0,ry1,rh,rd);
 end endtask
 initial begin
  repeat(3)begin @(posedge clk);compare();end
  @(negedge clk);rst_n=1;
  for(frame=0;frame<80;frame=frame+1)begin
   // Exercise both a separate SOF bubble and SOF coincident with pixel zero.
   if(frame[0])begin @(negedge clk);user=1;valid=0;last=0;mask=$random(seed);@(posedge clk);compare();end
   for(row=0;row<7;row=row+1)for(group=0;group<4;group=group+1)begin
    if(($random(seed)&3)==0)begin @(negedge clk);user=0;valid=0;last=0;mask=$random(seed);@(posedge clk);compare();end
    @(negedge clk);valid=1;user=(!frame[0]&&row==0&&group==0);last=(group==3);mask=$random(seed);
    @(posedge clk);compare();
   end
  end
  @(negedge clk);valid=0;user=0;last=0;mask=0;repeat(3)begin @(posedge clk);compare();end
  $display("tb_target_stats_equivalence PASS checks=%0d frames=%0d",checks,frame);$finish;
 end
endmodule
