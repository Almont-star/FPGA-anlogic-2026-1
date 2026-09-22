module xt_video_pipeline_96(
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
    red_mask_96 u_red(.I_tdata(I_tdata), .I_preset(I_preset), .O_mask(S_red_mask));
    target_stats_96 u_stats(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_tuser(I_tuser), .I_tlast(I_tlast),
        .I_tvalid(I_tvalid), .I_mask(S_red_mask), .O_frame_done(O_frame_done),
        .O_target_valid(O_target_valid), .O_pixel_count(O_pixel_count),
        .O_min_x(O_min_x), .O_max_x(O_max_x), .O_min_y(O_min_y), .O_max_y(O_max_y));
    video_mode_mux_96 u_mode(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_mode(I_mode), .I_tdata(I_tdata),
        .I_tlast(I_tlast), .I_tuser(I_tuser), .I_tvalid(I_tvalid),
        .O_tdata(O_tdata), .O_tlast(O_tlast), .O_tuser(O_tuser), .O_tvalid(O_tvalid));
endmodule
