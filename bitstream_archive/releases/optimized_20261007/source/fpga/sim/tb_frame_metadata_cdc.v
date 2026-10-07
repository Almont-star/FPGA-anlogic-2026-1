`timescale 1ns/1ps
module tb_frame_metadata_cdc;
 reg sc=0,dc=0,sr=0,dr=0,pub=0;reg[15:0]payload=0;wire valid;wire[15:0]snap;always#5 sc=~sc;always#7 dc=~dc;
 frame_metadata_cdc #(.WIDTH(16))dut(.I_src_clk(sc),.I_src_rst_n(sr),.I_publish(pub),.I_src_payload(payload),.I_dst_clk(dc),.I_dst_rst_n(dr),.O_dst_valid(valid),.O_dst_payload(snap));
 initial begin repeat(2)@(posedge sc);sr=1;dr=1;@(negedge sc);payload=16'ha55a;pub=1;@(negedge sc);pub=0;repeat(5)@(posedge dc);if(!valid||snap!==16'ha55a)$fatal(1,"CDC snapshot mismatch");$display("tb_frame_metadata_cdc PASS");$finish;end
endmodule
