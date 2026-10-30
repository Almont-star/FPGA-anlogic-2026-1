// Module: key_control; 4-key synchronizer/debouncer.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Output: one-cycle press pulses.
// Resources/timing: 4 two-flop synchronizers and counters. TODO(阶段3): calibrate debounce period.
module key_control #(parameter integer DEBOUNCE_CYCLES=1_000_000, parameter integer COUNT_WIDTH=20)(
 input wire I_clk,I_rst_n,input wire [3:0] I_key_n,output reg [3:0] O_press);
 reg [3:0] S_sync0,S_sync1,S_stable; reg [COUNT_WIDTH-1:0] S_count[0:3]; integer i;
 always @(posedge I_clk) begin
  if(!I_rst_n) begin S_sync0<=4'hf;S_sync1<=4'hf;S_stable<=4'hf;O_press<=0;for(i=0;i<4;i=i+1)S_count[i]<=0; end
  else begin S_sync0<=I_key_n;S_sync1<=S_sync0;O_press<=0;
   for(i=0;i<4;i=i+1) if(S_sync1[i]==S_stable[i]) S_count[i]<=0;
   else if(S_count[i]>=DEBOUNCE_CYCLES-1) begin S_count[i]<=0;S_stable[i]<=S_sync1[i];if(!S_sync1[i])O_press[i]<=1'b1;end
   else S_count[i]<=S_count[i]+1'b1;
  end
 end
endmodule
