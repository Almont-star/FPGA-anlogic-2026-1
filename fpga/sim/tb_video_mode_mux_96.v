`timescale 1ns/1ps
module tb_video_mode_mux_96;
 reg clk=0,rst_n=0,last=0,user=0,valid=0;reg[1:0]mode=0;reg[95:0]data=0;wire[95:0]out;wire ol,ou,ov;always#5 clk=~clk;
 video_mode_mux_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(2))dut(.I_clk(clk),.I_rst_n(rst_n),.I_mode(mode),.I_tdata(data),.I_tlast(last),.I_tuser(user),.I_tvalid(valid),.O_tdata(out),.O_tlast(ol),.O_tuser(ou),.O_tvalid(ov));
 initial begin repeat(2)@(posedge clk);rst_n=1;@(negedge clk);mode=2'd1;data={4{24'hff0000}};user=1;valid=1;@(negedge clk);user=0;last=1;@(posedge clk);if(!ov||out[23:0][23:16]!==out[23:0][15:8])$fatal(1,"gray selection failed");$display("tb_video_mode_mux_96 PASS");$finish;end
endmodule
