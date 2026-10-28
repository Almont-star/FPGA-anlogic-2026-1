`timescale 1ns/1ps
module tb_red_mask;
    reg [95:0] data;
    reg [1:0] preset;
    wire [3:0] mask;
    red_mask_96 dut(.I_tdata(data), .I_preset(preset), .O_mask(mask));
    initial begin
        preset = 2'd1;
        data = {24'hf02020, 24'h20f020, 24'h2020f0, 24'h804040};
        #1;
        if(mask != 4'b1000) $fatal(1, "standard red threshold mismatch: %b", mask);
        preset = 2'd0; #1;
        if(mask != 4'b1001) $fatal(1, "wide red threshold mismatch: %b", mask);
        $display("tb_red_mask PASS");
        $finish;
    end
endmodule
