`include "xt_params.vh"
// Pure pixel mapping: keep grayscale background, fill classified red pixels green.
// Mask bit n belongs to RGB lane n, before any display enhancement/stylization.
module red_highlight_96(
    input wire [95:0] I_gray,
    input wire [3:0] I_red_mask,
    output wire [95:0] O_tdata
);
    genvar lane;
    generate for (lane=0; lane<4; lane=lane+1) begin: g_lane
        assign O_tdata[lane*24 +: 24] = I_red_mask[lane] ?
            `XT_HIGHLIGHT_RGB : I_gray[lane*24 +: 24];
    end endgenerate
endmodule
