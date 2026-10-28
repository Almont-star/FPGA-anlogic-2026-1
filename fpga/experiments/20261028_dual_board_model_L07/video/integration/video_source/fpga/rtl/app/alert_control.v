// Module: alert_control; drives active alarm and counts alarm entries.
// Clock/reset: I_clk, synchronous active-low I_rst_n. Outputs change after sampled events.
// Resources: 16-bit event count and programmable beep divider. TODO(阶段3): board buzzer polarity check.
module alert_control #(parameter integer HALF_PERIOD_CYCLES=50_000_000,parameter integer BEEP_COUNTER_WIDTH=26)(
 input wire I_clk,I_rst_n,I_armed,I_intrusion,I_clear_count,I_detected,I_motion,
 output wire O_alarm_active,output reg [15:0] O_alarm_count,output wire O_buzzer_n,output wire [3:0] O_led);
 reg S_alarm_d,S_beep_phase;reg[BEEP_COUNTER_WIDTH-1:0]S_beep_count;
 wire S_alarm=I_armed&&I_intrusion;
 always@(posedge I_clk)begin
  if(!I_rst_n)begin S_alarm_d<=0;O_alarm_count<=0;S_beep_phase<=0;S_beep_count<=0;end
  else begin S_alarm_d<=S_alarm;if(I_clear_count)O_alarm_count<=0;
   else if(S_alarm&&!S_alarm_d&&!(&O_alarm_count))O_alarm_count<=O_alarm_count+1'b1;
   if(!S_alarm)begin S_beep_phase<=0;S_beep_count<=0;end else if(S_beep_count>=HALF_PERIOD_CYCLES-1)begin S_beep_count<=0;S_beep_phase<=~S_beep_phase;end else S_beep_count<=S_beep_count+1'b1;
  end
 end
 assign O_alarm_active=S_alarm;
 assign O_buzzer_n=~(S_alarm&&S_beep_phase);assign O_led={S_alarm,I_motion,I_detected,I_armed};
endmodule
