// Module: alert_control; latches armed intrusions and drives status outputs.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Outputs change after sampled events.
// Resources: 16-bit event count and programmable beep divider. TODO(阶段3): board buzzer polarity check.
module alert_control #(parameter integer HALF_PERIOD_CYCLES=50_000_000,parameter integer BEEP_COUNTER_WIDTH=26)(
 input wire I_clk,I_rst_n,I_armed,I_intrusion,I_clear_alarm,I_detected,I_motion,
 output reg O_alarm_latched,output reg [15:0] O_alarm_count,output wire O_buzzer_n,output wire [3:0] O_led);
 reg S_intrusion_d,S_beep_phase;reg[BEEP_COUNTER_WIDTH-1:0]S_beep_count;wire S_new=I_intrusion&&!S_intrusion_d;
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_intrusion_d<=0;O_alarm_latched<=0;O_alarm_count<=0;S_beep_phase<=0;S_beep_count<=0;end
  else begin S_intrusion_d<=I_intrusion;if(I_clear_alarm)begin O_alarm_latched<=0;O_alarm_count<=0;end else if(!I_armed)O_alarm_latched<=0;
   else if(S_new)begin O_alarm_latched<=1;if(!(&O_alarm_count))O_alarm_count<=O_alarm_count+1'b1;end
   if(!(I_armed&&O_alarm_latched))begin S_beep_phase<=0;S_beep_count<=0;end else if(S_beep_count>=HALF_PERIOD_CYCLES-1)begin S_beep_count<=0;S_beep_phase<=~S_beep_phase;end else S_beep_count<=S_beep_count+1'b1;
  end
 end
 assign O_buzzer_n=~(I_armed&&O_alarm_latched&&S_beep_phase);assign O_led={O_alarm_latched,I_motion,I_detected,I_armed};
endmodule
