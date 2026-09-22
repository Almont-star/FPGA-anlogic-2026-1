`timescale 1ns/1ps
module tb_motion_intrusion;
    reg clk = 0, rst_n = 0, frame_done = 0, armed = 1, valid = 0;
    reg [11:0] min_x = 0, max_x = 0, min_y = 0, max_y = 0;
    wire detected, motion, intrusion;
    always #5 clk = ~clk;
    motion_intrusion dut(.I_clk(clk), .I_rst_n(rst_n), .I_frame_done(frame_done), .I_armed(armed),
        .I_target_valid(valid), .I_min_x(min_x), .I_max_x(max_x), .I_min_y(min_y), .I_max_y(max_y),
        .O_detected(detected), .O_motion(motion), .O_intrusion(intrusion));
    task frame;
        input [11:0] x0; input [11:0] x1; input [11:0] y0; input [11:0] y1;
        begin
            @(negedge clk); valid=1; min_x=x0; max_x=x1; min_y=y0; max_y=y1; frame_done=1;
            @(negedge clk); frame_done=0;
        end
    endtask
    initial begin
        #20 rst_n=1;
        frame(12'd400,12'd430,12'd250,12'd280);
        if(motion || intrusion) $fatal(1, "first frame must not alarm");
        frame(12'd430,12'd460,12'd250,12'd280);
        if(!detected || !motion || !intrusion) $fatal(1, "moving ROI target must alarm");
        $display("tb_motion_intrusion PASS");
        $finish;
    end
endmodule
