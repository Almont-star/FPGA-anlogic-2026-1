`include "xt_params.vh"
// Module: red_mask_96; four-lane parameterized red threshold classifier.
// Clock/reset: none (combinational). O_mask[n] aligns with RGB lane n.
// Resources: comparators/subtractors. TODO(阶段3): record calibrated threshold choice.
module red_mask_96 #(
    parameter [7:0] LOW_R=`XT_RED_LOW_R, LOW_DELTA=`XT_RED_LOW_DELTA,
    parameter [7:0] MID_R=`XT_RED_MID_R, MID_DELTA=`XT_RED_MID_DELTA,
    parameter [7:0] HIGH_R=`XT_RED_HIGH_R, HIGH_DELTA=`XT_RED_HIGH_DELTA
)(
    input  wire [95:0] I_tdata,
    input  wire [1:0]  I_preset,
    output wire [3:0]  O_mask
);
    // Continuous function call also initializes correctly for a constant preset.
    function [15:0] F_threshold;
        input [1:0] preset;
        begin
            case(preset)
                2'd0: F_threshold = {LOW_R, LOW_DELTA};
                2'd2: F_threshold = {HIGH_R, HIGH_DELTA};
                default: F_threshold = {MID_R, MID_DELTA};
            endcase
        end
    endfunction
    wire [15:0] S_threshold = F_threshold(I_preset);
    wire [7:0] S_r_min = S_threshold[15:8], S_delta = S_threshold[7:0];

    function F_is_red;
        input [23:0] I_pixel;
        input [7:0] I_r_min;
        input [7:0] I_delta;
        reg [8:0] rg;
        reg [8:0] rb;
        begin
            rg = {1'b0, I_pixel[23:16]} - {1'b0, I_pixel[15:8]};
            rb = {1'b0, I_pixel[23:16]} - {1'b0, I_pixel[7:0]};
            F_is_red = (I_pixel[23:16] >= I_r_min) &&
                       (I_pixel[23:16] >= I_pixel[15:8]) &&
                       (I_pixel[23:16] >= I_pixel[7:0]) &&
                       (rg >= I_delta) && (rb >= I_delta);
        end
    endfunction

    assign O_mask = {F_is_red(I_tdata[95:72], S_r_min, S_delta),
                     F_is_red(I_tdata[71:48], S_r_min, S_delta),
                     F_is_red(I_tdata[47:24], S_r_min, S_delta),
                     F_is_red(I_tdata[23:0],  S_r_min, S_delta)};
endmodule
