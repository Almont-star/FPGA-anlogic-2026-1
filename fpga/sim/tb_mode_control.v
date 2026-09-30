`timescale 1ns/1ps
module tb_mode_control;
    reg clk = 0, rst_n = 0, frame_start = 0;
    reg [3:0] key = 0;
    wire [1:0] mode, preset;
    wire armed, clear_alarm;
    integer i;
    always #5 clk = ~clk;
    mode_control dut(.I_clk(clk), .I_rst_n(rst_n), .I_key_press(key), .I_frame_start(frame_start),
                     .O_mode_active(mode), .O_threshold_preset(preset), .O_armed(armed), .O_clear_count(clear_alarm));
    initial begin
        #20 rst_n = 1;
        @(negedge clk) key = 4'b0001;
        @(negedge clk) key = 0;
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd1) $fatal(1, "mode did not change at SOF");
        for(i = 1; i < 4; i = i + 1) begin
            @(negedge clk) key = 4'b0001 << i;
            @(negedge clk) key = 0;
            if(armed || preset != 2'd1 || clear_alarm) $fatal(1, "KEY2-KEY4 must be inactive");
        end
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd1) $fatal(1, "other keys changed mode");
        @(negedge clk) key = 4'b0001;
        @(negedge clk) key = 0;
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd2) $fatal(1, "K1 mode sequence changed");
        $display("tb_mode_control PASS");
        $finish;
    end
endmodule
