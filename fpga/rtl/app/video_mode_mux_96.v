module video_mode_mux_96(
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
    wire [95:0] S_gray_data;
    wire [95:0] S_edge_data;
    wire S_edge_last, S_edge_user, S_edge_valid;
    reg [95:0] S_raw_d, S_gray_d;
    reg S_last_d, S_user_d, S_valid_d;
    localparam [1:0] MODE_GRAY = 2'd1, MODE_EDGE = 2'd2;

    gray_96 u_gray(.I_tdata(I_tdata), .O_tdata(S_gray_data));
    edge_detect_96 #(.IMG_WIDTH(1280), .IMG_HEIGHT(720), .EDGE_TH(80)) u_edge(
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_tlast(I_tlast), .I_tuser(I_tuser),
        .I_tdata(I_tdata), .I_tvalid(I_tvalid), .I_tready(1'b1),
        .O_tlast(S_edge_last), .O_tuser(S_edge_user), .O_tdata(S_edge_data),
        .O_tvalid(S_edge_valid), .O_tready());

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_raw_d <= 96'd0; S_gray_d <= 96'd0; S_last_d <= 1'b0;
            S_user_d <= 1'b0; S_valid_d <= 1'b0;
            O_tdata <= 96'd0; O_tlast <= 1'b0; O_tuser <= 1'b0; O_tvalid <= 1'b0;
        end else begin
            S_raw_d <= I_tdata; S_gray_d <= S_gray_data; S_last_d <= I_tlast;
            S_user_d <= I_tuser; S_valid_d <= I_tvalid;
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
