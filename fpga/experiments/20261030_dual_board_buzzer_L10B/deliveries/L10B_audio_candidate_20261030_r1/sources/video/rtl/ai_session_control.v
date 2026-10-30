// Only authenticated results from the active mode epoch may become visible.
// Transport completion remains independent, so disabled sessions can drain.
module ai_session_control #(
    parameter integer ALARM_CYCLES=250000000
)(
    input wire I_clk,I_rst_n,I_mode_enabled,
    input wire [31:0] I_mode_epoch,I_transaction_epoch,
    input wire I_packet_valid,I_transaction_manual,I_status_fault,
    input wire [2:0] I_state,
    output reg O_view_valid,O_result_manual,
    output wire O_result_current,O_alarm_active,O_buzzer_n
);
    localparam integer TIMER_BITS=ALARM_CYCLES<2?1:$clog2(ALARM_CYCLES+1);
    reg [TIMER_BITS-1:0] alarm_remaining;
    reg [31:0] observed_epoch;
    wire epoch_changed=I_mode_epoch!=observed_epoch;
    assign O_result_current=I_mode_enabled && !epoch_changed && I_packet_valid &&
                            I_transaction_epoch==I_mode_epoch;
    assign O_alarm_active=alarm_remaining!=0;
    assign O_buzzer_n=~O_alarm_active;

    always @(posedge I_clk) begin
        if(!I_rst_n)begin
            observed_epoch<=0;O_view_valid<=0;O_result_manual<=0;alarm_remaining<=0;
        end else begin
            observed_epoch<=I_mode_epoch;
            if(!I_mode_enabled || epoch_changed)begin
                O_view_valid<=0;O_result_manual<=0;alarm_remaining<=0;
            end else begin
                if(O_result_current)begin
                    O_view_valid<=1;
                    O_result_manual<=I_transaction_manual;
                end else if(I_status_fault)begin
                    O_view_valid<=1;O_result_manual<=0;
                end
                if(O_result_current && I_state==3'd2)
                    alarm_remaining<=ALARM_CYCLES;
                else if(alarm_remaining!=0)
                    alarm_remaining<=alarm_remaining-1'b1;
            end
        end
    end
endmodule
