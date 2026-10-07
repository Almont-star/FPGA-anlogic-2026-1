`include "xt_params.vh"
// Module: mode_control; key requests are committed only at the next SOF.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Resources: small registers.
// TODO(阶段3): confirm board key labels before demo.
module mode_control #(parameter [1:0] DEFAULT_MODE=`XT_MODE_RAW, parameter [1:0] DEFAULT_PRESET=2'd1)(
 input wire I_clk,I_rst_n,input wire [3:0] I_key_press,input wire I_frame_start,
 output reg [1:0] O_mode_active,output reg [1:0] O_threshold_preset,output reg O_armed,output reg O_clear_count);
 reg [1:0] S_mode_requested;
 always @(posedge I_clk) begin
  if(!I_rst_n) begin S_mode_requested<=DEFAULT_MODE;O_mode_active<=DEFAULT_MODE;O_threshold_preset<=DEFAULT_PRESET;O_armed<=0;O_clear_count<=0;end
  else begin O_clear_count<=0;if(I_key_press[0])S_mode_requested<=S_mode_requested+1'b1;if(I_key_press[1])O_armed<=~O_armed;
   if(I_key_press[2])O_clear_count<=1'b1;if(I_key_press[3])O_threshold_preset<=(O_threshold_preset==2'd2)?0:O_threshold_preset+1'b1;
   if(I_frame_start)O_mode_active<=S_mode_requested;end
 end
endmodule
