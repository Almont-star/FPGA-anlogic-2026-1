// Verilog netlist created by Tang Dynasty v6.2.178840
// Mon Oct 19 17:09:46 2026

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


  xt_raw_horizontal_denoise_4 u_filter (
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

module xt_raw_horizontal_denoise_4  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(2)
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

  // parameter BYPASS = 0;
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
  wire [9:0] data_stage1_b14;
  wire [9:0] data_stage1_b15;
  wire [9:0] data_stage1_b16;
  wire [9:0] data_stage1_b17;
  wire [9:0] data_stage1_b18;
  wire [9:0] data_stage1_b19;
  wire [9:0] data_stage1_b2;
  wire [9:0] data_stage1_b20;
  wire [9:0] data_stage1_b21;
  wire [9:0] data_stage1_b22;
  wire [9:0] data_stage1_b23;
  wire [9:0] data_stage1_b24;
  wire [9:0] data_stage1_b25;
  wire [9:0] data_stage1_b26;
  wire [9:0] data_stage1_b27;
  wire [11:0] data_stage1_b28;
  wire [9:0] data_stage1_b29;
  wire [9:0] data_stage1_b3;
  wire [11:0] data_stage1_b30;
  wire [9:0] data_stage1_b31;
  wire [11:0] data_stage1_b32;
  wire [9:0] data_stage1_b33;
  wire [11:0] data_stage1_b34;
  wire [10:0] data_stage1_b35;
  wire [10:0] data_stage1_b36;
  wire [10:0] data_stage1_b37;
  wire [10:0] data_stage1_b38;
  wire [10:0] data_stage1_b39;
  wire [9:0] data_stage1_b4;
  wire [10:0] data_stage1_b40;
  wire [10:0] data_stage1_b41;
  wire [10:0] data_stage1_b42;
  wire [11:0] data_stage1_b43;
  wire [10:0] data_stage1_b44;
  wire [11:0] data_stage1_b45;
  wire [10:0] data_stage1_b46;
  wire [11:0] data_stage1_b47;
  wire [10:0] data_stage1_b48;
  wire [11:0] data_stage1_b49;
  wire [39:0] data_stage1_b5;
  wire [10:0] data_stage1_b50;
  wire [9:0] data_stage1_b51;
  wire [9:0] data_stage1_b52;
  wire [9:0] data_stage1_b53;
  wire [9:0] data_stage1_b54;
  wire [9:0] data_stage1_b55;
  wire [9:0] data_stage1_b56;
  wire [9:0] data_stage1_b57;
  wire [9:0] data_stage1_b58;
  wire [9:0] data_stage1_b59;
  wire [9:0] data_stage1_b6;
  wire [9:0] data_stage1_b60;
  wire [9:0] data_stage1_b61;
  wire [9:0] data_stage1_b62;
  wire [9:0] data_stage1_b63;
  wire [9:0] data_stage1_b64;
  wire [9:0] data_stage1_b65;
  wire [9:0] data_stage1_b66;
  wire [9:0] data_stage1_b67;
  wire [9:0] data_stage1_b68;
  wire [9:0] data_stage1_b69;
  wire [9:0] data_stage1_b7;
  wire [9:0] data_stage1_b70;
  wire [9:0] data_stage1_b71;
  wire [9:0] data_stage1_b72;
  wire [9:0] data_stage1_b73;
  wire [9:0] data_stage1_b74;
  wire [9:0] data_stage1_b75;
  wire [9:0] data_stage1_b76;
  wire [9:0] data_stage1_b77;
  wire [9:0] data_stage1_b78;
  wire [9:0] data_stage1_b79;
  wire [9:0] data_stage1_b8;
  wire [9:0] data_stage1_b80;
  wire [9:0] data_stage1_b81;
  wire [9:0] data_stage1_b82;
  wire [9:0] data_stage1_b83;
  wire [9:0] data_stage1_b84;
  wire [9:0] data_stage1_b85;
  wire [9:0] data_stage1_b86;
  wire [9:0] data_stage1_b87;
  wire [9:0] data_stage1_b88;
  wire [9:0] data_stage1_b89;
  wire [9:0] data_stage1_b9;
  wire [9:0] data_stage1_b90;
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
  wire data_stage1_b23_n;
  wire data_stage1_b24_n;
  wire data_stage1_b25_n;
  wire data_stage1_b26_n;
  wire data_stage1_b43_n;
  wire data_stage1_b45_n;
  wire data_stage1_b47_n;
  wire data_stage1_b49_n;
  wire data_stage1_b67_n;
  wire data_stage1_b68_n;
  wire data_stage1_b69_n;
  wire data_stage1_b70_n;
  wire data_stage1_b71_n;
  wire data_stage1_b72_n;
  wire data_stage1_b73_n;
  wire data_stage1_b74_n;
  wire data_stage1_b7_n;
  wire data_stage1_b7_n1;
  wire data_stage1_b83_n;
  wire data_stage1_b84_n;
  wire data_stage1_b85_n;
  wire data_stage1_b86_n;
  wire data_stage1_b87_n;
  wire data_stage1_b88_n;
  wire data_stage1_b89_n;
  wire data_stage1_b90_n;
  wire have_left;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(20)
  wire have_left_n;
  wire have_left_n1;
  wire have_left_n2;
  wire have_left_n3;
  wire have_left_n4;
  wire last_stage1;  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(22)
  wire last_stage1_n;
  wire last_stage1_n1;
  wire n2;
  wire n3;
  wire n4;
  wire n5;
  wire n6;
  wire n7;
  wire n8;
  wire n9;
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
  add_pu10_pu10_o11 add0 (
    .i0(data_stage1_b29),
    .i1({1'b0,data_stage1_b33[9:1]}),
    .o({data_stage1_b45_n,data_stage1_b55}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu12_pu12_o12 add1 (
    .i0({data_stage1_b45_n,data_stage1_b55,data_stage1_b33[0]}),
    .i1({2'b00,data_stage1_b56}),
    .o(data_stage1_b45));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu12_pu12_o12 add10 (
    .i0({data_stage1_b47_n,data_stage1_b59,data_stage1_b52[0]}),
    .i1({2'b00,data_stage1_b60}),
    .o(data_stage1_b47));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu11_pu11_o11 add11 (
    .i0(data_stage1_b47[11:1]),
    .i1(11'b00000000001),
    .o(data_stage1_b39));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu11_pu11_o11 add2 (
    .i0(data_stage1_b45[11:1]),
    .i1(11'b00000000001),
    .o(data_stage1_b37));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu10_pu10_o11 add3 (
    .i0(data_stage1_b27),
    .i1({1'b0,data_stage1_b31[9:1]}),
    .o({data_stage1_b43_n,data_stage1_b51}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu12_pu12_o12 add4 (
    .i0({data_stage1_b43_n,data_stage1_b51,data_stage1_b31[0]}),
    .i1({2'b00,data_stage1_b52}),
    .o(data_stage1_b43));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu11_pu11_o11 add5 (
    .i0(data_stage1_b43[11:1]),
    .i1(11'b00000000001),
    .o(data_stage1_b35));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu10_pu10_o11 add6 (
    .i0(data_stage1_b33),
    .i1({1'b0,data_stage1_b56[9:1]}),
    .o({data_stage1_b49_n,data_stage1_b63}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu12_pu12_o12 add7 (
    .i0({data_stage1_b49_n,data_stage1_b63,data_stage1_b56[0]}),
    .i1({2'b00,data_stage1_b64}),
    .o(data_stage1_b49));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu11_pu11_o11 add8 (
    .i0(data_stage1_b49[11:1]),
    .i1(11'b00000000001),
    .o(data_stage1_b41));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  add_pu10_pu10_o11 add9 (
    .i0(data_stage1_b31),
    .i1({1'b0,data_stage1_b52[9:1]}),
    .o({data_stage1_b47_n,data_stage1_b59}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b11_i (data_stage1_b11[9], data_stage1_b19[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i1 (data_stage1_b11[8], data_stage1_b19[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i2 (data_stage1_b11[7], data_stage1_b19[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i3 (data_stage1_b11[6], data_stage1_b19[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i4 (data_stage1_b11[5], data_stage1_b19[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i5 (data_stage1_b11[4], data_stage1_b19[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i6 (data_stage1_b11[3], data_stage1_b19[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i7 (data_stage1_b11[2], data_stage1_b19[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i8 (data_stage1_b11[1], data_stage1_b19[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b11_i9 (data_stage1_b11[0], data_stage1_b19[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i (data_stage1_b12[9], data_stage1_b20[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i1 (data_stage1_b12[8], data_stage1_b20[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i2 (data_stage1_b12[7], data_stage1_b20[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i3 (data_stage1_b12[6], data_stage1_b20[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i4 (data_stage1_b12[5], data_stage1_b20[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i5 (data_stage1_b12[4], data_stage1_b20[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i6 (data_stage1_b12[3], data_stage1_b20[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i7 (data_stage1_b12[2], data_stage1_b20[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i8 (data_stage1_b12[1], data_stage1_b20[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b12_i9 (data_stage1_b12[0], data_stage1_b20[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i (data_stage1_b13[9], data_stage1_b21[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i1 (data_stage1_b13[8], data_stage1_b21[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i2 (data_stage1_b13[7], data_stage1_b21[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i3 (data_stage1_b13[6], data_stage1_b21[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i4 (data_stage1_b13[5], data_stage1_b21[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i5 (data_stage1_b13[4], data_stage1_b21[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i6 (data_stage1_b13[3], data_stage1_b21[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i7 (data_stage1_b13[2], data_stage1_b21[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i8 (data_stage1_b13[1], data_stage1_b21[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b13_i9 (data_stage1_b13[0], data_stage1_b21[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i (data_stage1_b14[9], data_stage1_b22[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i1 (data_stage1_b14[8], data_stage1_b22[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i2 (data_stage1_b14[7], data_stage1_b22[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i3 (data_stage1_b14[6], data_stage1_b22[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i4 (data_stage1_b14[5], data_stage1_b22[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i5 (data_stage1_b14[4], data_stage1_b22[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i6 (data_stage1_b14[3], data_stage1_b22[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i7 (data_stage1_b14[2], data_stage1_b22[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i8 (data_stage1_b14[1], data_stage1_b22[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b14_i9 (data_stage1_b14[0], data_stage1_b22[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i (data_stage1_b15[9], I_tdata[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i1 (data_stage1_b15[8], I_tdata[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i2 (data_stage1_b15[7], I_tdata[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i3 (data_stage1_b15[6], I_tdata[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i4 (data_stage1_b15[5], I_tdata[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i5 (data_stage1_b15[4], I_tdata[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i6 (data_stage1_b15[3], I_tdata[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i7 (data_stage1_b15[2], I_tdata[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i8 (data_stage1_b15[1], I_tdata[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b15_i9 (data_stage1_b15[0], I_tdata[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i (data_stage1_b16[9], I_tdata[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i1 (data_stage1_b16[8], I_tdata[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i2 (data_stage1_b16[7], I_tdata[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i3 (data_stage1_b16[6], I_tdata[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i4 (data_stage1_b16[5], I_tdata[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i5 (data_stage1_b16[4], I_tdata[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i6 (data_stage1_b16[3], I_tdata[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i7 (data_stage1_b16[2], I_tdata[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i8 (data_stage1_b16[1], I_tdata[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b16_i9 (data_stage1_b16[0], I_tdata[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i (data_stage1_b17[9], I_tdata[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i1 (data_stage1_b17[8], I_tdata[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i2 (data_stage1_b17[7], I_tdata[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i3 (data_stage1_b17[6], I_tdata[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i4 (data_stage1_b17[5], I_tdata[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i5 (data_stage1_b17[4], I_tdata[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i6 (data_stage1_b17[3], I_tdata[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i7 (data_stage1_b17[2], I_tdata[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i8 (data_stage1_b17[1], I_tdata[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b17_i9 (data_stage1_b17[0], I_tdata[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i (data_stage1_b18[9], I_tdata[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i1 (data_stage1_b18[8], I_tdata[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i2 (data_stage1_b18[7], I_tdata[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i3 (data_stage1_b18[6], I_tdata[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i4 (data_stage1_b18[5], I_tdata[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i5 (data_stage1_b18[4], I_tdata[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i6 (data_stage1_b18[3], I_tdata[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i7 (data_stage1_b18[2], I_tdata[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i8 (data_stage1_b18[1], I_tdata[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b18_i9 (data_stage1_b18[0], I_tdata[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(76)
  buf data_stage1_b19_i (data_stage1_b19[9], data_stage1_b23[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i1 (data_stage1_b19[8], data_stage1_b23[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i2 (data_stage1_b19[7], data_stage1_b23[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i3 (data_stage1_b19[6], data_stage1_b23[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i4 (data_stage1_b19[5], data_stage1_b23[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i5 (data_stage1_b19[4], data_stage1_b23[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i6 (data_stage1_b19[3], data_stage1_b23[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i7 (data_stage1_b19[2], data_stage1_b23[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i8 (data_stage1_b19[1], data_stage1_b23[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b19_i9 (data_stage1_b19[0], data_stage1_b23[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i (data_stage1_b20[9], data_stage1_b24[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i1 (data_stage1_b20[8], data_stage1_b24[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i2 (data_stage1_b20[7], data_stage1_b24[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i3 (data_stage1_b20[6], data_stage1_b24[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i4 (data_stage1_b20[5], data_stage1_b24[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i5 (data_stage1_b20[4], data_stage1_b24[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i6 (data_stage1_b20[3], data_stage1_b24[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i7 (data_stage1_b20[2], data_stage1_b24[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i8 (data_stage1_b20[1], data_stage1_b24[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b20_i9 (data_stage1_b20[0], data_stage1_b24[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i (data_stage1_b21[9], data_stage1_b25[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i1 (data_stage1_b21[8], data_stage1_b25[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i2 (data_stage1_b21[7], data_stage1_b25[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i3 (data_stage1_b21[6], data_stage1_b25[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i4 (data_stage1_b21[5], data_stage1_b25[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i5 (data_stage1_b21[4], data_stage1_b25[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i6 (data_stage1_b21[3], data_stage1_b25[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i7 (data_stage1_b21[2], data_stage1_b25[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i8 (data_stage1_b21[1], data_stage1_b25[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b21_i9 (data_stage1_b21[0], data_stage1_b25[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i (data_stage1_b22[9], data_stage1_b26[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i1 (data_stage1_b22[8], data_stage1_b26[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i2 (data_stage1_b22[7], data_stage1_b26[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i3 (data_stage1_b22[6], data_stage1_b26[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i4 (data_stage1_b22[5], data_stage1_b26[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i5 (data_stage1_b22[4], data_stage1_b26[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i6 (data_stage1_b22[3], data_stage1_b26[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i7 (data_stage1_b22[2], data_stage1_b26[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i8 (data_stage1_b22[1], data_stage1_b26[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b22_i9 (data_stage1_b22[0], data_stage1_b26[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  buf data_stage1_b27_i (data_stage1_b27[9], I_tdata[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i1 (data_stage1_b27[8], I_tdata[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i2 (data_stage1_b27[7], I_tdata[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i3 (data_stage1_b27[6], I_tdata[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i4 (data_stage1_b27[5], I_tdata[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i5 (data_stage1_b27[4], I_tdata[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i6 (data_stage1_b27[3], I_tdata[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i7 (data_stage1_b27[2], I_tdata[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i8 (data_stage1_b27[1], I_tdata[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b27_i9 (data_stage1_b27[0], I_tdata[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b28_i (data_stage1_b28[11], data_stage1_b35[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i1 (data_stage1_b28[10], data_stage1_b35[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i2 (data_stage1_b28[9], data_stage1_b35[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i3 (data_stage1_b28[8], data_stage1_b35[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i4 (data_stage1_b28[7], data_stage1_b35[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i5 (data_stage1_b28[6], data_stage1_b35[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i6 (data_stage1_b28[5], data_stage1_b35[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i7 (data_stage1_b28[4], data_stage1_b35[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i8 (data_stage1_b28[3], data_stage1_b35[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b28_i9 (data_stage1_b28[2], data_stage1_b35[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b29_i (data_stage1_b29[9], I_tdata[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i1 (data_stage1_b29[8], I_tdata[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i2 (data_stage1_b29[7], I_tdata[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i3 (data_stage1_b29[6], I_tdata[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i4 (data_stage1_b29[5], I_tdata[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i5 (data_stage1_b29[4], I_tdata[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i6 (data_stage1_b29[3], I_tdata[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i7 (data_stage1_b29[2], I_tdata[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i8 (data_stage1_b29[1], I_tdata[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b29_i9 (data_stage1_b29[0], I_tdata[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b30_i (data_stage1_b30[11], data_stage1_b37[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i1 (data_stage1_b30[10], data_stage1_b37[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i2 (data_stage1_b30[9], data_stage1_b37[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i3 (data_stage1_b30[8], data_stage1_b37[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i4 (data_stage1_b30[7], data_stage1_b37[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i5 (data_stage1_b30[6], data_stage1_b37[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i6 (data_stage1_b30[5], data_stage1_b37[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i7 (data_stage1_b30[4], data_stage1_b37[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i8 (data_stage1_b30[3], data_stage1_b37[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b30_i9 (data_stage1_b30[2], data_stage1_b37[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b31_i (data_stage1_b31[9], I_tdata[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i1 (data_stage1_b31[8], I_tdata[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i2 (data_stage1_b31[7], I_tdata[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i3 (data_stage1_b31[6], I_tdata[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i4 (data_stage1_b31[5], I_tdata[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i5 (data_stage1_b31[4], I_tdata[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i6 (data_stage1_b31[3], I_tdata[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i7 (data_stage1_b31[2], I_tdata[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i8 (data_stage1_b31[1], I_tdata[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b31_i9 (data_stage1_b31[0], I_tdata[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b32_i (data_stage1_b32[11], data_stage1_b39[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i1 (data_stage1_b32[10], data_stage1_b39[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i2 (data_stage1_b32[9], data_stage1_b39[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i3 (data_stage1_b32[8], data_stage1_b39[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i4 (data_stage1_b32[7], data_stage1_b39[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i5 (data_stage1_b32[6], data_stage1_b39[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i6 (data_stage1_b32[5], data_stage1_b39[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i7 (data_stage1_b32[4], data_stage1_b39[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i8 (data_stage1_b32[3], data_stage1_b39[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b32_i9 (data_stage1_b32[2], data_stage1_b39[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b33_i (data_stage1_b33[9], I_tdata[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i1 (data_stage1_b33[8], I_tdata[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i2 (data_stage1_b33[7], I_tdata[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i3 (data_stage1_b33[6], I_tdata[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i4 (data_stage1_b33[5], I_tdata[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i5 (data_stage1_b33[4], I_tdata[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i6 (data_stage1_b33[3], I_tdata[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i7 (data_stage1_b33[2], I_tdata[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i8 (data_stage1_b33[1], I_tdata[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b33_i9 (data_stage1_b33[0], I_tdata[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(33)
  buf data_stage1_b34_i (data_stage1_b34[11], data_stage1_b41[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i1 (data_stage1_b34[10], data_stage1_b41[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i2 (data_stage1_b34[9], data_stage1_b41[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i3 (data_stage1_b34[8], data_stage1_b41[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i4 (data_stage1_b34[7], data_stage1_b41[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i5 (data_stage1_b34[6], data_stage1_b41[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i6 (data_stage1_b34[5], data_stage1_b41[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i7 (data_stage1_b34[4], data_stage1_b41[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i8 (data_stage1_b34[3], data_stage1_b41[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b34_i9 (data_stage1_b34[2], data_stage1_b41[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf data_stage1_b36_i (data_stage1_b36[10], data_stage1_b44[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i1 (data_stage1_b36[9], data_stage1_b44[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i10 (data_stage1_b36[0], data_stage1_b44[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i2 (data_stage1_b36[8], data_stage1_b44[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i3 (data_stage1_b36[7], data_stage1_b44[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i4 (data_stage1_b36[6], data_stage1_b44[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i5 (data_stage1_b36[5], data_stage1_b44[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i6 (data_stage1_b36[4], data_stage1_b44[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i7 (data_stage1_b36[3], data_stage1_b44[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i8 (data_stage1_b36[2], data_stage1_b44[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b36_i9 (data_stage1_b36[1], data_stage1_b44[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i (data_stage1_b38[10], data_stage1_b46[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i1 (data_stage1_b38[9], data_stage1_b46[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i10 (data_stage1_b38[0], data_stage1_b46[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i2 (data_stage1_b38[8], data_stage1_b46[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i3 (data_stage1_b38[7], data_stage1_b46[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i4 (data_stage1_b38[6], data_stage1_b46[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i5 (data_stage1_b38[5], data_stage1_b46[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i6 (data_stage1_b38[4], data_stage1_b46[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i7 (data_stage1_b38[3], data_stage1_b46[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i8 (data_stage1_b38[2], data_stage1_b46[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b38_i9 (data_stage1_b38[1], data_stage1_b46[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i (data_stage1_b40[10], data_stage1_b48[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i1 (data_stage1_b40[9], data_stage1_b48[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i10 (data_stage1_b40[0], data_stage1_b48[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i2 (data_stage1_b40[8], data_stage1_b48[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i3 (data_stage1_b40[7], data_stage1_b48[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i4 (data_stage1_b40[6], data_stage1_b48[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i5 (data_stage1_b40[5], data_stage1_b48[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i6 (data_stage1_b40[4], data_stage1_b48[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i7 (data_stage1_b40[3], data_stage1_b48[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i8 (data_stage1_b40[2], data_stage1_b48[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b40_i9 (data_stage1_b40[1], data_stage1_b48[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i (data_stage1_b42[10], data_stage1_b50[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i1 (data_stage1_b42[9], data_stage1_b50[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i10 (data_stage1_b42[0], data_stage1_b50[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i2 (data_stage1_b42[8], data_stage1_b50[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i3 (data_stage1_b42[7], data_stage1_b50[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i4 (data_stage1_b42[6], data_stage1_b50[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i5 (data_stage1_b42[5], data_stage1_b50[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i6 (data_stage1_b42[4], data_stage1_b50[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i7 (data_stage1_b42[3], data_stage1_b50[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i8 (data_stage1_b42[2], data_stage1_b50[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b42_i9 (data_stage1_b42[1], data_stage1_b50[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf data_stage1_b52_i (data_stage1_b52[9], previous_word[39]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i1 (data_stage1_b52[8], previous_word[38]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i2 (data_stage1_b52[7], previous_word[37]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i3 (data_stage1_b52[6], previous_word[36]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i4 (data_stage1_b52[5], previous_word[35]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i5 (data_stage1_b52[4], previous_word[34]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i6 (data_stage1_b52[3], previous_word[33]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i7 (data_stage1_b52[2], previous_word[32]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i8 (data_stage1_b52[1], previous_word[31]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b52_i9 (data_stage1_b52[0], previous_word[30]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b53_i (data_stage1_b53[9], data_stage1_b67[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i1 (data_stage1_b53[8], data_stage1_b67[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i2 (data_stage1_b53[7], data_stage1_b67[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i3 (data_stage1_b53[6], data_stage1_b67[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i4 (data_stage1_b53[5], data_stage1_b67[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i5 (data_stage1_b53[4], data_stage1_b67[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i6 (data_stage1_b53[3], data_stage1_b67[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i7 (data_stage1_b53[2], data_stage1_b67[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i8 (data_stage1_b53[1], data_stage1_b67[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b53_i9 (data_stage1_b53[0], data_stage1_b67[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b54_i (data_stage1_b54[9], data_stage1_b68[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i1 (data_stage1_b54[8], data_stage1_b68[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i2 (data_stage1_b54[7], data_stage1_b68[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i3 (data_stage1_b54[6], data_stage1_b68[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i4 (data_stage1_b54[5], data_stage1_b68[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i5 (data_stage1_b54[4], data_stage1_b68[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i6 (data_stage1_b54[3], data_stage1_b68[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i7 (data_stage1_b54[2], data_stage1_b68[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i8 (data_stage1_b54[1], data_stage1_b68[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b54_i9 (data_stage1_b54[0], data_stage1_b68[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b56_i (data_stage1_b56[9], previous_word[29]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i1 (data_stage1_b56[8], previous_word[28]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i2 (data_stage1_b56[7], previous_word[27]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i3 (data_stage1_b56[6], previous_word[26]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i4 (data_stage1_b56[5], previous_word[25]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i5 (data_stage1_b56[4], previous_word[24]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i6 (data_stage1_b56[3], previous_word[23]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i7 (data_stage1_b56[2], previous_word[22]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i8 (data_stage1_b56[1], previous_word[21]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b56_i9 (data_stage1_b56[0], previous_word[20]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(34)
  buf data_stage1_b57_i (data_stage1_b57[9], data_stage1_b69[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i1 (data_stage1_b57[8], data_stage1_b69[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i2 (data_stage1_b57[7], data_stage1_b69[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i3 (data_stage1_b57[6], data_stage1_b69[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i4 (data_stage1_b57[5], data_stage1_b69[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i5 (data_stage1_b57[4], data_stage1_b69[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i6 (data_stage1_b57[3], data_stage1_b69[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i7 (data_stage1_b57[2], data_stage1_b69[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i8 (data_stage1_b57[1], data_stage1_b69[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b57_i9 (data_stage1_b57[0], data_stage1_b69[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b58_i (data_stage1_b58[9], data_stage1_b70[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i1 (data_stage1_b58[8], data_stage1_b70[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i2 (data_stage1_b58[7], data_stage1_b70[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i3 (data_stage1_b58[6], data_stage1_b70[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i4 (data_stage1_b58[5], data_stage1_b70[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i5 (data_stage1_b58[4], data_stage1_b70[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i6 (data_stage1_b58[3], data_stage1_b70[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i7 (data_stage1_b58[2], data_stage1_b70[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i8 (data_stage1_b58[1], data_stage1_b70[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b58_i9 (data_stage1_b58[0], data_stage1_b70[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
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
  buf data_stage1_b60_i (data_stage1_b60[9], previous_word[19]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i1 (data_stage1_b60[8], previous_word[18]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i2 (data_stage1_b60[7], previous_word[17]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i3 (data_stage1_b60[6], previous_word[16]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i4 (data_stage1_b60[5], previous_word[15]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i5 (data_stage1_b60[4], previous_word[14]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i6 (data_stage1_b60[3], previous_word[13]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i7 (data_stage1_b60[2], previous_word[12]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i8 (data_stage1_b60[1], previous_word[11]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b60_i9 (data_stage1_b60[0], previous_word[10]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b61_i (data_stage1_b61[9], data_stage1_b71[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i1 (data_stage1_b61[8], data_stage1_b71[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i2 (data_stage1_b61[7], data_stage1_b71[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i3 (data_stage1_b61[6], data_stage1_b71[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i4 (data_stage1_b61[5], data_stage1_b71[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i5 (data_stage1_b61[4], data_stage1_b71[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i6 (data_stage1_b61[3], data_stage1_b71[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i7 (data_stage1_b61[2], data_stage1_b71[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i8 (data_stage1_b61[1], data_stage1_b71[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b61_i9 (data_stage1_b61[0], data_stage1_b71[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b62_i (data_stage1_b62[9], data_stage1_b72[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i1 (data_stage1_b62[8], data_stage1_b72[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i2 (data_stage1_b62[7], data_stage1_b72[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i3 (data_stage1_b62[6], data_stage1_b72[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i4 (data_stage1_b62[5], data_stage1_b72[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i5 (data_stage1_b62[4], data_stage1_b72[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i6 (data_stage1_b62[3], data_stage1_b72[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i7 (data_stage1_b62[2], data_stage1_b72[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i8 (data_stage1_b62[1], data_stage1_b72[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b62_i9 (data_stage1_b62[0], data_stage1_b72[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b64_i (data_stage1_b64[9], previous_word[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i1 (data_stage1_b64[8], previous_word[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i2 (data_stage1_b64[7], previous_word[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i3 (data_stage1_b64[6], previous_word[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i4 (data_stage1_b64[5], previous_word[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i5 (data_stage1_b64[4], previous_word[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i6 (data_stage1_b64[3], previous_word[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i7 (data_stage1_b64[2], previous_word[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i8 (data_stage1_b64[1], previous_word[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b64_i9 (data_stage1_b64[0], previous_word[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(36)
  buf data_stage1_b65_i (data_stage1_b65[9], data_stage1_b73[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i1 (data_stage1_b65[8], data_stage1_b73[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i2 (data_stage1_b65[7], data_stage1_b73[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i3 (data_stage1_b65[6], data_stage1_b73[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i4 (data_stage1_b65[5], data_stage1_b73[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i5 (data_stage1_b65[4], data_stage1_b73[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i6 (data_stage1_b65[3], data_stage1_b73[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i7 (data_stage1_b65[2], data_stage1_b73[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i8 (data_stage1_b65[1], data_stage1_b73[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b65_i9 (data_stage1_b65[0], data_stage1_b73[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  buf data_stage1_b66_i (data_stage1_b66[9], data_stage1_b74[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i1 (data_stage1_b66[8], data_stage1_b74[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i2 (data_stage1_b66[7], data_stage1_b74[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i3 (data_stage1_b66[6], data_stage1_b74[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i4 (data_stage1_b66[5], data_stage1_b74[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i5 (data_stage1_b66[4], data_stage1_b74[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i6 (data_stage1_b66[3], data_stage1_b74[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i7 (data_stage1_b66[2], data_stage1_b74[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i8 (data_stage1_b66[1], data_stage1_b74[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b66_i9 (data_stage1_b66[0], data_stage1_b74[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  buf data_stage1_b6_i (data_stage1_b6[9], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i1 (data_stage1_b6[8], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i2 (data_stage1_b6[7], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i3 (data_stage1_b6[6], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i4 (data_stage1_b6[5], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i5 (data_stage1_b6[4], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i6 (data_stage1_b6[3], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i7 (data_stage1_b6[2], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i8 (data_stage1_b6[1], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b6_i9 (data_stage1_b6[0], 1'b0);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(72)
  buf data_stage1_b75_i (data_stage1_b75[9], data_stage1_b83[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i1 (data_stage1_b75[8], data_stage1_b83[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i2 (data_stage1_b75[7], data_stage1_b83[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i3 (data_stage1_b75[6], data_stage1_b83[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i4 (data_stage1_b75[5], data_stage1_b83[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i5 (data_stage1_b75[4], data_stage1_b83[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i6 (data_stage1_b75[3], data_stage1_b83[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i7 (data_stage1_b75[2], data_stage1_b83[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i8 (data_stage1_b75[1], data_stage1_b83[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b75_i9 (data_stage1_b75[0], data_stage1_b83[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b76_i (data_stage1_b76[9], data_stage1_b84[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i1 (data_stage1_b76[8], data_stage1_b84[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i2 (data_stage1_b76[7], data_stage1_b84[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i3 (data_stage1_b76[6], data_stage1_b84[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i4 (data_stage1_b76[5], data_stage1_b84[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i5 (data_stage1_b76[4], data_stage1_b84[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i6 (data_stage1_b76[3], data_stage1_b84[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i7 (data_stage1_b76[2], data_stage1_b84[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i8 (data_stage1_b76[1], data_stage1_b84[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b76_i9 (data_stage1_b76[0], data_stage1_b84[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b77_i (data_stage1_b77[9], data_stage1_b85[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i1 (data_stage1_b77[8], data_stage1_b85[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i2 (data_stage1_b77[7], data_stage1_b85[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i3 (data_stage1_b77[6], data_stage1_b85[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i4 (data_stage1_b77[5], data_stage1_b85[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i5 (data_stage1_b77[4], data_stage1_b85[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i6 (data_stage1_b77[3], data_stage1_b85[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i7 (data_stage1_b77[2], data_stage1_b85[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i8 (data_stage1_b77[1], data_stage1_b85[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b77_i9 (data_stage1_b77[0], data_stage1_b85[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b78_i (data_stage1_b78[9], data_stage1_b86[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i1 (data_stage1_b78[8], data_stage1_b86[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i2 (data_stage1_b78[7], data_stage1_b86[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i3 (data_stage1_b78[6], data_stage1_b86[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i4 (data_stage1_b78[5], data_stage1_b86[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i5 (data_stage1_b78[4], data_stage1_b86[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i6 (data_stage1_b78[3], data_stage1_b86[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i7 (data_stage1_b78[2], data_stage1_b86[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i8 (data_stage1_b78[1], data_stage1_b86[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b78_i9 (data_stage1_b78[0], data_stage1_b86[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b79_i (data_stage1_b79[9], data_stage1_b87[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i1 (data_stage1_b79[8], data_stage1_b87[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i2 (data_stage1_b79[7], data_stage1_b87[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i3 (data_stage1_b79[6], data_stage1_b87[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i4 (data_stage1_b79[5], data_stage1_b87[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i5 (data_stage1_b79[4], data_stage1_b87[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i6 (data_stage1_b79[3], data_stage1_b87[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i7 (data_stage1_b79[2], data_stage1_b87[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i8 (data_stage1_b79[1], data_stage1_b87[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b79_i9 (data_stage1_b79[0], data_stage1_b87[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  or data_stage1_b7_i (data_stage1_b7_n, data_stage1_b7_n1, I_tuser);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(73)
  not data_stage1_b7_i1 (data_stage1_b7_n1, have_left);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(73)
  buf data_stage1_b80_i (data_stage1_b80[9], data_stage1_b88[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i1 (data_stage1_b80[8], data_stage1_b88[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i2 (data_stage1_b80[7], data_stage1_b88[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i3 (data_stage1_b80[6], data_stage1_b88[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i4 (data_stage1_b80[5], data_stage1_b88[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i5 (data_stage1_b80[4], data_stage1_b88[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i6 (data_stage1_b80[3], data_stage1_b88[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i7 (data_stage1_b80[2], data_stage1_b88[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i8 (data_stage1_b80[1], data_stage1_b88[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b80_i9 (data_stage1_b80[0], data_stage1_b88[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b81_i (data_stage1_b81[9], data_stage1_b89[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i1 (data_stage1_b81[8], data_stage1_b89[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i2 (data_stage1_b81[7], data_stage1_b89[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i3 (data_stage1_b81[6], data_stage1_b89[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i4 (data_stage1_b81[5], data_stage1_b89[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i5 (data_stage1_b81[4], data_stage1_b89[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i6 (data_stage1_b81[3], data_stage1_b89[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i7 (data_stage1_b81[2], data_stage1_b89[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i8 (data_stage1_b81[1], data_stage1_b89[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b81_i9 (data_stage1_b81[0], data_stage1_b89[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  buf data_stage1_b82_i (data_stage1_b82[9], data_stage1_b90[9]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i1 (data_stage1_b82[8], data_stage1_b90[8]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i2 (data_stage1_b82[7], data_stage1_b90[7]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i3 (data_stage1_b82[6], data_stage1_b90[6]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i4 (data_stage1_b82[5], data_stage1_b90[5]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i5 (data_stage1_b82[4], data_stage1_b90[4]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i6 (data_stage1_b82[3], data_stage1_b90[3]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i7 (data_stage1_b82[2], data_stage1_b90[2]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i8 (data_stage1_b82[1], data_stage1_b90[1]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  buf data_stage1_b82_i9 (data_stage1_b82[0], data_stage1_b90[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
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
  lt_u11_u11 lt0 (
    .ci(1'b1),
    .i0(data_stage1_b40),
    .i1(11'b00000001000),
    .o(data_stage1_b25_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  lt_u10_u10 lt1 (
    .ci(1'b0),
    .i0(data_stage1_b29),
    .i1(data_stage1_b33),
    .o(data_stage1_b86_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  lt_u11_u11 lt10 (
    .ci(1'b1),
    .i0(data_stage1_b36),
    .i1(11'b00000001000),
    .o(data_stage1_b23_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  lt_u10_u10 lt11 (
    .ci(1'b0),
    .i0(data_stage1_b33),
    .i1(data_stage1_b56),
    .o(data_stage1_b90_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  lt_u10_u10 lt12 (
    .ci(1'b0),
    .i0(data_stage1_b82),
    .i1(data_stage1_b64),
    .o(data_stage1_b74_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  lt_u10_u10 lt13 (
    .ci(1'b0),
    .i0(data_stage1_b56),
    .i1(data_stage1_b33),
    .o(data_stage1_b89_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  lt_u10_u10 lt14 (
    .ci(1'b0),
    .i0(data_stage1_b64),
    .i1(data_stage1_b81),
    .o(data_stage1_b73_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  lt_u11_u11 lt15 (
    .ci(1'b1),
    .i0(data_stage1_b42),
    .i1(11'b00000001000),
    .o(data_stage1_b26_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  lt_u10_u10 lt16 (
    .ci(1'b0),
    .i0(data_stage1_b31),
    .i1(data_stage1_b52),
    .o(data_stage1_b88_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  lt_u10_u10 lt17 (
    .ci(1'b0),
    .i0(data_stage1_b80),
    .i1(data_stage1_b60),
    .o(data_stage1_b72_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  lt_u10_u10 lt18 (
    .ci(1'b0),
    .i0(data_stage1_b52),
    .i1(data_stage1_b31),
    .o(data_stage1_b87_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  lt_u10_u10 lt19 (
    .ci(1'b0),
    .i0(data_stage1_b60),
    .i1(data_stage1_b79),
    .o(data_stage1_b71_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  lt_u10_u10 lt2 (
    .ci(1'b0),
    .i0(data_stage1_b78),
    .i1(data_stage1_b56),
    .o(data_stage1_b70_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  lt_u10_u10 lt3 (
    .ci(1'b0),
    .i0(data_stage1_b33),
    .i1(data_stage1_b29),
    .o(data_stage1_b85_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  lt_u10_u10 lt4 (
    .ci(1'b0),
    .i0(data_stage1_b56),
    .i1(data_stage1_b77),
    .o(data_stage1_b69_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  lt_u11_u11 lt5 (
    .ci(1'b1),
    .i0(data_stage1_b38),
    .i1(11'b00000001000),
    .o(data_stage1_b24_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  lt_u10_u10 lt6 (
    .ci(1'b0),
    .i0(data_stage1_b27),
    .i1(data_stage1_b31),
    .o(data_stage1_b84_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  lt_u10_u10 lt7 (
    .ci(1'b0),
    .i0(data_stage1_b76),
    .i1(data_stage1_b52),
    .o(data_stage1_b68_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  lt_u10_u10 lt8 (
    .ci(1'b0),
    .i0(data_stage1_b31),
    .i1(data_stage1_b27),
    .o(data_stage1_b83_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  lt_u10_u10 lt9 (
    .ci(1'b0),
    .i0(data_stage1_b52),
    .i1(data_stage1_b75),
    .o(data_stage1_b67_n));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  binary_mux_s1_w10 mux0 (
    .i0(data_stage1_b31),
    .i1(data_stage1_b32[11:2]),
    .sel(data_stage1_b25_n),
    .o(data_stage1_b25));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  binary_mux_s1_w10 mux1 (
    .i0(data_stage1_b33),
    .i1(data_stage1_b29),
    .sel(data_stage1_b86_n),
    .o(data_stage1_b86));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  binary_mux_s1_w10 mux10 (
    .i0(data_stage1_b27),
    .i1(data_stage1_b28[11:2]),
    .sel(data_stage1_b23_n),
    .o(data_stage1_b23));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  binary_mux_s1_w40 mux11 (
    .i0(previous_word),
    .i1(previous_word_b2),
    .sel(I_tvalid),
    .o(previous_word_b1));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(66)
  binary_mux_s1_w40 mux12 (
    .i0(previous_word_b1),
    .i1(data_stage1_b5),
    .sel(O_tdata_b_n),
    .o(previous_word_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w40 mux13 (
    .i0({data_stage1_b1,data_stage1_b2,data_stage1_b3,data_stage1_b4}),
    .i1(data_stage1_b5),
    .sel(O_tdata_b_n),
    .o(data_stage1_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w10 mux14 (
    .i0(dest_stage1_b1),
    .i1(dest_stage1_b2),
    .sel(O_tdata_b_n),
    .o(dest_stage1_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w40 mux15 (
    .i0(O_tdata_b1),
    .i1(O_tdata_b2),
    .sel(O_tdata_b_n),
    .o(O_tdata_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w10 mux16 (
    .i0(O_tdest_b1),
    .i1(O_tdest_b2),
    .sel(O_tdata_b_n),
    .o(O_tdest_b));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(49)
  binary_mux_s1_w40 mux17 (
    .i0({data_stage1_b6,data_stage1_b6,data_stage1_b6,data_stage1_b6}),
    .i1({data_stage1_b7,data_stage1_b8,data_stage1_b9,data_stage1_b10}),
    .sel(I_tvalid),
    .o({data_stage1_b1,data_stage1_b2,data_stage1_b3,data_stage1_b4}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(71)
  binary_mux_s1_w40 mux18 (
    .i0({data_stage1_b11,data_stage1_b12,data_stage1_b13,data_stage1_b14}),
    .i1({data_stage1_b15,data_stage1_b16,data_stage1_b17,data_stage1_b18}),
    .sel(data_stage1_b7_n),
    .o({data_stage1_b7,data_stage1_b8,data_stage1_b9,data_stage1_b10}));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(73)
  binary_mux_s1_w10 mux19 (
    .i0(data_stage1_b56),
    .i1(data_stage1_b33),
    .sel(data_stage1_b90_n),
    .o(data_stage1_b90));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  binary_mux_s1_w10 mux2 (
    .i0(data_stage1_b56),
    .i1(data_stage1_b78),
    .sel(data_stage1_b70_n),
    .o(data_stage1_b70));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  binary_mux_s1_w10 mux20 (
    .i0(data_stage1_b64),
    .i1(data_stage1_b82),
    .sel(data_stage1_b74_n),
    .o(data_stage1_b74));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  binary_mux_s1_w10 mux21 (
    .i0(data_stage1_b56),
    .i1(data_stage1_b33),
    .sel(data_stage1_b89_n),
    .o(data_stage1_b89));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  binary_mux_s1_w10 mux22 (
    .i0(data_stage1_b64),
    .i1(data_stage1_b81),
    .sel(data_stage1_b73_n),
    .o(data_stage1_b73));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  binary_mux_s1_w10 mux23 (
    .i0(data_stage1_b33),
    .i1(data_stage1_b34[11:2]),
    .sel(data_stage1_b26_n),
    .o(data_stage1_b26));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  binary_mux_s1_w10 mux24 (
    .i0(data_stage1_b52),
    .i1(data_stage1_b31),
    .sel(data_stage1_b88_n),
    .o(data_stage1_b88));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  binary_mux_s1_w10 mux25 (
    .i0(data_stage1_b60),
    .i1(data_stage1_b80),
    .sel(data_stage1_b72_n),
    .o(data_stage1_b72));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  binary_mux_s1_w10 mux26 (
    .i0(data_stage1_b52),
    .i1(data_stage1_b31),
    .sel(data_stage1_b87_n),
    .o(data_stage1_b87));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  binary_mux_s1_w10 mux27 (
    .i0(data_stage1_b60),
    .i1(data_stage1_b79),
    .sel(data_stage1_b71_n),
    .o(data_stage1_b71));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  binary_mux_s1_w10 mux3 (
    .i0(data_stage1_b33),
    .i1(data_stage1_b29),
    .sel(data_stage1_b85_n),
    .o(data_stage1_b85));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  binary_mux_s1_w10 mux4 (
    .i0(data_stage1_b56),
    .i1(data_stage1_b77),
    .sel(data_stage1_b69_n),
    .o(data_stage1_b69));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
  binary_mux_s1_w10 mux5 (
    .i0(data_stage1_b29),
    .i1(data_stage1_b30[11:2]),
    .sel(data_stage1_b24_n),
    .o(data_stage1_b24));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(44)
  binary_mux_s1_w10 mux6 (
    .i0(data_stage1_b31),
    .i1(data_stage1_b27),
    .sel(data_stage1_b84_n),
    .o(data_stage1_b84));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(37)
  binary_mux_s1_w10 mux7 (
    .i0(data_stage1_b52),
    .i1(data_stage1_b76),
    .sel(data_stage1_b68_n),
    .o(data_stage1_b68));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(38)
  binary_mux_s1_w10 mux8 (
    .i0(data_stage1_b31),
    .i1(data_stage1_b27),
    .sel(data_stage1_b83_n),
    .o(data_stage1_b83));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(39)
  binary_mux_s1_w10 mux9 (
    .i0(data_stage1_b52),
    .i1(data_stage1_b75),
    .sel(data_stage1_b67_n),
    .o(data_stage1_b67));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(40)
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
  add_pu11_mu11_o11 sub0 (
    .i0({1'b0,data_stage1_b57}),
    .i1({1'b0,data_stage1_b58}),
    .o(data_stage1_b46));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  add_pu11_mu11_o11 sub1 (
    .i0({1'b0,data_stage1_b53}),
    .i1({1'b0,data_stage1_b54}),
    .o(data_stage1_b44));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  add_pu11_mu11_o11 sub2 (
    .i0({1'b0,data_stage1_b65}),
    .i1({1'b0,data_stage1_b66}),
    .o(data_stage1_b50));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  add_pu11_mu11_o11 sub3 (
    .i0({1'b0,data_stage1_b61}),
    .i1({1'b0,data_stage1_b62}),
    .o(data_stage1_b48));  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(41)
  buf u (n2, data_stage1_b45[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u1 (n3, data_stage1_b37[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u2 (n4, data_stage1_b43[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u3 (n5, data_stage1_b35[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u4 (n6, data_stage1_b49[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u5 (n7, data_stage1_b41[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u6 (n8, data_stage1_b47[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
  buf u7 (n9, data_stage1_b39[0]);  // ../../../denoise20/fpga/rtl/app/xt_raw_horizontal_denoise_4.v(42)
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

module add_pu10_pu10_o11
  (
  i0,
  i1,
  o
  );

  input [9:0] i0;
  input [9:0] i1;
  output [10:0] o;

  assign o = i0 + i1;


endmodule 

module add_pu12_pu12_o12
  (
  i0,
  i1,
  o
  );

  input [11:0] i0;
  input [11:0] i1;
  output [11:0] o;

  assign o = i0 + i1;


endmodule 

module add_pu11_pu11_o11
  (
  i0,
  i1,
  o
  );

  input [10:0] i0;
  input [10:0] i1;
  output [10:0] o;

  assign o = i0 + i1;


endmodule 

module lt_u11_u11
  (
  ci,
  i0,
  i1,
  o
  );

  input ci;
  input [10:0] i0;
  input [10:0] i1;
  output o;

  assign o = (i0 < i1) ? 1 : ((i0 == i1) ? ci : 0);


endmodule 

module lt_u10_u10
  (
  ci,
  i0,
  i1,
  o
  );

  input ci;
  input [9:0] i0;
  input [9:0] i1;
  output o;

  assign o = (i0 < i1) ? 1 : ((i0 == i1) ? ci : 0);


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

module add_pu11_mu11_o11
  (
  i0,
  i1,
  o
  );

  input [10:0] i0;
  input [10:0] i1;
  output [10:0] o;

  assign o = i0 - i1;


endmodule 

