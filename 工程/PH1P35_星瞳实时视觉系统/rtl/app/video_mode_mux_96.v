`timescale 1ns / 1ps
//=============================================================================
// 文件名  : video_mode_mux_96.v  （修改版）
// 修改点  : 在 RAW 与 GRAY 两条通路上各插入一级"数字提亮"（xt_brightness_96）。
//
// 改动原则（为了不引入时序 bug）：
//   1) 端口一个没变，外部连线不用动。
//   2) 原来的寄存器级数一个没变：仍然是"输入寄存 1 拍 → 输出 mux 寄存 1 拍"。
//      新加的 xt_brightness_96 是纯组合逻辑，不占时钟，也不改变时延关系。
//   3) GRAY 通路仍然是"先算灰度、再提亮"，顺序和原来一致。
//   4) EDGE 通路完全没动（它是黑白线框图，提亮只会让白线糊掉）。
//   5) SECURITY 模式（mode 3）走的是 RAW 通路，所以它也会被提亮。
//      注意：提亮会让"红色物体检测"更容易达到阈值。若安防模式误报变多，
//      把下面两个 GAIN_1E8 改小（改成 256 就等于关闭提亮）。
//=============================================================================
module video_mode_mux_96 #(
    // 256 = 1.00 倍（等于关闭提亮）；320 = 1.25 倍；384 = 1.50 倍；448 = 1.75 倍
    parameter [15:0] RAW_GAIN_1E8  = 16'd384,   // 彩色画面（RAW / SECURITY）提亮系数
    parameter [15:0] GRAY_GAIN_1E8 = 16'd384    // 灰度画面（GRAY）提亮系数
)(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire [1:0]  I_mode,
    input  wire [95:0] I_tdata,
    input  wire        I_tlast,
    input  wire        I_tuser,
    input  wire        I_tvalid,
    output reg  [95:0] O_tdata,
    output reg         O_tlast,
    output reg         O_tuser,
    output reg         O_tvalid
);

    wire [95:0] S_gray_data;      // 灰度计算结果（未提亮）
    wire [95:0] S_gray_lift;      // 灰度 + 提亮
    wire [95:0] S_edge_data;      // 边缘图（不提亮）
    wire [95:0] S_raw_lift;       // 原始彩色 + 提亮

    wire S_edge_last, S_edge_user, S_edge_valid;

    reg [95:0] S_raw_d, S_gray_d; // 原来的输入寄存（保留不变）
    reg S_last_d, S_user_d, S_valid_d;

    localparam [1:0] MODE_GRAY = 2'd1, MODE_EDGE = 2'd2;

    // ---- 原来的三个处理分支（一行未改）----
    gray_96 u_gray(.I_tdata(I_tdata), .O_tdata(S_gray_data));

    edge_detect_96 #(.IMG_WIDTH(1280), .IMG_HEIGHT(720), .EDGE_TH(80)) u_edge(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_tlast(I_tlast), .I_tuser(I_tuser),
        .I_tdata(I_tdata), .I_tvalid(I_tvalid), .I_tready(1'b1),
        .O_tlast(S_edge_last), .O_tuser(S_edge_user), .O_tdata(S_edge_data),
        .O_tvalid(S_edge_valid), .O_tready());

    // ---- 新增：两路数字提亮（纯组合逻辑，不增加流水线级数）----
    xt_brightness_96 #(.GAIN_1E8(RAW_GAIN_1E8)) u_bright_raw (
        .I_tdata(I_tdata),      // 用 I_tdata：与下面 S_raw_d 原本的取值是同一拍
        .O_tdata(S_raw_lift)
    );

    xt_brightness_96 #(.GAIN_1E8(GRAY_GAIN_1E8)) u_bright_gray (
        .I_tdata(S_gray_data),  // 灰度值提亮
        .O_tdata(S_gray_lift)
    );

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_raw_d <= 96'd0; S_gray_d <= 96'd0; S_last_d <= 1'b0;
            S_user_d <= 1'b0; S_valid_d <= 1'b0;
            O_tdata <= 96'd0; O_tlast <= 1'b0; O_tuser <= 1'b0; O_tvalid <= 1'b0;
        end else begin
            S_raw_d  <= S_raw_lift;     // 原来：<= I_tdata    ；现在：<= 提亮后的原始彩色
            S_gray_d <= S_gray_lift;    // 原来：<= S_gray_data；现在：<= 提亮后的灰度值
            S_last_d <= I_tlast;
            S_user_d <= I_tuser;
            S_valid_d <= I_tvalid;
            if(I_mode == MODE_EDGE) begin
                O_tdata <= S_edge_data; O_tlast <= S_edge_last;
                O_tuser <= S_edge_user; O_tvalid <= S_edge_valid;
            end else begin
                O_tdata <= (I_mode == MODE_GRAY) ? S_gray_d : S_raw_d;
                O_tlast <= S_last_d; O_tuser <= S_user_d; O_tvalid <= S_valid_d;
            end
        end
    end

endmodule
