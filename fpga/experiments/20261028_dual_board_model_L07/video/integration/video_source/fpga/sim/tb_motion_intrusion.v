`timescale 1ns/1ps
module tb_motion_intrusion;
 reg clk=0,rst_n=0,frame_done=0,armed=1,valid=1;
 reg[19:0]roi_pixels=0;
 reg[11:0]min_x=400,max_x=430,min_y=250,max_y=280;
 wire detected,motion,intrusion;
 always #5 clk=~clk;
 motion_intrusion #(.MIN_ROI_RED_PIXELS(2),.CONFIRM_FRAMES(3)) dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_frame_done(frame_done),.I_armed(armed),
  .I_target_valid(valid),.I_roi_pixel_count(roi_pixels),
  .I_min_x(min_x),.I_max_x(max_x),.I_min_y(min_y),.I_max_y(max_y),
  .O_detected(detected),.O_motion(motion),.O_intrusion(intrusion));
 task frame;
  input[19:0] roi;
  begin
   @(negedge clk);roi_pixels=roi;frame_done=1;
   @(posedge clk);#1;
   @(negedge clk);frame_done=0;
  end
 endtask
 initial begin
  repeat(2)@(posedge clk);@(negedge clk);rst_n=1;
  frame(2);if(intrusion||motion)$fatal(1,"first static frame alarmed");
  frame(2);if(intrusion)$fatal(1,"second static frame alarmed");
  frame(2);if(!intrusion||!detected||motion)$fatal(1,"third static frame did not alarm");
  frame(0);if(intrusion)$fatal(1,"bounding box overlap caused false alarm");
  frame(2);frame(2);frame(2);if(!intrusion)$fatal(1,"repeat entry did not alarm");
  @(negedge clk);armed=0;@(posedge clk);#1;if(intrusion)$fatal(1,"disarm did not clear");
  @(negedge clk);armed=1;min_x=430;max_x=460;
  frame(2);if(intrusion||!motion)$fatal(1,"motion must be independent of ROI confirmation");
  frame(2);frame(2);if(!intrusion)$fatal(1,"rearmed static target did not alarm");
  $display("tb_motion_intrusion PASS");$finish;
 end
endmodule
