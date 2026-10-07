`timescale 1ns / 1ps
//=============================================================================
// 文件名  : xt_video_pipeline_96.v  （修改版）
// 修改点  : 新增两个"提亮系数"参数，原样传给 video_mode_mux_96。
//
// 注意（很重要）：红色物体检测仍然使用"未经提亮"的原始画面，
//   也就是 red_mask_96 和 target_stats_96 的输入一个字节都没变，
//   所以红色检测的阈值行为、统计结果和改动前完全一致，不会因为提亮而误报。
//   提亮只作用在"送去显示屏"的那一路上。
//=============================================================================
module xt_video_pipeline_96 #(
    // 256 = 1.00 倍（不处理）；384 = 1.50 倍；448 = 1.75 倍；512 = 2.00 倍（上限）
    parameter [15:0] RAW_GAIN_1E8  = 16'd384,   // 彩色画面（RAW / SECURITY）提亮系数
    parameter [15:0] GRAY_GAIN_1E8 = 16'd384    // 灰度画面（GRAY）提亮系数
)(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire [1:0]  I_mode,
    input  wire [1:0]  I_preset,
    input  wire [95:0] I_tdata,
    input  wire        I_tlast,
    input  wire        I_tuser,
    input  wire        I_tvalid,
    output wire [95:0] O_tdata,
    output wire        O_tlast,
    output wire        O_tuser,
    output wire        O_tvalid,
    output wire        O_frame_done,
    output wire        O_target_valid,
    output wire [19:0] O_pixel_count,
    output wire [11:0] O_min_x,
    output wire [11:0] O_max_x,
    output wire [11:0] O_min_y,
    output wire [11:0] O_max_y
);
    wire [3:0] S_red_mask;

    // 红色检测：输入仍是原始 I_tdata（未提亮），保证阈值行为不变
    red_mask_96 u_red(.I_tdata(I_tdata), .I_preset(I_preset), .O_mask(S_red_mask));

    target_stats_96 u_stats(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_tuser(I_tuser), .I_tlast(I_tlast),
        .I_tvalid(I_tvalid), .I_mask(S_red_mask), .O_frame_done(O_frame_done),
        .O_target_valid(O_target_valid), .O_pixel_count(O_pixel_count),
        .O_min_x(O_min_x), .O_max_x(O_max_x), .O_min_y(O_min_y), .O_max_y(O_max_y));

    // 显示通路：在这里把提亮系数交给 mux
    video_mode_mux_96 #(
        .RAW_GAIN_1E8 (RAW_GAIN_1E8 ),
        .GRAY_GAIN_1E8(GRAY_GAIN_1E8)
    ) u_mode(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_mode(I_mode), .I_tdata(I_tdata),
        .I_tlast(I_tlast), .I_tuser(I_tuser), .I_tvalid(I_tvalid),
        .O_tdata(O_tdata), .O_tlast(O_tlast), .O_tuser(O_tuser), .O_tvalid(O_tvalid));

endmodule
