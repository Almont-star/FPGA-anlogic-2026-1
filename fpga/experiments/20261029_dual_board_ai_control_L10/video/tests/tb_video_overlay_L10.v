`timescale 1ns/1ps
module tb_video_overlay_L10 #(
 parameter SRC_HALF=5,
 parameter PIX_HALF=7
);
 reg src=0,clk=0,rst=0,vs=0,hs=0,de=0;
 always #(SRC_HALF) src=~src;
 always #(PIX_HALF) clk=~clk;
 reg enable=0,manual=0,fresh=0,valid=0,stale=0,warning=0;
 reg [31:0] epoch=0,fid=0,pfid=0,ms=0,cap=0,tx=0,wait_cycles=0,interval_cycles=0;
 reg [15:0] age=0;
 reg [2:0] control=0,state=0,flags=0;
 reg [1:0] identity=0;
 reg [10:0] bx=0,bw=0;
 reg [9:0] by=0,bh=0;
 wire [23:0] pixel;
 wire ov,oh,od;
 cnn_roi_overlay #(.CONTROLLED(1)) dut(
  .I_src_clk(src),.I_src_rst_n(rst),.I_fresh(fresh),.I_display_valid(valid),.I_stale(stale),
  .I_state(state),.I_identity(identity),.I_warning(warning),.I_x(bx),.I_y(by),.I_width(bw),.I_height(bh),
  .I_inference_ms(ms),.I_age_ms(age),.I_frame_id(fid),.I_perf_frame_id(pfid),
  .I_capture_cycles(cap),.I_tx_cycles(tx),.I_wait_cycles(wait_cycles),.I_interval_cycles(interval_cycles),.I_perf_flags(flags),
  .I_ai_enable(enable),.I_mode_epoch(epoch),.I_control_state(control),.I_result_manual(manual),
  .I_clk(clk),.I_rst_n(rst),.I_vsync(vs),.I_hsync(hs),.I_de(de),.I_data(24'h123456),
  .O_vsync(ov),.O_hsync(oh),.O_de(od),.O_data(pixel));

 reg [321:0] last_displayed=0;
 reg [32:0] last_mode=0;
 reg prior_vs=0;
 integer same_sof=0;
 always @(posedge clk)begin
  if(rst && vs && !dut.vs_d && dut.mode_pending && dut.request_sync!=dut.ack_toggle)same_sof=same_sof+1;
  #1;
  if(rst)begin
   if((dut.displayed!==last_displayed || {dut.display_enable,dut.display_epoch}!==last_mode) && !(vs && !prior_vs))
    $fatal(1,"visible state changed away from SOF");
   if(dut.display_valid && dut.result_epoch!==dut.display_epoch)$fatal(1,"visible obsolete result");
   if(dut.display_valid && dut.result_frame==101)check_a;
   if(dut.display_valid && dut.result_frame==202 && !dut.stale)check_b;
   if(ov!==vs || oh!==hs || od!==de)$fatal(1,"video timing is not a one-register passthrough");
  end
  last_displayed=dut.displayed;last_mode={dut.display_enable,dut.display_epoch};prior_vs=vs;
 end
 reg [321:0] held_normal;
 reg [32:0] held_mode;
 reg hold_normal,hold_mode;
 always @(posedge src)begin
  held_normal=dut.mailbox;held_mode=dut.mode_mailbox;
  hold_normal=rst && dut.ack_sync!=dut.request_toggle;
  hold_mode=rst && dut.mode_ack_sync!=dut.mode_request_toggle;
  #1;
  if(hold_normal && held_normal!==dut.mailbox)$fatal(1,"normal payload not held until ACK");
  if(hold_mode && held_mode!==dut.mode_mailbox)$fatal(1,"fast payload not held until ACK");
 end
 task sof;begin
  @(negedge clk);vs=1;repeat(2)@(negedge clk);vs=0;repeat(4)@(negedge clk);
 end endtask
 task frame;begin repeat(60)@(negedge clk);repeat(40)@(negedge src);sof;end endtask
 task settle;begin frame;frame;frame;end endtask
 task clear_result;begin
  fresh=0;valid=0;stale=0;state=0;identity=0;warning=0;bx=0;by=0;bw=0;bh=0;
  ms=0;age=0;fid=0;pfid=0;cap=0;tx=0;wait_cycles=0;interval_cycles=0;flags=0;manual=0;
 end endtask
 task result_a;begin
  fresh=1;valid=1;stale=0;state=1;identity=1;warning=0;bx=100;by=220;bw=30;bh=40;
  ms=1234;age=345;fid=101;pfid=101;cap=11;tx=22;wait_cycles=33;interval_cycles=44;flags=3;manual=0;
 end endtask
 task result_b;begin
  fresh=1;valid=1;stale=0;state=1;identity=2;warning=1;bx=300;by=220;bw=35;bh=40;
  ms=5678;age=987;fid=202;pfid=202;cap=55;tx=66;wait_cycles=77;interval_cycles=88;flags=1;manual=1;
 end endtask
 task sample;input [10:0] sx;input [9:0] sy;input [23:0] expected;begin
  @(negedge clk);force dut.x=sx;force dut.y=sy;de=1;hs=1;
  @(posedge clk);#2;
  if(pixel!==expected)$fatal(1,"pixel %0d,%0d got %h expected %h",sx,sy,pixel,expected);
  @(negedge clk);de=0;hs=0;release dut.x;release dut.y;
 end endtask
 integer scan_x,scan_y;
 task hidden;begin
  sample(100,220,24'h123456);sample(300,220,24'h123456);
  sample(24,78,24'h123456);sample(24,96,24'h123456);sample(24,114,24'h123456);
  sample(24,132,24'h123456);sample(24,150,24'h123456);sample(24,168,24'h123456);sample(24,186,24'h123456);
  // Scan complete glyph rows so each text/HUD layer has lit pixels under test.
  for(scan_y=78;scan_y<200;scan_y=scan_y+6)
   for(scan_x=24;scan_x<504;scan_x=scan_x+2)sample(scan_x,scan_y,24'h123456);
 end endtask
 task check_a;begin
  if(!dut.display_valid || dut.result_frame!==101 || dut.perf_frame!==101 || dut.identity!==1 || dut.bx!==100 ||
     dut.infer_digits!==20'h01234 || dut.age_digits!==20'h00345 || dut.cap_cycles!==11 || dut.result_manual!==0)
   $fatal(1,"torn AUTO result");
 end endtask
 task check_b;begin
  if(!dut.display_valid || dut.result_frame!==202 || dut.perf_frame!==202 || dut.identity!==2 || dut.bx!==300 ||
     dut.infer_digits!==20'h05678 || dut.age_digits!==20'h00987 || dut.cap_cycles!==55 || dut.result_manual!==1)
   $fatal(1,"torn KEY result");
 end endtask

 integer phase;
 initial begin
  repeat(4)@(negedge clk);repeat(4)@(negedge src);rst=1;
  if($bits(dut.mailbox)!=322 || $bits(dut.mode_mailbox)!=33)$fatal(1,"interface payload widths");
  result_a;settle;
  if(dut.display_enable)$fatal(1,"controlled reset must default OFF");
  hidden;

  @(negedge src);clear_result;enable=1;epoch=1;
  wait(dut.desired_mode=={1'b1,32'd1});
  repeat(8)@(negedge src);
  if(dut.mode_ack_sync!=dut.mode_request_toggle)$fatal(1,"fast ACK waited for SOF");
  if(dut.display_enable)$fatal(1,"enable changed midframe");
  sof;settle;
  if(!dut.display_enable || dut.display_valid || dut.fresh || dut.perf_flags || dut.state ||
     dut.status_text!=="AI WAIT                       ")$fatal(1,"ON must wait for current epoch result");
  sample(100,220,24'h123456);
  @(negedge src);result_a;settle;check_a;sample(100,220,24'h20ff40);
  if(dut.control_text!=="AUTO                          " || dut.source_text!=="SRC:AUTO                      ")$fatal(1,"AUTO labels");
  @(negedge src);control=1;settle;check_a;
  if(dut.control_text!=="KEY CAPTURE                   ")$fatal(1,"capture label");
  @(negedge src);control=2;settle;check_a;
  if(dut.control_text!=="KEY QUEUED                    " || dut.source_text!=="SRC:AUTO                      ")$fatal(1,"queued request relabeled AUTO result");
  sample(24,78,24'h20ff40);
  // Conversion snapshots request state and result source with the identity/BCD tuple.
  @(negedge src);wait(!dut.digit_busy);@(negedge src);result_b;control=3;
  settle;check_b;
  if(dut.control_text!=="KEY RUNNING                   " || dut.source_text!=="SRC:KEY                       ")$fatal(1,"running/source labels");
  sample(88,186,24'hff3030);
  @(negedge src);control=2;settle;check_b;
  if(dut.source_text!=="SRC:KEY                       ")$fatal(1,"queued request changed completed KEY source");

  // Leave an old ordinary result outstanding and a conversion in progress.
  @(negedge src);result_a;
  wait(dut.request_sync!=dut.ack_toggle && dut.mailbox[321:290]==1);
  wait(dut.digit_busy && dut.digit_step==7);
  @(negedge src);enable=0;epoch=2;clear_result;
  wait(dut.desired_mode=={1'b0,32'd2});
  repeat(8)@(negedge clk);
  if(dut.request_sync!=dut.ack_toggle && dut.mailbox[321:290]==1)$fatal(1,"obsolete ordinary payload not ACKed without SOF");
  if(!dut.display_enable || dut.result_frame!==202)$fatal(1,"OFF changed visible tuple midframe");
  sample(300,220,24'hff3030);sof;
  if(dut.display_enable || dut.display_valid || dut.perf_flags)$fatal(1,"OFF did not clear at SOF");
  hidden;
  @(negedge src);enable=1;epoch=3;control=0;
  wait(dut.desired_mode=={1'b1,32'd3});sof;settle;
  if(dut.display_valid || dut.identity || dut.perf_flags || dut.result_manual || dut.fresh || dut.stale || dut.state ||
     dut.status_text!=="AI WAIT                       ")$fatal(1,"old BCD/mailbox resurrected on ON");
  sample(100,220,24'h123456);sample(300,220,24'h123456);

  // Fast mode and obsolete ordinary payload recognized on exactly the same SOF.
  @(negedge src);result_a;settle;check_a;
  @(negedge src);result_b;
  wait(dut.request_sync!=dut.ack_toggle);
  @(negedge src);enable=0;epoch=4;clear_result;
  wait(dut.mode_request_sync!=dut.mode_ack_toggle);
  sof;
  if(dut.display_enable || dut.displayed!==0 || dut.display_epoch!==4 || same_sof==0)$fatal(1,"mode lost same-SOF arbitration");
  hidden;

  // OFF/ON received between SOFs still invalidates the old result by epoch.
  @(negedge src);enable=1;epoch=5;
  wait(dut.desired_mode=={1'b1,32'd5});sof;settle;
  @(negedge src);result_b;control=3;settle;check_b;
  @(negedge src);enable=0;epoch=6;clear_result;
  wait(dut.desired_mode=={1'b0,32'd6});
  @(negedge src);enable=1;epoch=7;control=2;
  wait(dut.desired_mode=={1'b1,32'd7});
  check_b;sof;
  if(!dut.display_enable || dut.displayed!==0 || dut.display_epoch!==7)$fatal(1,"between-SOF OFF/ON revived result");
  settle;
  if(dut.display_valid || dut.perf_flags || dut.source_text!=="SRC:AUTO                      ")$fatal(1,"WAIT retained result source/performance");
  @(negedge src);result_b;control=2;settle;check_b;
  // Fresh/LAST semantics remain supplied by the existing retention controller.
  @(negedge src);fresh=0;stale=1;age=2345;settle;
  if(dut.status_text!=="LAST wangyao                  " || dut.age_digits!==20'h02345 || !dut.result_manual)$fatal(1,"LAST/source tuple");
  sample(300,224,24'hffbf00);sample(300,216,24'h123456);
  @(negedge src);clear_result;settle;
  if(dut.display_valid || dut.stale || dut.perf_flags || dut.status_text!=="AI WAIT                       ")$fatal(1,"expiry clear");
  // Sweep every BCD shift, including its publication edge. OFF and ON are
  // consecutive source cycles, while the fast mailbox can still be busy.
  for(phase=0;phase<17;phase=phase+1)begin
   @(negedge src);result_b;control=2;settle;check_b;
   wait(dut.digit_busy && dut.digit_step==phase);
   @(negedge src);enable=0;epoch=epoch+1;clear_result;
   @(negedge src);enable=1;epoch=epoch+1;control=2;
   wait(dut.desired_mode=={1'b1,epoch});
   check_b;sof;
   if(dut.displayed!==0 || dut.display_epoch!==epoch)$fatal(1,"BCD phase %0d did not invalidate",phase);
   settle;
   if(dut.display_valid || dut.fresh || dut.stale || dut.identity || dut.perf_flags || dut.state ||
      dut.status_text!=="AI WAIT                       ")$fatal(1,"BCD phase %0d resurrected old payload",phase);
  end
  rst=0;repeat(3)@(negedge clk);
  if(dut.display_enable || dut.displayed!==0)$fatal(1,"reset clear");
  $display("PASS tb_video_overlay_L10 OFF pixel passthrough, fast ACK, all 17 BCD phase/old-mailbox races, same-SOF mode priority, atomic request/source/result, fresh/LAST, frame-only visibility");
  $finish;
 end
 initial begin #10000000;$fatal(1,"L10 overlay timeout");end
endmodule
