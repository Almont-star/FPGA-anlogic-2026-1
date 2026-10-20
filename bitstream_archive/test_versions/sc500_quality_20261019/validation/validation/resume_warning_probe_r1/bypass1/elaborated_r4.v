// Verilog netlist created by Tang Dynasty v6.2.178840
// Mon Oct 19 17:09:49 2026

`timescale 1ns / 1ps
module raw_warning_probe  // top.v(1)
  (
  I_clk,
  I_rst_n,
  I_tdata,
  I_tdest,
  I_tlast,
  I_tuser,
  I_tvalid,
  O_tdata,
  O_tdest,
  O_tlast,
  O_tuser,
  O_tvalid
  );

  input I_clk;  // top.v(2)
  input I_rst_n;  // top.v(2)
  input [39:0] I_tdata;  // top.v(2)
  input [9:0] I_tdest;  // top.v(3)
  input I_tlast;  // top.v(3)
  input I_tuser;  // top.v(3)
  input I_tvalid;  // top.v(3)
  output [39:0] O_tdata;  // top.v(4)
  output [9:0] O_tdest;  // top.v(5)
  output O_tlast;  // top.v(4)
  output O_tuser;  // top.v(4)
  output O_tvalid;  // top.v(4)


  \xt_raw_horizontal_denoise_4(BYPASS=1)  u_filter (
    .I_clk(I_clk),
    .I_rst_n(I_rst_n),
    .I_tdata(I_tdata),
    .I_tdest(I_tdest),
    .I_tlast(I_tlast),
    .I_tuser(I_tuser),
    .I_tvalid(I_tvalid),
    .O_tdata(O_tdata),
    .O_tdest(O_tdest),
    .O_tlast(O_tlast),
    .O_tuser(O_tuser),
    .O_tvalid(O_tvalid));  // top.v(7)

  // synthesis translate_off
  glbl glbl();
  always @(*) begin
    glbl.gsr <= PH1P_PHY_GSR.gsr;
    glbl.gsrn <= PH1P_PHY_GSR.gsrn;
    glbl.done_gwe <= PH1P_PHY_GSR.done_gwe;
    glbl.usr_gsrn_en <= PH1P_PHY_GSR.usr_gsrn_en;
  end
  // synthesis translate_on

endmodule 

module \xt_raw_horizontal_denoise_4(BYPASS=1)   // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(2)
  (
  I_clk,
  I_rst_n,
  I_tdata,
  I_tdest,
  I_tlast,
  I_tuser,
  I_tvalid,
  O_tdata,
  O_tdest,
  O_tlast,
  O_tuser,
  O_tvalid
  );

  input I_clk;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(6)
  input I_rst_n;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(7)
  input [39:0] I_tdata;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(8)
  input [9:0] I_tdest;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(12)
  input I_tlast;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(11)
  input I_tuser;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(10)
  input I_tvalid;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(9)
  output [39:0] O_tdata;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(13)
  output [9:0] O_tdest;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(17)
  output O_tlast;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(16)
  output O_tuser;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(15)
  output O_tvalid;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(14)

  // parameter BYPASS = 1;
  // parameter RANGE = 8;
  wire [39:0] O_tdata_b;
  wire [39:0] O_tdata_b1;
  wire [39:0] O_tdata_b2;
  wire [9:0] O_tdest_b;
  wire [9:0] O_tdest_b1;
  wire [9:0] O_tdest_b2;
  wire [39:0] data_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(21)
  wire [39:0] data_stage1_b;
  wire [9:0] data_stage1_b1;
  wire [9:0] data_stage1_b10;
  wire [9:0] data_stage1_b11;
  wire [9:0] data_stage1_b12;
  wire [9:0] data_stage1_b13;
  wire [9:0] data_stage1_b2;
  wire [9:0] data_stage1_b3;
  wire [9:0] data_stage1_b4;
  wire [39:0] data_stage1_b5;
  wire [9:0] data_stage1_b6;
  wire [9:0] data_stage1_b7;
  wire [9:0] data_stage1_b8;
  wire [9:0] data_stage1_b9;
  wire [9:0] dest_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(23)
  wire [9:0] dest_stage1_b;
  wire [9:0] dest_stage1_b1;
  wire [9:0] dest_stage1_b2;
  wire [31:0] lane;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(24)
  wire [39:0] previous_word;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(19)
  wire [39:0] previous_word_b;
  wire [39:0] previous_word_b1;
  wire [39:0] previous_word_b2;
  wire O_tdata_b_n;
  wire O_tlast_n;
  wire O_tlast_n1;
  wire O_tlast_n2;
  wire O_tuser_n;
  wire O_tuser_n1;
  wire O_tvalid_n;
  wire O_tvalid_n1;
  wire have_left;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(20)
  wire have_left_n;
  wire have_left_n1;
  wire have_left_n2;
  wire have_left_n3;
  wire have_left_n4;
  wire last_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(22)
  wire last_stage1_n;
  wire last_stage1_n1;
  wire user_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(22)
  wire user_stage1_n;
  wire user_stage1_n1;
  wire valid_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(22)
  wire valid_stage1_n;
  wire valid_stage1_n1;

  buf O_tdata_b1_i (O_tdata_b1[39], data_stage1[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i1 (O_tdata_b1[38], data_stage1[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i10 (O_tdata_b1[29], data_stage1[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i11 (O_tdata_b1[28], data_stage1[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i12 (O_tdata_b1[27], data_stage1[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i13 (O_tdata_b1[26], data_stage1[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i14 (O_tdata_b1[25], data_stage1[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i15 (O_tdata_b1[24], data_stage1[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i16 (O_tdata_b1[23], data_stage1[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i17 (O_tdata_b1[22], data_stage1[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i18 (O_tdata_b1[21], data_stage1[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i19 (O_tdata_b1[20], data_stage1[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i2 (O_tdata_b1[37], data_stage1[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i20 (O_tdata_b1[19], data_stage1[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i21 (O_tdata_b1[18], data_stage1[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i22 (O_tdata_b1[17], data_stage1[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i23 (O_tdata_b1[16], data_stage1[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i24 (O_tdata_b1[15], data_stage1[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i25 (O_tdata_b1[14], data_stage1[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i26 (O_tdata_b1[13], data_stage1[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i27 (O_tdata_b1[12], data_stage1[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i28 (O_tdata_b1[11], data_stage1[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i29 (O_tdata_b1[10], data_stage1[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i3 (O_tdata_b1[36], data_stage1[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i30 (O_tdata_b1[9], data_stage1[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i31 (O_tdata_b1[8], data_stage1[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i32 (O_tdata_b1[7], data_stage1[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i33 (O_tdata_b1[6], data_stage1[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i34 (O_tdata_b1[5], data_stage1[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i35 (O_tdata_b1[4], data_stage1[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i36 (O_tdata_b1[3], data_stage1[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i37 (O_tdata_b1[2], data_stage1[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i38 (O_tdata_b1[1], data_stage1[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i39 (O_tdata_b1[0], data_stage1[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i4 (O_tdata_b1[35], data_stage1[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i5 (O_tdata_b1[34], data_stage1[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i6 (O_tdata_b1[33], data_stage1[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i7 (O_tdata_b1[32], data_stage1[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i8 (O_tdata_b1[31], data_stage1[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b1_i9 (O_tdata_b1[30], data_stage1[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i (O_tdata_b2[39], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i1 (O_tdata_b2[38], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i10 (O_tdata_b2[29], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i11 (O_tdata_b2[28], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i12 (O_tdata_b2[27], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i13 (O_tdata_b2[26], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i14 (O_tdata_b2[25], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i15 (O_tdata_b2[24], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i16 (O_tdata_b2[23], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i17 (O_tdata_b2[22], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i18 (O_tdata_b2[21], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i19 (O_tdata_b2[20], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i2 (O_tdata_b2[37], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i20 (O_tdata_b2[19], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i21 (O_tdata_b2[18], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i22 (O_tdata_b2[17], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i23 (O_tdata_b2[16], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i24 (O_tdata_b2[15], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i25 (O_tdata_b2[14], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i26 (O_tdata_b2[13], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i27 (O_tdata_b2[12], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i28 (O_tdata_b2[11], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i29 (O_tdata_b2[10], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i3 (O_tdata_b2[36], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i30 (O_tdata_b2[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i31 (O_tdata_b2[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i32 (O_tdata_b2[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i33 (O_tdata_b2[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i34 (O_tdata_b2[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i35 (O_tdata_b2[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i36 (O_tdata_b2[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i37 (O_tdata_b2[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i38 (O_tdata_b2[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i39 (O_tdata_b2[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i4 (O_tdata_b2[35], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i5 (O_tdata_b2[34], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i6 (O_tdata_b2[33], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i7 (O_tdata_b2[32], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i8 (O_tdata_b2[31], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  buf O_tdata_b2_i9 (O_tdata_b2[30], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(82)
  not O_tdata_b_i (O_tdata_b_n, I_rst_n);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  AL_DFF_W #(
    .WIDTH(40))
    O_tdata_reg (
    .ar(40'b0000000000000000000000000000000000000000),
    .as(40'b0000000000000000000000000000000000000000),
    .clk(I_clk),
    .d(O_tdata_b),
    .en(40'b1111111111111111111111111111111111111111),
    .sr(40'b0000000000000000000000000000000000000000),
    .ss(40'b0000000000000000000000000000000000000000),
    .q(O_tdata));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  buf O_tdest_b1_i (O_tdest_b1[9], dest_stage1[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i1 (O_tdest_b1[8], dest_stage1[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i2 (O_tdest_b1[7], dest_stage1[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i3 (O_tdest_b1[6], dest_stage1[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i4 (O_tdest_b1[5], dest_stage1[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i5 (O_tdest_b1[4], dest_stage1[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i6 (O_tdest_b1[3], dest_stage1[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i7 (O_tdest_b1[2], dest_stage1[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i8 (O_tdest_b1[1], dest_stage1[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b1_i9 (O_tdest_b1[0], dest_stage1[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i (O_tdest_b2[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i1 (O_tdest_b2[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i2 (O_tdest_b2[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i3 (O_tdest_b2[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i4 (O_tdest_b2[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i5 (O_tdest_b2[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i6 (O_tdest_b2[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i7 (O_tdest_b2[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i8 (O_tdest_b2[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  buf O_tdest_b2_i9 (O_tdest_b2[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(86)
  AL_DFF_W #(
    .WIDTH(10))
    O_tdest_reg (
    .ar(10'b0000000000),
    .as(10'b0000000000),
    .clk(I_clk),
    .d(O_tdest_b),
    .en(10'b1111111111),
    .sr(10'b0000000000),
    .ss(10'b0000000000),
    .q(O_tdest));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX O_tlast_i (
    .i0(O_tlast_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(O_tlast_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf O_tlast_i1 (O_tlast_n1, last_stage1);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(85)
  buf O_tlast_i2 (O_tlast_n2, 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(51)
  AL_DFF_X O_tlast_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(O_tlast_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(O_tlast));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX O_tuser_i (
    .i0(O_tuser_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(O_tuser_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf O_tuser_i1 (O_tuser_n1, user_stage1);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(84)
  AL_DFF_X O_tuser_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(O_tuser_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(O_tuser));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX O_tvalid_i (
    .i0(O_tvalid_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(O_tvalid_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf O_tvalid_i1 (O_tvalid_n1, valid_stage1);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(83)
  AL_DFF_X O_tvalid_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(O_tvalid_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(O_tvalid));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  buf data_stage1_b10_i (data_stage1_b10[9], I_tdata[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i1 (data_stage1_b10[8], I_tdata[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i2 (data_stage1_b10[7], I_tdata[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i3 (data_stage1_b10[6], I_tdata[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i4 (data_stage1_b10[5], I_tdata[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i5 (data_stage1_b10[4], I_tdata[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i6 (data_stage1_b10[3], I_tdata[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i7 (data_stage1_b10[2], I_tdata[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i8 (data_stage1_b10[1], I_tdata[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b10_i9 (data_stage1_b10[0], I_tdata[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i (data_stage1_b11[9], I_tdata[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i1 (data_stage1_b11[8], I_tdata[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i2 (data_stage1_b11[7], I_tdata[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i3 (data_stage1_b11[6], I_tdata[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i4 (data_stage1_b11[5], I_tdata[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i5 (data_stage1_b11[4], I_tdata[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i6 (data_stage1_b11[3], I_tdata[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i7 (data_stage1_b11[2], I_tdata[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i8 (data_stage1_b11[1], I_tdata[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b11_i9 (data_stage1_b11[0], I_tdata[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i (data_stage1_b12[9], I_tdata[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i1 (data_stage1_b12[8], I_tdata[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i2 (data_stage1_b12[7], I_tdata[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i3 (data_stage1_b12[6], I_tdata[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i4 (data_stage1_b12[5], I_tdata[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i5 (data_stage1_b12[4], I_tdata[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i6 (data_stage1_b12[3], I_tdata[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i7 (data_stage1_b12[2], I_tdata[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i8 (data_stage1_b12[1], I_tdata[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b12_i9 (data_stage1_b12[0], I_tdata[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i (data_stage1_b13[9], I_tdata[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i1 (data_stage1_b13[8], I_tdata[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i2 (data_stage1_b13[7], I_tdata[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i3 (data_stage1_b13[6], I_tdata[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i4 (data_stage1_b13[5], I_tdata[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i5 (data_stage1_b13[4], I_tdata[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i6 (data_stage1_b13[3], I_tdata[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i7 (data_stage1_b13[2], I_tdata[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i8 (data_stage1_b13[1], I_tdata[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b13_i9 (data_stage1_b13[0], I_tdata[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b5_i (data_stage1_b5[39], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i1 (data_stage1_b5[38], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i10 (data_stage1_b5[29], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i11 (data_stage1_b5[28], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i12 (data_stage1_b5[27], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i13 (data_stage1_b5[26], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i14 (data_stage1_b5[25], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i15 (data_stage1_b5[24], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i16 (data_stage1_b5[23], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i17 (data_stage1_b5[22], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i18 (data_stage1_b5[21], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i19 (data_stage1_b5[20], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i2 (data_stage1_b5[37], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i20 (data_stage1_b5[19], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i21 (data_stage1_b5[18], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i22 (data_stage1_b5[17], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i23 (data_stage1_b5[16], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i24 (data_stage1_b5[15], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i25 (data_stage1_b5[14], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i26 (data_stage1_b5[13], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i27 (data_stage1_b5[12], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i28 (data_stage1_b5[11], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i29 (data_stage1_b5[10], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i3 (data_stage1_b5[36], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i30 (data_stage1_b5[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i31 (data_stage1_b5[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i32 (data_stage1_b5[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i33 (data_stage1_b5[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i34 (data_stage1_b5[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i35 (data_stage1_b5[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i36 (data_stage1_b5[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i37 (data_stage1_b5[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i38 (data_stage1_b5[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i39 (data_stage1_b5[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i4 (data_stage1_b5[35], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i5 (data_stage1_b5[34], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i6 (data_stage1_b5[33], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i7 (data_stage1_b5[32], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i8 (data_stage1_b5[31], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b5_i9 (data_stage1_b5[30], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(50)
  buf data_stage1_b6_i (data_stage1_b6[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i1 (data_stage1_b6[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i2 (data_stage1_b6[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i3 (data_stage1_b6[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i4 (data_stage1_b6[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i5 (data_stage1_b6[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i6 (data_stage1_b6[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i7 (data_stage1_b6[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i8 (data_stage1_b6[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b6_i9 (data_stage1_b6[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i (data_stage1_b7[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i1 (data_stage1_b7[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i2 (data_stage1_b7[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i3 (data_stage1_b7[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i4 (data_stage1_b7[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i5 (data_stage1_b7[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i6 (data_stage1_b7[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i7 (data_stage1_b7[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i8 (data_stage1_b7[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b7_i9 (data_stage1_b7[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i (data_stage1_b8[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i1 (data_stage1_b8[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i2 (data_stage1_b8[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i3 (data_stage1_b8[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i4 (data_stage1_b8[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i5 (data_stage1_b8[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i6 (data_stage1_b8[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i7 (data_stage1_b8[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i8 (data_stage1_b8[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b8_i9 (data_stage1_b8[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i (data_stage1_b9[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i1 (data_stage1_b9[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i2 (data_stage1_b9[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i3 (data_stage1_b9[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i4 (data_stage1_b9[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i5 (data_stage1_b9[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i6 (data_stage1_b9[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i7 (data_stage1_b9[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i8 (data_stage1_b9[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  buf data_stage1_b9_i9 (data_stage1_b9[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(74)
  AL_DFF_W #(
    .WIDTH(40))
    data_stage1_reg (
    .ar(40'b0000000000000000000000000000000000000000),
    .as(40'b0000000000000000000000000000000000000000),
    .clk(I_clk),
    .d(data_stage1_b),
    .en(40'b1111111111111111111111111111111111111111),
    .sr(40'b0000000000000000000000000000000000000000),
    .ss(40'b0000000000000000000000000000000000000000),
    .q(data_stage1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  buf dest_stage1_b1_i (dest_stage1_b1[9], I_tdest[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i1 (dest_stage1_b1[8], I_tdest[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i2 (dest_stage1_b1[7], I_tdest[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i3 (dest_stage1_b1[6], I_tdest[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i4 (dest_stage1_b1[5], I_tdest[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i5 (dest_stage1_b1[4], I_tdest[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i6 (dest_stage1_b1[3], I_tdest[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i7 (dest_stage1_b1[2], I_tdest[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i8 (dest_stage1_b1[1], I_tdest[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b1_i9 (dest_stage1_b1[0], I_tdest[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i (dest_stage1_b2[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i1 (dest_stage1_b2[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i2 (dest_stage1_b2[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i3 (dest_stage1_b2[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i4 (dest_stage1_b2[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i5 (dest_stage1_b2[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i6 (dest_stage1_b2[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i7 (dest_stage1_b2[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i8 (dest_stage1_b2[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  buf dest_stage1_b2_i9 (dest_stage1_b2[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(81)
  AL_DFF_W #(
    .WIDTH(10))
    dest_stage1_reg (
    .ar(10'b0000000000),
    .as(10'b0000000000),
    .clk(I_clk),
    .d(dest_stage1_b),
    .en(10'b1111111111),
    .sr(10'b0000000000),
    .ss(10'b0000000000),
    .q(dest_stage1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX have_left_i (
    .i0(have_left_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(have_left_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  AL_MUX have_left_i1 (
    .i0(have_left_n2),
    .i1(have_left_n3),
    .sel(I_tvalid),
    .o(have_left_n1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(66)
  AL_MUX have_left_i2 (
    .i0(have_left),
    .i1(O_tlast_n2),
    .sel(I_tuser),
    .o(have_left_n2));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(64)
  buf have_left_i3 (have_left_n3, have_left_n4);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(68)
  not have_left_i4 (have_left_n4, I_tlast);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(68)
  AL_DFF_X have_left_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(have_left_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(have_left));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX last_stage1_i (
    .i0(last_stage1_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(last_stage1_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf last_stage1_i1 (last_stage1_n1, I_tlast);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(80)
  AL_DFF_X last_stage1_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(last_stage1_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(last_stage1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  binary_mux_s1_w40 mux0 (
    .i0({data_stage1_b6,data_stage1_b7,data_stage1_b8,data_stage1_b9}),
    .i1({data_stage1_b10,data_stage1_b11,data_stage1_b12,data_stage1_b13}),
    .sel(I_tvalid),
    .o({data_stage1_b1,data_stage1_b2,data_stage1_b3,data_stage1_b4}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(71)
  binary_mux_s1_w40 mux1 (
    .i0(previous_word),
    .i1(previous_word_b2),
    .sel(I_tvalid),
    .o(previous_word_b1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(66)
  binary_mux_s1_w40 mux2 (
    .i0(previous_word_b1),
    .i1(data_stage1_b5),
    .sel(O_tdata_b_n),
    .o(previous_word_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w40 mux3 (
    .i0({data_stage1_b1,data_stage1_b2,data_stage1_b3,data_stage1_b4}),
    .i1(data_stage1_b5),
    .sel(O_tdata_b_n),
    .o(data_stage1_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w10 mux4 (
    .i0(dest_stage1_b1),
    .i1(dest_stage1_b2),
    .sel(O_tdata_b_n),
    .o(dest_stage1_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w40 mux5 (
    .i0(O_tdata_b1),
    .i1(O_tdata_b2),
    .sel(O_tdata_b_n),
    .o(O_tdata_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w10 mux6 (
    .i0(O_tdest_b1),
    .i1(O_tdest_b2),
    .sel(O_tdata_b_n),
    .o(O_tdest_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf previous_word_b2_i (previous_word_b2[39], I_tdata[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i1 (previous_word_b2[38], I_tdata[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i10 (previous_word_b2[29], I_tdata[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i11 (previous_word_b2[28], I_tdata[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i12 (previous_word_b2[27], I_tdata[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i13 (previous_word_b2[26], I_tdata[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i14 (previous_word_b2[25], I_tdata[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i15 (previous_word_b2[24], I_tdata[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i16 (previous_word_b2[23], I_tdata[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i17 (previous_word_b2[22], I_tdata[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i18 (previous_word_b2[21], I_tdata[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i19 (previous_word_b2[20], I_tdata[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i2 (previous_word_b2[37], I_tdata[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i20 (previous_word_b2[19], I_tdata[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i21 (previous_word_b2[18], I_tdata[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i22 (previous_word_b2[17], I_tdata[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i23 (previous_word_b2[16], I_tdata[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i24 (previous_word_b2[15], I_tdata[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i25 (previous_word_b2[14], I_tdata[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i26 (previous_word_b2[13], I_tdata[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i27 (previous_word_b2[12], I_tdata[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i28 (previous_word_b2[11], I_tdata[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i29 (previous_word_b2[10], I_tdata[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i3 (previous_word_b2[36], I_tdata[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i30 (previous_word_b2[9], I_tdata[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i31 (previous_word_b2[8], I_tdata[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i32 (previous_word_b2[7], I_tdata[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i33 (previous_word_b2[6], I_tdata[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i34 (previous_word_b2[5], I_tdata[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i35 (previous_word_b2[4], I_tdata[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i36 (previous_word_b2[3], I_tdata[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i37 (previous_word_b2[2], I_tdata[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i38 (previous_word_b2[1], I_tdata[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i39 (previous_word_b2[0], I_tdata[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i4 (previous_word_b2[35], I_tdata[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i5 (previous_word_b2[34], I_tdata[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i6 (previous_word_b2[33], I_tdata[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i7 (previous_word_b2[32], I_tdata[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i8 (previous_word_b2[31], I_tdata[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  buf previous_word_b2_i9 (previous_word_b2[30], I_tdata[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(67)
  AL_DFF_W #(
    .WIDTH(40))
    previous_word_reg (
    .ar(40'b0000000000000000000000000000000000000000),
    .as(40'b0000000000000000000000000000000000000000),
    .clk(I_clk),
    .d(previous_word_b),
    .en(40'b1111111111111111111111111111111111111111),
    .sr(40'b0000000000000000000000000000000000000000),
    .ss(40'b0000000000000000000000000000000000000000),
    .q(previous_word));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX user_stage1_i (
    .i0(user_stage1_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(user_stage1_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf user_stage1_i1 (user_stage1_n1, I_tuser);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(79)
  AL_DFF_X user_stage1_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(user_stage1_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(user_stage1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)
  AL_MUX valid_stage1_i (
    .i0(valid_stage1_n1),
    .i1(O_tlast_n2),
    .sel(O_tdata_b_n),
    .o(valid_stage1_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  buf valid_stage1_i1 (valid_stage1_n1, I_tvalid);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(78)
  AL_DFF_X valid_stage1_reg (
    .ar(1'b0),
    .as(1'b0),
    .clk(I_clk),
    .d(valid_stage1_n),
    .en(1'b1),
    .sr(1'b0),
    .ss(1'b0),
    .q(valid_stage1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(48)

endmodule 

module binary_mux_s1_w40
  (
  i0,
  i1,
  sel,
  o
  );

  input [39:0] i0;
  input [39:0] i1;
  input sel;
  output [39:0] o;

  reg[39:0] o;
  always @(*) begin
    case (sel)
      1'b0 : o = i0;
      1'b1 : o = i1;
    endcase
  end


endmodule 

module binary_mux_s1_w10
  (
  i0,
  i1,
  sel,
  o
  );

  input [9:0] i0;
  input [9:0] i1;
  input sel;
  output [9:0] o;

  reg[9:0] o;
  always @(*) begin
    case (sel)
      1'b0 : o = i0;
      1'b1 : o = i1;
    endcase
  end


endmodule 

