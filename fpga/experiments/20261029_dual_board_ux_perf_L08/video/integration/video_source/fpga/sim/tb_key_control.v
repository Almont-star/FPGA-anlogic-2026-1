`timescale 1ns/1ps
module tb_key_control;
    reg clk = 0, rst_n = 0;
    reg [3:0] key_n = 4'hf;
    wire [3:0] press;
    always #5 clk = ~clk;
    key_control #(.DEBOUNCE_CYCLES(2)) dut(.I_clk(clk), .I_rst_n(rst_n), .I_key_n(key_n), .O_press(press));
    initial begin
        #20 rst_n=1;
        @(negedge clk) key_n[0]=0;
        repeat(4) @(posedge clk);
        #1 if(press != 4'b0001) $fatal(1, "debounced press missing");
        @(negedge clk) key_n[0]=1;
        repeat(4) @(posedge clk);
        $display("tb_key_control PASS");
        $finish;
    end
endmodule
