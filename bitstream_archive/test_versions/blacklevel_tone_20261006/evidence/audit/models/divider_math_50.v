`timescale 1ns/1ps
// Simulation-only replacement for the vendor divider in the full-frame stream
// test. Arithmetic and 50 output stages are modeled; vendor netlist is tested
// separately. Reset is deliberately output-only, matching the reference IP.
module divider(
    input clk, rst, start,
    input [31:0] denominator,
    input [47:0] numerator,
    output [47:0] quotient,
    output done
);
    reg [47:0] q [0:49];
    reg [49:0] valid = 0;
    integer k;
    always @(posedge clk) begin
        q[0] <= denominator == 0 ? 48'hffffffffffff : numerator / denominator;
        valid[0] <= start;
        for(k=1;k<50;k=k+1) begin
            q[k] <= q[k-1];
            valid[k] <= valid[k-1];
        end
    end
    assign quotient = rst ? 48'd0 : q[49];
    assign done = rst ? 1'b0 : valid[49];
endmodule
