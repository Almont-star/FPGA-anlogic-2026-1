// An approved result is separate from the receiver, which must also drain old
// transactions. Fields, source and epoch commit together in the 50 MHz domain.
module ai_visible_result #(
    parameter integer FRESH_CYCLES=100000000,
    parameter integer DISPLAY_CYCLES=500000000,
    parameter integer AGE_TICK_CYCLES=50000
)(
    input wire I_clk,I_rst_n,I_mode_enabled,I_packet_valid,I_status_fault,
    input wire [31:0] I_mode_epoch,I_transaction_epoch,
    input wire I_transaction_manual,
    input wire [2:0] I_state,
    input wire [1:0] I_identity,
    input wire I_warning,
    input wire [10:0] I_x,I_width,
    input wire [9:0] I_y,I_height,
    input wire [31:0] I_frame_id,I_inference_ms,I_perf_frame_id,
    input wire [31:0] I_capture_cycles,I_tx_cycles,I_wait_cycles,I_interval_cycles,
    input wire [2:0] I_perf_flags,
    output wire O_visible,O_result_manual,O_fresh,O_display_valid,O_stale,
    output wire [31:0] O_result_epoch,O_frame_id,O_inference_ms,O_perf_frame_id,
    output wire [31:0] O_capture_cycles,O_tx_cycles,O_wait_cycles,O_interval_cycles,
    output wire [2:0] O_perf_flags,O_state,
    output wire [1:0] O_identity,
    output wire O_warning,
    output wire [10:0] O_x,O_width,
    output wire [9:0] O_y,O_height,
    output wire [15:0] O_age_ms
);
    reg [31:0] observed_epoch,record_epoch;
    reg has_record,packet_record,manual_r,fresh_r,display_r,stale_r;
    reg [2:0] state_r,perf_flags_r;
    reg [1:0] identity_r;
    reg warning_r;
    reg [10:0] x_r,width_r;
    reg [9:0] y_r,height_r;
    reg [31:0] frame_r,infer_r,perf_frame_r,cap_r,tx_r,wait_r,interval_r;
    reg [31:0] fresh_timer,display_timer,age_tick;
    reg [15:0] age_r;
    wire current_packet=I_packet_valid && I_transaction_epoch==I_mode_epoch;
    assign O_visible=has_record && I_mode_enabled && record_epoch==I_mode_epoch;
    assign O_result_epoch=O_visible?record_epoch:32'd0;
    assign O_result_manual=O_visible && manual_r;
    assign O_fresh=O_visible && fresh_r;
    assign O_display_valid=O_visible && display_r;
    assign O_stale=O_visible && stale_r;
    assign O_state=O_visible?state_r:3'd0;
    assign O_identity=O_visible?identity_r:2'd0;
    assign O_warning=O_visible && warning_r;
    assign O_x=O_visible?x_r:11'd0;
    assign O_y=O_visible?y_r:10'd0;
    assign O_width=O_visible?width_r:11'd0;
    assign O_height=O_visible?height_r:10'd0;
    assign O_frame_id=O_visible?frame_r:32'd0;
    assign O_inference_ms=O_visible?infer_r:32'd0;
    assign O_age_ms=O_visible?age_r:16'd0;
    assign O_perf_frame_id=O_visible?perf_frame_r:32'd0;
    assign O_capture_cycles=O_visible?cap_r:32'd0;
    assign O_tx_cycles=O_visible?tx_r:32'd0;
    assign O_wait_cycles=O_visible?wait_r:32'd0;
    assign O_interval_cycles=O_visible?interval_r:32'd0;
    assign O_perf_flags=O_visible?perf_flags_r:3'd0;

    always @(posedge I_clk)begin
        if(!I_rst_n)begin
            observed_epoch<=0;record_epoch<=0;has_record<=0;packet_record<=0;
            manual_r<=0;fresh_r<=0;display_r<=0;stale_r<=0;
            state_r<=0;identity_r<=0;warning_r<=0;x_r<=0;y_r<=0;width_r<=0;height_r<=0;
            frame_r<=0;infer_r<=0;perf_frame_r<=0;cap_r<=0;tx_r<=0;wait_r<=0;interval_r<=0;perf_flags_r<=0;
            fresh_timer<=0;display_timer<=0;age_tick<=0;age_r<=0;
        end else begin
            observed_epoch<=I_mode_epoch;
            if(!I_mode_enabled || observed_epoch!=I_mode_epoch)begin
                has_record<=0;packet_record<=0;record_epoch<=I_mode_epoch;
                manual_r<=0;fresh_r<=0;display_r<=0;stale_r<=0;
                state_r<=0;identity_r<=0;warning_r<=0;x_r<=0;y_r<=0;width_r<=0;height_r<=0;
                frame_r<=0;infer_r<=0;perf_frame_r<=0;cap_r<=0;tx_r<=0;wait_r<=0;interval_r<=0;perf_flags_r<=0;
                fresh_timer<=0;display_timer<=0;age_tick<=0;age_r<=0;
            end else if(current_packet)begin
                has_record<=1;packet_record<=1;record_epoch<=I_mode_epoch;
                manual_r<=I_transaction_manual;fresh_r<=1;stale_r<=0;
                display_r<=I_state==1 || I_state==2;
                state_r<=I_state;identity_r<=I_identity;warning_r<=I_warning;
                x_r<=I_x;y_r<=I_y;width_r<=I_width;height_r<=I_height;
                frame_r<=I_frame_id;infer_r<=I_inference_ms;
                // TX publishes performance on this same edge. Attach it later,
                // only when frame and epoch both match the committed result.
                perf_frame_r<=0;cap_r<=0;tx_r<=0;wait_r<=0;interval_r<=0;perf_flags_r<=0;
                fresh_timer<=0;display_timer<=0;age_tick<=0;age_r<=0;
            end else if(I_status_fault)begin
                has_record<=1;packet_record<=0;record_epoch<=I_mode_epoch;
                manual_r<=0;fresh_r<=1;display_r<=0;stale_r<=0;
                state_r<=I_state;identity_r<=0;warning_r<=0;x_r<=0;y_r<=0;width_r<=0;height_r<=0;
                frame_r<=0;infer_r<=0;perf_frame_r<=0;cap_r<=0;tx_r<=0;wait_r<=0;interval_r<=0;perf_flags_r<=0;
                fresh_timer<=0;display_timer<=0;age_tick<=0;age_r<=0;
            end else if(has_record)begin
                if(age_r!=16'hffff)begin
                    if(age_tick>=AGE_TICK_CYCLES-1)begin age_tick<=0;age_r<=age_r+1'b1;end
                    else age_tick<=age_tick+1'b1;
                end
                if(fresh_r)begin
                    if(fresh_timer>=FRESH_CYCLES-1)begin fresh_timer<=0;fresh_r<=0;end
                    else fresh_timer<=fresh_timer+1'b1;
                end
                if(display_r)begin
                    if(display_timer>=DISPLAY_CYCLES-1)begin
                        display_r<=0;stale_r<=0;identity_r<=0;warning_r<=0;
                        x_r<=0;y_r<=0;width_r<=0;height_r<=0;
                    end else begin
                        display_timer<=display_timer+1'b1;
                        if(display_timer>=FRESH_CYCLES-1)stale_r<=1;
                    end
                end
                if(packet_record && I_transaction_epoch==record_epoch &&
                   I_perf_frame_id==frame_r && I_perf_flags[0])begin
                    perf_frame_r<=I_perf_frame_id;perf_flags_r<=I_perf_flags;
                    cap_r<=I_capture_cycles;tx_r<=I_tx_cycles;wait_r<=I_wait_cycles;interval_r<=I_interval_cycles;
                end
            end
        end
    end
endmodule
