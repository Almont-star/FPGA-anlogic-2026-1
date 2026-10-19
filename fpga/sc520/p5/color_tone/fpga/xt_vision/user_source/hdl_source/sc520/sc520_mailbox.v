// Module: frame_metadata_cdc; lossless one-entry frame metadata mailbox.
// Async reset also initializes a mailbox whose camera source clock is stopped.
// Contract: source holds payload until acknowledge; destination snapshot changes atomically per publish.
// Resources: WIDTH holding flops plus two-bit synchronizers. TODO(½×¶Î3): prove with TD CDC report.
module sc520_mailbox #(parameter integer WIDTH=96)(
 input wire I_src_clk,I_src_rst_n,input wire I_publish,input wire[WIDTH-1:0]I_src_payload,
 input wire I_dst_clk,I_dst_rst_n,output reg O_dst_valid,output reg[WIDTH-1:0]O_dst_payload);
 reg[WIDTH-1:0]S_hold;reg S_req_toggle,S_busy,S_ack_dst;reg S_ack_s1,S_ack_s2;reg S_req_d1,S_req_d2,S_req_seen;
 always@(posedge I_src_clk or negedge I_src_rst_n)begin
  if(!I_src_rst_n)begin S_hold<=0;S_req_toggle<=0;S_busy<=0;S_ack_s1<=0;S_ack_s2<=0;end
  else begin S_ack_s1<=S_ack_dst;S_ack_s2<=S_ack_s1;if(S_busy&&(S_ack_s2==S_req_toggle))S_busy<=0;
   if(I_publish&&!S_busy)begin S_hold<=I_src_payload;S_req_toggle<=~S_req_toggle;S_busy<=1;end end
 end
 always@(posedge I_dst_clk or negedge I_dst_rst_n)begin
  if(!I_dst_rst_n)begin S_req_d1<=0;S_req_d2<=0;S_req_seen<=0;S_ack_dst<=0;O_dst_valid<=0;O_dst_payload<=0;end
  else begin S_req_d1<=S_req_toggle;S_req_d2<=S_req_d1;if(S_req_d2!=S_req_seen)begin O_dst_payload<=S_hold;O_dst_valid<=1;S_req_seen<=S_req_d2;S_ack_dst<=S_req_d2;end end
 end
endmodule
