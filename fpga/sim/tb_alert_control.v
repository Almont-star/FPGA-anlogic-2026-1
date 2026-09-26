`timescale 1ns/1ps
module tb_alert_control;
 reg clk=0,rst_n=0,armed=0,intrusion=0,clear=0,detected=0,motion=0;wire alarm,buzzer;wire[15:0]count;wire[3:0]led;always#5 clk=~clk;
 alert_control #(.HALF_PERIOD_CYCLES(2),.BEEP_COUNTER_WIDTH(2))dut(.I_clk(clk),.I_rst_n(rst_n),.I_armed(armed),.I_intrusion(intrusion),.I_clear_alarm(clear),.I_detected(detected),.I_motion(motion),.O_alarm_latched(alarm),.O_alarm_count(count),.O_buzzer_n(buzzer),.O_led(led));
 initial begin repeat(2)@(posedge clk);rst_n=1;armed=1;@(negedge clk);intrusion=1;@(negedge clk);intrusion=0;@(posedge clk);if(!alarm||count!=1)$fatal(1,"alarm latch failed");clear=1;@(negedge clk);@(posedge clk);clear=0;@(posedge clk);if(alarm||count!=0)$fatal(1,"clear failed");$display("tb_alert_control PASS");$finish;end
endmodule
