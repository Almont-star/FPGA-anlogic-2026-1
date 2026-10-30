`timescale 1ns/1ps
module tb_video_overlay_v4;
 reg stale=0,display_valid=0;
 reg clk=0,src=0,rst=0,fresh=0,warning=0,vs=0,de=0;always#5 src=~src;always#7 clk=~clk;
 reg[2:0]state=0;reg[1:0]id=0;reg[10:0]bx=100,bw=30;reg[9:0]by=200,bh=40;
 reg[31:0]ms=1234;reg[15:0]age=345;wire[23:0]pixel;wire ov,oh,od;
 cnn_roi_overlay dut(.I_src_clk(src),.I_src_rst_n(rst),.I_fresh(fresh),.I_display_valid(display_valid || fresh),.I_stale(stale),.I_state(state),.I_identity(id),.I_warning(warning),
 .I_x(bx),.I_y(by),.I_width(bw),.I_height(bh),.I_inference_ms(ms),.I_age_ms(age),.I_frame_id(32'd0),.I_perf_frame_id(32'd0),.I_perf_flags(3'd1),.I_capture_cycles(32'd0),.I_tx_cycles(32'd0),.I_wait_cycles(32'd0),.I_interval_cycles(32'd0),
 .I_clk(clk),.I_rst_n(rst),.I_vsync(vs),.I_hsync(1'b0),.I_de(de),.I_data(24'h123456),.O_vsync(ov),.O_hsync(oh),.O_de(od),.O_data(pixel));
 task frame;begin
  repeat(70)@(negedge clk);vs=1;repeat(2)@(negedge clk);vs=0;repeat(6)@(negedge clk);
 end endtask
 task sample;input[10:0]x;input[9:0]y;input[23:0]expected;begin
  force dut.x=x;force dut.y=y;de=1;@(posedge clk);#1;
  if(!od||pixel!==expected)$fatal(1,"pixel %0d,%0d got %h expected %h",x,y,pixel,expected);
  @(negedge clk);de=0;release dut.x;release dut.y;
 end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;fresh=1;state=1;id=1;
  frame;frame;
  if(dut.status_text!=="AI ai_test NORMAL             ")$fatal(1,"name A");
  if(dut.infer_digits!==20'h01234||dut.age_digits!==20'h00345)$fatal(1,"BCD %h %h",dut.infer_digits,dut.age_digits);
  sample(100,200,24'h20ff40);sample(102,220,24'h20ff40);sample(103,220,24'h123456);
  sample(129,239,24'h20ff40);sample(130,239,24'h123456);sample(129,240,24'h123456);
  warning=1;id=2;bx=300;repeat(80)@(negedge clk);
  sample(100,200,24'h20ff40);sample(300,200,24'h123456);
  frame;sample(300,200,24'hff3030);sample(100,200,24'h123456);
  if(dut.status_text!=="AI wangyao WARN               ")$fatal(1,"name B");
  id=3;frame;frame;if(dut.status_text!=="AI zhoujinhao WARN            ")$fatal(1,"name C");
  state=2;id=0;frame;frame;sample(300,200,24'hff3030);
  fresh=0;display_valid=1;stale=1;id=2;state=1;age=2345;frame;frame;
  if(dut.status_text!=="LAST wangyao                  " || dut.age_digits!==20'h02345)$fatal(1,"LAST and receive age");
  sample(300,224,24'hffbf00);sample(300,216,24'h123456);
  sample(312,200,24'h123456);sample(320,200,24'hffbf00);
  stale=0;display_valid=0;fresh=1;
  state=0;warning=0;frame;frame;sample(300,200,24'h123456);
  if(dut.status_text!=="AI NO FACE                    ")$fatal(1,"no face text");
  state=3;frame;frame;if(dut.status_text!=="AI QUALITY                    ")$fatal(1,"quality text");
  state=4;frame;frame;if(dut.status_text!=="AI MODEL ERROR                ")$fatal(1,"fault text");
  state=6;frame;frame;if(dut.status_text!=="AI INFERENCE ERROR            ")$fatal(1,"inference text");
  state=1;id=1;fresh=0;frame;frame;sample(300,200,24'h123456);
  if(dut.status_text!=="AI WAIT                       ")$fatal(1,"stale text");
  state=5;frame;frame;if(dut.status_text!=="AI LINK ERROR                 ")$fatal(1,"link text");
  ms=32'hffffffff;age=65535;frame;frame;
  if(dut.infer_digits!==20'h99999||dut.age_digits!==20'h65535)$fatal(1,"BCD saturation");
  $display("PASS tb_video_overlay_v4 full names, colors, CDC frame boundary, expiry, BCD");$finish;
 end
 initial begin#1000000;$fatal(1,"timeout");end
endmodule

