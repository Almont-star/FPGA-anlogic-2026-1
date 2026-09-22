module alert_control #(
    parameter integer HALF_PERIOD_CYCLES = 26'd50_000_000
)(
    input  wire        I_clk,
    input  wire        I_rst_n,
    input  wire        I_armed,
    input  wire        I_intrusion,
    input  wire        I_clear_alarm,
    input  wire        I_detected,
    input  wire        I_motion,
    output reg         O_alarm_latched,
    output reg [15:0]  O_alarm_count,
    output wire        O_buzzer_n,
    output wire [3:0]  O_led
);
    reg S_intrusion_d, S_beep_phase;
    reg [25:0] S_beep_count;
    wire S_new_alarm = I_intrusion && !S_intrusion_d;

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_intrusion_d <= 1'b0; O_alarm_latched <= 1'b0; O_alarm_count <= 16'd0;
            S_beep_phase <= 1'b0; S_beep_count <= 26'd0;
        end else begin
            S_intrusion_d <= I_intrusion;
            if(I_clear_alarm) begin
                O_alarm_latched <= 1'b0;
                O_alarm_count <= 16'd0;
            end else if(!I_armed)
                O_alarm_latched <= 1'b0;
            else if(S_new_alarm) begin
                O_alarm_latched <= 1'b1;
                if(O_alarm_count != 16'hffff)
                    O_alarm_count <= O_alarm_count + 1'b1;
            end
            if(!(I_armed && O_alarm_latched)) begin
                S_beep_phase <= 1'b0;
                S_beep_count <= 26'd0;
            end else if(S_beep_count == HALF_PERIOD_CYCLES - 1) begin
                S_beep_count <= 26'd0;
                S_beep_phase <= ~S_beep_phase;
            end else
                S_beep_count <= S_beep_count + 1'b1;
        end
    end

    assign O_buzzer_n = ~(I_armed && O_alarm_latched && S_beep_phase);
    assign O_led = {O_alarm_latched, I_motion, I_detected, I_armed};
endmodule
