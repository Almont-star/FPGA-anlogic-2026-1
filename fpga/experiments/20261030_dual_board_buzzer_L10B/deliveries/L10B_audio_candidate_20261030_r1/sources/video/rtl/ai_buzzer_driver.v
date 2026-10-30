// The session timer supplies the five-second envelope; this supplies its tone.
module ai_buzzer_driver #(
    parameter integer HALF_PERIOD_CYCLES=12500
)(
    input wire I_clk,I_rst_n,I_alarm_active,I_legacy_buzzer_n,
    output wire O_buzzer_n
);
    localparam integer COUNT_BITS=HALF_PERIOD_CYCLES<2 ? 1 : $clog2(HALF_PERIOD_CYCLES);
    reg [COUNT_BITS-1:0] tone_count;
    reg tone_phase;

    always @(posedge I_clk) begin
        if(!I_rst_n || !I_alarm_active)begin
            tone_count<=0;
            tone_phase<=0;
        end else if(tone_count==HALF_PERIOD_CYCLES-1)begin
            tone_count<=0;
            tone_phase<=~tone_phase;
        end else tone_count<=tone_count+1'b1;
    end

    // A legacy steady-low request must not flatten the AI square wave.
    // The original motion output is passed through whenever AI is not sounding.
    assign O_buzzer_n=!I_rst_n ? 1'b1 :
        I_alarm_active ? tone_phase : I_legacy_buzzer_n;
endmodule
