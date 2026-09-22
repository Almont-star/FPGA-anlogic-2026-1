module motion_intrusion(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire        I_frame_done,
    input  wire        I_armed,
    input  wire        I_target_valid,
    input  wire [11:0] I_min_x,
    input  wire [11:0] I_max_x,
    input  wire [11:0] I_min_y,
    input  wire [11:0] I_max_y,
    output reg         O_detected,
    output reg         O_motion,
    output reg         O_intrusion
);
    reg S_prev_valid;
    reg [11:0] S_prev_cx, S_prev_cy;
    wire [11:0] S_cx = (I_min_x + I_max_x) >> 1;
    wire [11:0] S_cy = (I_min_y + I_max_y) >> 1;
    wire [11:0] S_dx = (S_cx >= S_prev_cx) ? (S_cx - S_prev_cx) : (S_prev_cx - S_cx);
    wire [11:0] S_dy = (S_cy >= S_prev_cy) ? (S_cy - S_prev_cy) : (S_prev_cy - S_cy);
    localparam [11:0] ROI_X0 = 12'd320, ROI_X1 = 12'd959, ROI_Y0 = 12'd180, ROI_Y1 = 12'd539;
    localparam [11:0] MOTION_DELTA = 12'd12;
    wire S_in_roi = (I_max_x >= ROI_X0) && (I_min_x <= ROI_X1) &&
                    (I_max_y >= ROI_Y0) && (I_min_y <= ROI_Y1);

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_prev_valid <= 1'b0; S_prev_cx <= 12'd0; S_prev_cy <= 12'd0;
            O_detected <= 1'b0; O_motion <= 1'b0; O_intrusion <= 1'b0;
        end else if(I_frame_done) begin
            O_detected <= I_target_valid;
            O_motion <= I_target_valid && S_prev_valid && ((S_dx + S_dy) >= MOTION_DELTA);
            O_intrusion <= I_armed && I_target_valid && S_prev_valid && S_in_roi &&
                           ((S_dx + S_dy) >= MOTION_DELTA);
            S_prev_valid <= I_target_valid;
            if(I_target_valid) begin
                S_prev_cx <= S_cx;
                S_prev_cy <= S_cy;
            end
        end
    end
endmodule
