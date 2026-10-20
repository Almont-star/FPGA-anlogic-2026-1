module raw_warning_probe (
 input wire I_clk,I_rst_n,input wire [39:0] I_tdata,
 input wire I_tvalid,I_tuser,I_tlast,input wire [9:0] I_tdest,
 output wire [39:0] O_tdata,output wire O_tvalid,O_tuser,O_tlast,
 output wire [9:0] O_tdest
);
 xt_raw_horizontal_denoise_4 #(.BYPASS(0),.RANGE(8)) u_filter (
 .I_clk(I_clk),.I_rst_n(I_rst_n),.I_tdata(I_tdata),.I_tvalid(I_tvalid),
 .I_tuser(I_tuser),.I_tlast(I_tlast),.I_tdest(I_tdest),.O_tdata(O_tdata),
 .O_tvalid(O_tvalid),.O_tuser(O_tuser),.O_tlast(O_tlast),.O_tdest(O_tdest));
endmodule