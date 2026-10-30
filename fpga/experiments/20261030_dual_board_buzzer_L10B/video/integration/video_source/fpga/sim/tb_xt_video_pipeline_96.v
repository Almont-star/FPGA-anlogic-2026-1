`timescale 1ns/1ps
module tb_xt_video_pipeline_96;
 reg clk=0,rst_n=0,last=0,user=0,valid=0;reg[1:0]mode=0,preset=1;reg[95:0]data=0;wire[95:0]out;wire ol,ou,ov,done,hit;wire[19:0]pixels,roi_pixels;wire[11:0]x0,x1,y0,y1;always#5 clk=~clk;
 xt_video_pipeline_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(2),.MIN_RED_PIXELS(1),.MIN_BOX_SIZE(1),.ROI_X0(0),.ROI_X1(3),.ROI_Y0(0),.ROI_Y1(1))dut(.I_clk(clk),.I_rst_n(rst_n),.I_mode(mode),.I_style(3'd0),.I_enhance(1'b0),.I_preset(preset),.I_tdata(data),.I_tlast(last),.I_tuser(user),.I_tvalid(valid),.O_tdata(out),.O_tlast(ol),.O_tuser(ou),.O_tvalid(ov),.O_frame_done(done),.O_target_valid(hit),.O_pixel_count(pixels),.O_roi_pixel_count(roi_pixels),.O_min_x(x0),.O_max_x(x1),.O_min_y(y0),.O_max_y(y1));
 initial begin repeat(2)@(negedge clk);rst_n=1;@(negedge clk);data={4{24'hff0000}};user=1;valid=1;@(negedge clk);user=0;last=1;@(negedge clk);last=0;@(negedge clk);last=1;@(posedge clk);#1;if(!done||!hit||roi_pixels!=8)$fatal(1,"pipeline metadata failed: done=%b hit=%b pixels=%d roi=%d",done,hit,pixels,roi_pixels);@(negedge clk);valid=0;$display("tb_xt_video_pipeline_96 PASS");$finish;end
endmodule
