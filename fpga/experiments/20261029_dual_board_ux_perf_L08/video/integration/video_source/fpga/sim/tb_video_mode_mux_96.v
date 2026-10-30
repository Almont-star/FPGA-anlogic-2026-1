`timescale 1ns/1ps
module tb_video_mode_mux_96;
 reg clk=0,rst_n=0,last=0,user=0,valid=0;
 reg[1:0]mode=0;
 reg[95:0]data=0;
 wire[95:0]out;
 wire ol,ou,ov;
 wire[3:0]mask;
 always #5 clk=~clk;
 red_mask_96 classifier(.I_tdata(data),.I_preset(2'd1),.O_mask(mask));

 video_mode_mux_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(2)) dut(
  .I_clk(clk),.I_rst_n(rst_n),.I_mode(mode),.I_style(3'd0),.I_red_mask(mask),.I_tdata(data),
  .I_tlast(last),.I_tuser(user),.I_tvalid(valid),
  .O_tdata(out),.O_tlast(ol),.O_tuser(ou),.O_tvalid(ov));

 task sof_without_pixel(input[1:0]next_mode);
 begin
  @(negedge clk);mode=next_mode;user=1;valid=0;last=0;
  @(negedge clk);user=0;valid=1;data={4{24'hff0000}};
  @(negedge clk);
 end
 endtask

 initial begin
  repeat(2)@(negedge clk);rst_n=1;
  sof_without_pixel(2'd1);
  @(posedge clk);#1;
  if(ov!==1'b1||out!=={4{24'h3f3f3f}})
   $fatal(1,"gray mode did not reach video output after separate SOF");

  sof_without_pixel(2'd3);
  @(posedge clk);#1;
  if(ov!==1'b1||out!=={4{24'h20ff20}})
   $fatal(1,"M3 classified red pixels were not filled green");
  @(negedge clk);data={24'hff0000,24'h00ff00,24'h0000ff,24'hffffff};
  repeat(2)@(posedge clk);#1;
  if(out!=={24'h20ff20,24'h7f7f7f,24'h3f3f3f,24'hfdfdfd})
   $fatal(1,"M3 lane order or grayscale background incorrect: %h",out);
  sof_without_pixel(2'd2);
  @(posedge clk);#1;
  if(ov!==1'b1||out[23:0]!==24'h000000)
   $fatal(1,"edge mode did not reach video output after separate SOF");

  $display("tb_video_mode_mux_96 PASS");
  $finish;
 end
endmodule
