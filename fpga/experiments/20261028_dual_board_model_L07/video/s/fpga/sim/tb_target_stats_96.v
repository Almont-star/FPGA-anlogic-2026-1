`timescale 1ns/1ps
module tb_target_stats_96;
 reg clk=0,rst_n=0,user=0,last=0,valid=0;
 reg[3:0]mask=0;
 wire done,hit;
 wire[19:0]count,roi_count;
 wire[11:0]minx,maxx,miny,maxy;
 integer x,y;
 always #5 clk=~clk;
 target_stats_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(4),.MIN_RED_PIXELS(4),.MIN_BOX_SIZE(2),
  .ROI_X0(2),.ROI_X1(5),.ROI_Y0(1),.ROI_Y1(2)) dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_tlast(last),.I_tvalid(valid),.I_mask(mask),
  .O_frame_done(done),.O_target_valid(hit),.O_pixel_count(count),.O_roi_pixel_count(roi_count),
  .O_min_x(minx),.O_max_x(maxx),.O_min_y(miny),.O_max_y(maxy));
 task beat;
  input integer row,col;
  input[3:0] m;
  begin
   @(negedge clk);valid=1;user=(row==0&&col==0);last=(col==1);mask=m;
   @(posedge clk);#1;
   if(done!=(row==3&&col==1))$fatal(1,"frame_done asserted on wrong row");
  end
 endtask
 initial begin
  repeat(2)@(posedge clk);@(negedge clk);rst_n=1;
  // A wide box overlaps the ROI, but every red pixel is outside it.
  for(y=0;y<4;y=y+1)for(x=0;x<2;x=x+1)beat(y,x,(y==0||y==3)?4'hf:4'h0);
  if(!hit||count!=16||roi_count!=0||minx!=0||maxx!=7||miny!=0||maxy!=3)
   $fatal(1,"outside-only statistics mismatch");
  // Next frame: four red pixels on the inclusive ROI boundary.
  for(y=0;y<4;y=y+1)for(x=0;x<2;x=x+1)
   beat(y,x,(y==1&&x==0)?4'h3:(y==2&&x==1)?4'hc:4'h0);
  if(!hit||count!=4||roi_count!=4||minx!=2||maxx!=5||miny!=1||maxy!=2)
   $fatal(1,"ROI boundary statistics mismatch");
  // Separate SOF must clear the previous frame even without a valid pixel.
  @(negedge clk);valid=0;user=1;last=0;mask=0;
  @(posedge clk);#1;if(done)$fatal(1,"empty SOF created frame_done");
  @(negedge clk);user=0;
  for(y=0;y<4;y=y+1)for(x=0;x<2;x=x+1)begin
   @(negedge clk);valid=1;last=(x==1);mask=0;
   @(posedge clk);#1;
   if(done!=(y==3&&x==1))$fatal(1,"separate SOF did not reset frame row");
  end
  if(hit||count!=0||roi_count!=0)$fatal(1,"separate SOF leaked old red pixels");
  @(negedge clk);valid=0;$display("tb_target_stats_96 PASS");$finish;
 end
endmodule
