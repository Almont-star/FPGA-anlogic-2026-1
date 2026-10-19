`timescale 1ns/1ps
// Boundary-status model: flags are independently driven to cover the exact
// attempted-transfer predicates. It does not model async FIFO timing or DDR.
module w128_d512_fifo(
 input rst,clkw,we,input [127:0]di,output afull,full_flag,output [8:0]wrusedw,
 input clkr,re,output [127:0]dout,output [8:0]rdusedw,output valid,empty_flag,aempty);
 reg full_test=0,empty_test=0;
 reg [8:0] write_count_test=511,read_count_test=0;
 assign full_flag=full_test;assign afull=full_test;
 assign empty_flag=empty_test;assign aempty=empty_test;
 assign wrusedw=write_count_test;assign rdusedw=read_count_test;
 assign dout=128'h1234;assign valid=re&&!empty_flag&&!rst;
endmodule

module tb_fifo_probe;
 reg clk=0,rst=1,camera_valid=0,ddr_ready=0,ddr_valid=0,display_read=0;
 wire camera_over,ddr_under,ddr_over,display_under;
 wire [3:0] faults={display_under,ddr_over,ddr_under,camera_over};
 integer checks=0;
 always #5 clk=~clk;
 video_in vin(.I_rst_n(rst),.I_camera_clk(clk),.I_camera_frame_start(1'b0),
 .I_camera_valid(camera_valid),.I_camera_data(128'b0),.I_mipi_rx_error(1'b0),.I_ddr_clk(clk),
 .I_display_pause(1'b0),.I_video_out_rd_busy(1'b0),.I_ddr_user_ready(ddr_ready),
 .O_camera_fifo_overflow_sticky(camera_over),.O_ddr_fifo_underflow_sticky(ddr_under));
 video_out vout(.I_rst_n(rst),.I_ddr_clk(clk),.I_video_in_wr_busy(1'b0),.I_video_out_rp(2'b0),
 .I_ddr_user_ready(1'b0),.I_ddr_user_rd_valid(ddr_valid),.I_ddr_user_rd_data(128'b0),
 .I_dsi_clk(clk),.I_video_vsync(1'b0),.I_video_rd_en(display_read),
 .O_ddr_fifo_overflow_sticky(ddr_over),.O_display_fifo_underflow_sticky(display_under));
 task check(input [3:0] expected,input [255:0] label);
 begin #1;checks=checks+1;if(faults!==expected)$fatal(1,"%0s expected=%b actual=%b",label,expected,faults);end
 endtask
 task tick;begin @(posedge clk);#1;end endtask
 task clear;
 begin
  @(negedge clk);rst=0;camera_valid=0;ddr_ready=0;ddr_valid=0;display_read=0;
  vin.U_w128_d512_fifo.full_test=0;vin.U_w128_d512_fifo.empty_test=0;
  vin.U_w128_d512_fifo.read_count_test=0;
  vout.U_w128_d512_fifo.full_test=0;vout.U_w128_d512_fifo.empty_test=0;
  force vin.S_fifo_rst=1'b1;force vout.S_fifo_rst=1'b1;
  tick;check(0,"global reset clears");
  @(negedge clk);rst=1;
  tick;@(negedge clk);force vin.S_fifo_rst=1'b0;force vout.S_fifo_rst=1'b0;
  repeat(3)tick;
 end endtask
 initial begin
  #1;rst=0;clear;
  // Status alone cannot assert the flags.
  @(negedge clk);
  vin.U_w128_d512_fifo.full_test=1;vin.U_w128_d512_fifo.empty_test=1;
  vout.U_w128_d512_fifo.full_test=1;vout.U_w128_d512_fifo.empty_test=1;
  repeat(5)tick;check(0,"flags without attempts ignored");
  @(negedge clk);camera_valid=1;tick;check(1,"camera write full");
  @(negedge clk);camera_valid=0;ddr_valid=1;tick;check(5,"DDR return write full");
  @(negedge clk);ddr_valid=0;display_read=1;tick;check(13,"active display read empty");
  @(negedge clk);display_read=0;
  vin.U_w128_d512_fifo.read_count_test=240;ddr_ready=1;
  repeat(4)tick;check(15,"DDR camera FIFO read empty");
  @(negedge clk);camera_valid=0;ddr_ready=0;ddr_valid=0;display_read=0;
  force vin.S_fifo_rst=1'b1;force vout.S_fifo_rst=1'b1;
  repeat(4)tick;check(15,"frame reset retains history");
  clear;
  // Full/empty transfers during intentional reset are ignored, as are
  // both local release edges. The third edge may latch a real violation.
  @(negedge clk);force vin.S_fifo_rst=1'b1;force vout.S_fifo_rst=1'b1;
  camera_valid=1;ddr_valid=1;display_read=1;
  vin.U_w128_d512_fifo.full_test=1;vin.U_w128_d512_fifo.empty_test=1;
  vout.U_w128_d512_fifo.full_test=1;vout.U_w128_d512_fifo.empty_test=1;
  repeat(4)tick;check(0,"reset window ignored");
  @(negedge clk);force vin.S_fifo_rst=1'b0;force vout.S_fifo_rst=1'b0;
  tick;check(0,"first release edge ignored");
  tick;check(0,"second release edge ignored");
  tick;check(5,"third release edge qualifies writes");
  clear;
  // Successful transfers do not assert sticky history.
  @(negedge clk);camera_valid=1;ddr_valid=1;display_read=1;
  vin.U_w128_d512_fifo.read_count_test=240;ddr_ready=1;
  repeat(8)tick;check(0,"normal transfer predicates clean");
  $display("PASS fifo probe checks=%0d",checks);$finish;
 end
endmodule
