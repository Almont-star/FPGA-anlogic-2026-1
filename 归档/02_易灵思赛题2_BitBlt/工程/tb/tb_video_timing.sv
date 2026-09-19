`timescale 1ns/1ps
module tb_video_timing;
 reg clk=0,resetn=0;wire hs,vs,de,vblank;wire [9:0]x,y;integer active=0,cycles=0,errors=0;
 always #5 clk=~clk;
 video_timing_640x480 dut(.pixel_clk(clk),.resetn(resetn),.hsync(hs),.vsync(vs),.de(de),.vblank(vblank),.x(x),.y(y));
 always @(posedge clk) if(resetn) begin cycles=cycles+1;if(de)active=active+1;if(cycles==420000)begin
   if(active!=640*480)begin $display("FAIL active=%0d",active);errors=errors+1;end
   if(errors==0)$display("VIDEO 640x480 TIMING PASS");else $fatal(1,"video errors");$finish;
 end end
 initial begin repeat(2)@(posedge clk);resetn=1;end
endmodule
