// r13 exact INT32 x nonnegative INT32 -> INT64 requantization.
// Three registered stages, one input accepted each cycle; C ties away from zero.
(* dsp_style="yes" *) module bf_requant_pipe(
 input clk,input resetn,input in_valid,input signed [31:0] value,
 input [31:0] multiplier,input [5:0] shift,
 output reg out_valid,output reg signed [31:0] result
);
 reg v0,v1;(* dsp_style="yes" *) reg signed [63:0] product;reg [5:0] s0;reg negative;
 reg [63:0] magnitude_shifted;
 wire [63:0] magnitude=product[63]?(~product+64'd1):product;
 wire [64:0] rounded={1'b0,magnitude}+(s0? (65'd1<<(s0-1'b1)):65'd0);
 // r17 board parity fix: express two's complement as prefix logic instead of
 // unary minus. The routed r16 implementation returned -m-2 for negative even
 // magnitudes (including rounded-to-zero). RTL-only simulation did not expose
 // this physical implementation discrepancy. Bit 0 is unchanged; bit i flips
 // iff any lower input bit is one. Exact for ALL 32-bit magnitudes; no adder,
 // changed rounding, narrowed arithmetic or post-hoc output correction.
 wire [31:0] restored;
 assign restored[0]=magnitude_shifted[0];
 genvar bit_index;
 generate for(bit_index=1;bit_index<32;bit_index=bit_index+1)begin:restore_sign
  assign restored[bit_index]=magnitude_shifted[bit_index] ^
      (negative & (|magnitude_shifted[bit_index-1:0]));
 end endgenerate
 always @(posedge clk)begin
  if(!resetn)begin v0<=0;v1<=0;out_valid<=0;product<=0;s0<=0;negative<=0;magnitude_shifted<=0;result<=0;end
  else begin
   v0<=in_valid;v1<=v0;out_valid<=v1;
   if(in_valid)begin product<=$signed(value)*$signed(multiplier);s0<=shift;end
   if(v0)begin negative<=product[63];magnitude_shifted<=rounded>>s0;end
   if(v1)begin
    if(magnitude_shifted>64'd2147483647)result<=negative?32'sh80000000:32'sh7fffffff;
    else result<=$signed(restored);
   end
  end
 end
endmodule
