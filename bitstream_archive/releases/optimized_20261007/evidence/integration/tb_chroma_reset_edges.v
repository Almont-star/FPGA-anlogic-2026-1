`timescale 1ns/1ps
// Actual wrapper reset wiring, including pulses missed by the pixel clock.
module tb_chroma_reset_edges;
 reg clk=0,rst=0;
 reg [23:0] pixel=24'h505050;
 reg [23:0] queue[0:1658];
 integer age=0,ticks=0,checks=0,releases=0,phase,i,qi,ci;
 reg pending_reset=1,sampled_rst=0;
 design_top_wrapper dut(.I_sys_clk(clk),.I_rst_n(rst),.I_key_n(4'hf),
  .I_sw1(1'b1),.I_sw4(1'b1));
 always #7 clk=~clk;
 // Record even pulses missed by the pixel clock. Apply the flush at its next
 // sampling edge: the core's synchronous outputs do not change mid-cycle.
 always @(negedge rst) pending_reset=1;
 always @(posedge clk) begin
  if(pending_reset)begin age=0;ticks=0;pending_reset=0;end
  sampled_rst=rst;
  if(!sampled_rst || age<2) begin
   ticks=0;
   for(qi=0;qi<1659;qi=qi+1)queue[qi]=0;
   #1;
   if(dut.S_detail_de!==0 || dut.S_detail_data!==0 || dut.S_detail_vsync!==0)
    $fatal(1,"reset/warmup output leaked");
   if(!sampled_rst)begin
    age=0;
    if(dut.S_chroma_reset_release!==0)$fatal(1,"asynchronous reset missing");
   end else begin
    if(dut.S_chroma_reset_release!==(age==0?2'b01:2'b11))
     $fatal(1,"release phase mismatch");
    age=age+1;releases=releases+1;
   end
  end else begin
   qi=ticks%1659;queue[qi]=pixel;ci=(ticks-1658)%1659;
   #1;
   // No SOF is ever sent: filtering must remain disabled after every reset.
   if(ticks>=1658)begin
    if(dut.S_detail_de!==1 || dut.S_detail_data!==queue[ci])
     $fatal(1,"accepted-stream delay mismatch phase=%0d tick=%0d",phase,ticks);
    checks=checks+1;
   end else if(dut.S_detail_de!==0)$fatal(1,"old ring DE leaked");
   ticks=ticks+1;
  end
 end
 initial begin
  force dut.S_hdmi_pixel_clk=clk;force dut.S_csi_rx_clk=clk;
  force dut.S_pll_lock=rst;
  force dut.S_hdmi_out_vsync=1'b0;force dut.S_hdmi_out_hsync=1'b0;
  force dut.S_hdmi_out_de=1'b1;force dut.S_hdmi_out_data=pixel;
  repeat(4)@(negedge clk);rst=1;
  repeat(2000)@(negedge clk);
  for(phase=0;phase<8;phase=phase+1)begin
   @(negedge clk);#(phase+0.25);rst=0;
   #1;
   if(dut.S_chroma_reset_release!==0)$fatal(1,"short pulse not asynchronously captured");
   pixel={3{8'd60+phase[7:0]*8'd16}};
   // Two ns pulses can occur wholly between rising pixel-clock edges.
   #1;rst=1;
   repeat(2000)@(negedge clk);
  end
  if(checks<3000 || releases!=18)$fatal(1,"reset phase coverage incomplete");
  $display("CHROMA_RESET_EDGES_PASS checks=%0d releases=%0d phases=8",checks,releases);
  $finish;
 end
 initial begin #400000;$fatal(1,"reset edge timeout");end
endmodule
