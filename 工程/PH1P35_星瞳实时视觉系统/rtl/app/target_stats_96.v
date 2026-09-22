module target_stats_96(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire        I_tuser,
    input  wire        I_tlast,
    input  wire        I_tvalid,
    input  wire [3:0]  I_mask,
    output reg         O_frame_done,
    output reg         O_target_valid,
    output reg [19:0]  O_pixel_count,
    output reg [11:0]  O_min_x,
    output reg [11:0]  O_max_x,
    output reg [11:0]  O_min_y,
    output reg [11:0]  O_max_y
);
    reg [11:0] S_x, S_y, S_min_x, S_max_x, S_min_y, S_max_y;
    reg [19:0] S_count;
    reg [11:0] C_x, C_y, C_min_x, C_max_x, C_min_y, C_max_y;
    reg [19:0] C_count;
    reg C_valid;
    integer i;
    localparam [11:0] IMG_WIDTH = 12'd1280;
    localparam [11:0] IMG_HEIGHT = 12'd720;
    localparam [19:0] MIN_RED_PIXELS = 20'd300;
    localparam [11:0] MIN_BOX_SIZE = 12'd12;

    always @(*) begin
        C_x = S_x;
        C_y = S_y;
        C_min_x = S_min_x;
        C_max_x = S_max_x;
        C_min_y = S_min_y;
        C_max_y = S_max_y;
        C_count = S_count;
        if(I_tuser) begin
            C_x = 12'd0;
            C_y = 12'd0;
            C_min_x = IMG_WIDTH - 1'b1;
            C_max_x = 12'd0;
            C_min_y = IMG_HEIGHT - 1'b1;
            C_max_y = 12'd0;
            C_count = 20'd0;
        end
        if(I_tvalid) begin
            for(i = 0; i < 4; i = i + 1) begin
                if(I_mask[3-i]) begin
                    C_count = C_count + 1'b1;
                    if((C_x + i) < C_min_x) C_min_x = C_x + i;
                    if((C_x + i) > C_max_x) C_max_x = C_x + i;
                    if(C_y < C_min_y) C_min_y = C_y;
                    if(C_y > C_max_y) C_max_y = C_y;
                end
            end
            if(I_tlast) begin
                C_x = 12'd0;
                if(C_y < IMG_HEIGHT - 1'b1)
                    C_y = C_y + 1'b1;
            end else
                C_x = C_x + 12'd4;
        end
        C_valid = (C_count >= MIN_RED_PIXELS) &&
                  ((C_max_x - C_min_x + 1'b1) >= MIN_BOX_SIZE) &&
                  ((C_max_y - C_min_y + 1'b1) >= MIN_BOX_SIZE);
    end

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_x <= 12'd0; S_y <= 12'd0; S_count <= 20'd0;
            S_min_x <= IMG_WIDTH - 1'b1; S_max_x <= 12'd0;
            S_min_y <= IMG_HEIGHT - 1'b1; S_max_y <= 12'd0;
            O_frame_done <= 1'b0; O_target_valid <= 1'b0; O_pixel_count <= 20'd0;
            O_min_x <= 12'd0; O_max_x <= 12'd0; O_min_y <= 12'd0; O_max_y <= 12'd0;
        end else begin
            O_frame_done <= 1'b0;
            if(I_tvalid) begin
                S_x <= C_x; S_y <= C_y; S_count <= C_count;
                S_min_x <= C_min_x; S_max_x <= C_max_x;
                S_min_y <= C_min_y; S_max_y <= C_max_y;
                if(I_tlast && (S_y == IMG_HEIGHT - 1'b1)) begin
                    O_frame_done <= 1'b1;
                    O_target_valid <= C_valid;
                    O_pixel_count <= C_count;
                    O_min_x <= C_min_x; O_max_x <= C_max_x;
                    O_min_y <= C_min_y; O_max_y <= C_max_y;
                end
            end
        end
    end
endmodule
