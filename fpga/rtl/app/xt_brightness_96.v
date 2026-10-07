`include "xt_params.vh"
`timescale 1ns / 1ps
// Module: xt_brightness_96; digital display gain on the RGB96 stream (4 pixels/cycle).
// Clock/reset: none. This is purely combinational, so it adds no pipeline stage.
// Data contract: per 24-bit pixel {R[7:0],G[7:0],B[7:0]}; pixel 0 in bits [23:0].
// Gain contract: coefficient = GAIN_1E8 / 256 (256 = 1.00x, 384 = 1.50x). out = min(255,(p*GAIN)>>8).
// Scope: display path only. It never feeds red_mask_96 / target_stats_96, so red thresholds are unchanged.
// Limitation: this amplifies already-captured numbers, so it amplifies shadow noise too and does not
//   add real light. Keep the coefficient <= 2.0x; prefer fixing sensor exposure/gain for a clean picture.
// TODO(阶段3): TD timing check on the added multiplier paths.
module xt_brightness_96 #(parameter [15:0] GAIN_1E8 = `XT_BRIGHT_GAIN_1E8)(
 input wire[95:0]I_tdata,
 output wire[95:0]O_tdata);

 // Per-channel: multiply, shift right 8, saturate at 255.
 function[7:0]F_scale;
  input[7:0]I_chan;input[15:0]I_gain;reg[31:0]S_mul;
  begin
   S_mul=I_chan*I_gain;                         // 255*65535 worst case fits in 32 bits
   F_scale=(S_mul>32'd65280)?8'd255:S_mul[15:8];// 65280 = 255.0 in 8-fractional-bit fixed point
  end
 endfunction

 // Per-pixel: same coefficient on R/G/B, each saturated independently (keeps colour, not grayscale).
 function[23:0]F_pixel;
  input[23:0]I_pixel;input[15:0]I_gain;
  begin
   F_pixel={F_scale(I_pixel[23:16],I_gain),F_scale(I_pixel[15:8],I_gain),F_scale(I_pixel[7:0],I_gain)};
  end
 endfunction

 assign O_tdata={F_pixel(I_tdata[95:72],GAIN_1E8),F_pixel(I_tdata[71:48],GAIN_1E8),
                 F_pixel(I_tdata[47:24],GAIN_1E8),F_pixel(I_tdata[23:0],GAIN_1E8)};
endmodule
