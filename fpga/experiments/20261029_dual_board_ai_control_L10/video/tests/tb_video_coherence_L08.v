`timescale 1ns/1ps
module tb_video_coherence_L08;
 reg src=0,clk=0,rst=0,vs=0,valid=1,stale=0;
 always #5 src=~src;
 always #7 clk=~clk;
 reg [31:0] fid=1,pfid=1,ms=1234,cap=11;
 reg [15:0] age=345;
 reg [1:0] id=1;
 reg [10:0] bx=100;
 reg [2:0] state=1;
 cnn_roi_overlay dut(.I_src_clk(src),.I_src_rst_n(rst),.I_fresh(!stale),
 .I_display_valid(valid),.I_stale(stale),.I_state(state),.I_identity(id),.I_warning(1'b0),
 .I_x(bx),.I_y(10'd200),.I_width(11'd30),.I_height(10'd40),
 .I_inference_ms(ms),.I_age_ms(age),.I_frame_id(fid),.I_perf_frame_id(pfid),
 .I_capture_cycles(cap),.I_tx_cycles(32'd22),.I_wait_cycles(32'd33),.I_interval_cycles(32'd44),.I_perf_flags(3'd3),
 .I_clk(clk),.I_rst_n(rst),.I_vsync(vs),.I_hsync(1'b0),.I_de(1'b0),.I_data(24'd0),
 .O_vsync(),.O_hsync(),.O_de(),.O_data());
 reg [285:0] last_displayed;
 reg previous_vs=0;
 always @(posedge clk)begin
  #1;
  if(rst && dut.displayed!==last_displayed && !(vs && !previous_vs))
   $fatal(1,"display changed away from video frame boundary");
  last_displayed=dut.displayed;previous_vs=vs;
 end
 task frame;begin
  repeat(70)@(negedge clk);vs=1;repeat(2)@(negedge clk);vs=0;repeat(6)@(negedge clk);
 end endtask
 task check_tuple;begin
  if(dut.display_valid)begin
   case(dut.result_frame)
    1:if(dut.identity!==1 || dut.bx!==100 || dut.infer_digits!==20'h01234 || dut.age_digits!==20'h00345 || dut.cap_cycles!==11)
       $fatal(1,"torn tuple A");
    2:if(dut.identity!==2 || dut.bx!==300 || dut.infer_digits!==20'h05678 || dut.age_digits!==20'h00987 || dut.cap_cycles!==55)
       $fatal(1,"torn tuple B");
    default:$fatal(1,"unexpected result frame");
   endcase
   if(dut.result_frame!==dut.perf_frame)$fatal(1,"mismatched timing frame");
  end
 end endtask
 initial begin
  repeat(4)@(negedge src);rst=1;
  // Switch source fields halfway through BCD conversion. Mailbox must publish
  // either the entire old tuple or the entire new tuple, never a mixture.
  repeat(7)@(negedge src);fid=2;pfid=2;id=2;bx=300;ms=5678;age=987;cap=55;
  frame;check_tuple;frame;check_tuple;
  if(dut.result_frame!==2)$fatal(1,"new result not published");
  // A new result waits for its own completed video performance record.
  fid=3;id=3;bx=500;ms=9999;age=0;cap=77;
  frame;frame;
  if(dut.result_frame!==2)$fatal(1,"identity paired with old timing");
  // Clearing is never blocked by the absent/mismatched timing record.
  valid=0;state=3;
  frame;frame;
  if(dut.display_valid || dut.state!==3)$fatal(1,"quality clear blocked");
  rst=0;repeat(3)@(negedge clk);
  if(dut.displayed!==0)$fatal(1,"reset did not clear display");
  $display("PASS tb_video_coherence_L08 atomic BCD/identity/bbox/perf, frame boundary, clear/reset");$finish;
 end
 initial begin #1000000;$fatal(1,"timeout");end
endmodule
