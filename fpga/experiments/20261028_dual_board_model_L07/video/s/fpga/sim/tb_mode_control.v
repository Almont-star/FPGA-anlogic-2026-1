`timescale 1ns/1ps
module tb_mode_control;
    reg clk = 0, rst_n = 0, frame_start = 0;
    reg [3:0] key = 0;
    wire [1:0] mode, preset;
    wire [2:0] style;
    wire armed, clear_alarm;
    integer i;
    always #5 clk = ~clk;
    mode_control dut(.I_clk(clk), .I_rst_n(rst_n), .I_key_press(key), .I_frame_start(frame_start),
                     .O_mode_active(mode), .O_threshold_preset(preset), .O_style_active(style), .O_armed(armed), .O_clear_count(clear_alarm));
    initial begin
        #20 rst_n = 1;
        @(negedge clk) key = 4'b0001;
        @(negedge clk) key = 0;
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd1) $fatal(1, "mode did not change at SOF");
        for(i = 2; i < 4; i = i + 1) begin
            @(negedge clk) key = 4'b0001 << i;
            @(negedge clk) key = 0;
            if(armed || preset != 2'd1 || clear_alarm) $fatal(1, "alarm must stay inactive");
        end
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd1) $fatal(1, "other keys changed mode");
        @(negedge clk) key = 4'b0001;
        @(negedge clk) key = 0;
        @(negedge clk) frame_start = 1;
        @(negedge clk) frame_start = 0;
        if(mode != 2'd2) $fatal(1, "K1 mode sequence changed");
        for(i=1;i<=6;i=i+1)begin
            @(negedge clk)key=4'b0010;
            @(negedge clk)key=0;
            if(style!=(i-1)%6)$fatal(1,"style changed before SOF");
            @(negedge clk)frame_start=1;
            @(negedge clk)frame_start=0;
            if(mode!=0||style!=i%6||armed||clear_alarm||preset!=1)$fatal(1,"K2 six-style cycle incorrect");
        end
        @(negedge clk)key=4'b0011;
        @(negedge clk)key=0;frame_start=1;
        @(negedge clk)frame_start=0;
        if(mode!=1||style!=0)$fatal(1,"simultaneous keys: K1 must win and clear style");
        $display("tb_mode_control PASS");
        $finish;
    end
endmodule
