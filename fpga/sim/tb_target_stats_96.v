`timescale 1ns/1ps
module tb_target_stats_96;
    reg clk = 0, rst_n = 0, tuser = 0, tlast = 0, tvalid = 0;
    reg [3:0] mask = 0;
    wire done, valid;
    wire [19:0] count;
    wire [11:0] min_x, max_x, min_y, max_y;
    integer xg, y;
    always #5 clk = ~clk;
    target_stats_96 dut(.I_clk(clk), .I_rst_n(rst_n), .I_tuser(tuser), .I_tlast(tlast), .I_tvalid(tvalid),
        .I_mask(mask), .O_frame_done(done), .O_target_valid(valid), .O_pixel_count(count),
        .O_min_x(min_x), .O_max_x(max_x), .O_min_y(min_y), .O_max_y(max_y));
    initial begin
        #20 rst_n = 1;
        for(y = 0; y < 720; y = y + 1) begin
            for(xg = 0; xg < 320; xg = xg + 1) begin
                @(negedge clk);
                tvalid = 1; tuser = (y == 0 && xg == 0); tlast = (xg == 319);
                mask = ((y >= 200 && y < 220) && (xg >= 100 && xg < 120)) ? 4'hf : 4'h0;
            end
        end
        @(negedge clk); tvalid = 0; tuser = 0; tlast = 0; mask = 0;
        #20;
        if(!valid || count != 20'd1600 || min_x != 12'd400 || max_x != 12'd479 || min_y != 12'd200 || max_y != 12'd219)
            $fatal(1, "target aggregation mismatch");
        $display("tb_target_stats_96 PASS");
        $finish;
    end
endmodule
