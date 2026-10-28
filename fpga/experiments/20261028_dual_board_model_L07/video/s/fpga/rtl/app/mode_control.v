`include "xt_params.vh"
// K1 selects M0..M3; K2 selects six styles. K1 wins simultaneous presses.
// Requests commit at SOF. K3/K4 inactive; alarm stays disabled.
module mode_control #(parameter [1:0] DEFAULT_MODE=`XT_MODE_RAW, parameter [1:0] DEFAULT_PRESET=2'd1)(
 input wire I_clk,I_rst_n,input wire [3:0] I_key_press,input wire I_frame_start,
 output reg [1:0] O_mode_active,output reg [1:0] O_threshold_preset,output reg[2:0]O_style_active,
 output wire[1:0]O_mode_requested,output wire[2:0]O_style_requested,output reg O_armed,output reg O_clear_count);
 reg [1:0] S_mode_requested;
 reg[2:0]S_style_requested;
 assign O_mode_requested=S_mode_requested;
 assign O_style_requested=S_style_requested;
 always @(posedge I_clk) begin
  if(!I_rst_n) begin S_mode_requested<=DEFAULT_MODE;S_style_requested<=`XT_STYLE_RAW;O_mode_active<=DEFAULT_MODE;O_style_active<=`XT_STYLE_RAW;O_threshold_preset<=DEFAULT_PRESET;O_armed<=0;O_clear_count<=0;end
  else begin O_clear_count<=0;O_armed<=0;O_threshold_preset<=DEFAULT_PRESET;
   if(I_key_press[0])begin S_mode_requested<=S_mode_requested+1'b1;S_style_requested<=`XT_STYLE_RAW;end
   else if(I_key_press[1])begin S_mode_requested<=`XT_MODE_RAW;S_style_requested<=(S_style_requested==`XT_STYLE_DUOTONE)?`XT_STYLE_RAW:S_style_requested+1'b1;end
   if(I_frame_start)begin O_mode_active<=S_mode_requested;O_style_active<=S_style_requested;end end
 end
endmodule
