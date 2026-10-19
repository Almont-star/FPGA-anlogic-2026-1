// RAW10 correction; MODE 3 applies saturated linear 4x before RAW8 conversion.
module xt_raw_blacklevel_tone #(
    parameter integer MODE = 0,
    parameter [9:0] BLACK_LEVEL = 10'd64
) (
    input wire I_clk,
    input wire I_rst_n,
    input wire [39:0] I_tdata,
    input wire I_tvalid,
    input wire I_tuser,
    input wire I_tlast,
    input wire [9:0] I_tdest,
    output reg [39:0] O_tdata,
    output reg O_tvalid,
    output reg O_tuser,
    output reg O_tlast,
    output reg [9:0] O_tdest
);
    reg [39:0] raw_stage1;
    reg [39:0] black_stage1;
    reg valid_stage1, user_stage1, last_stage1;
    reg [9:0] dest_stage1;
    integer lane;

    function [9:0] shadow_lift;
        input [9:0] value;
        reg [13:0] z, delta, mapped;
        begin
            z = {4'b0, value};
            delta = 14'd0;
            if (z <= 14'd4)
                mapped = z << 2;
            else if (z <= 14'd32) begin
                delta = z - 14'd4;
                mapped = 14'd16 + (delta << 3) + (delta << 2);
            end else if (z <= 14'd64) begin
                delta = z - 14'd32;
                mapped = 14'd352 + (delta << 2) + delta;
            end else if (z <= 14'd128) begin
                delta = z - 14'd64;
                mapped = 14'd512 + (delta << 1) + delta;
            end else if (z <= 14'd256)
                mapped = 14'd704 + z - 14'd128;
            else if (z <= 14'd512) begin
                delta = z - 14'd256;
                mapped = 14'd832 + (delta >> 1);
            end else if (z < 14'd959) begin
                delta = z - 14'd512;
                mapped = 14'd960 + (delta >> 3) + (delta >> 6);
            end else
                mapped = 14'd1023;
            shadow_lift = (mapped > 14'd1023) ? 10'd1023 : mapped[9:0];
        end
    endfunction

    always @(posedge I_clk) begin
        if (!I_rst_n) begin
            raw_stage1 <= 40'd0;
            black_stage1 <= 40'd0;
            valid_stage1 <= 1'b0;
            user_stage1 <= 1'b0;
            last_stage1 <= 1'b0;
            dest_stage1 <= 10'd0;
            O_tdata <= 40'd0;
            O_tvalid <= 1'b0;
            O_tuser <= 1'b0;
            O_tlast <= 1'b0;
            O_tdest <= 10'd0;
        end else begin
            // Metadata is not gated by valid: SOF may occupy a separate cycle.
            valid_stage1 <= I_tvalid;
            user_stage1 <= I_tuser;
            last_stage1 <= I_tlast;
            dest_stage1 <= I_tdest;
            raw_stage1 <= I_tvalid ? I_tdata : 40'd0;
            for (lane = 0; lane < 4; lane = lane + 1)
                black_stage1[lane*10 +: 10] <=
                    (I_tvalid && I_tdata[lane*10 +: 10] > BLACK_LEVEL)
                    ? I_tdata[lane*10 +: 10] - BLACK_LEVEL : 10'd0;

            O_tvalid <= valid_stage1;
            O_tuser <= user_stage1;
            O_tlast <= last_stage1;
            O_tdest <= dest_stage1;
            for (lane = 0; lane < 4; lane = lane + 1) begin
                if (!valid_stage1)
                    O_tdata[lane*10 +: 10] <= 10'd0;
                else if (MODE == 0)
                    O_tdata[lane*10 +: 10] <= raw_stage1[lane*10 +: 10];
                else if (MODE == 1)
                    O_tdata[lane*10 +: 10] <= black_stage1[lane*10 +: 10];
                else if (MODE == 3)
                    O_tdata[lane*10 +: 10] <= (black_stage1[lane*10 +: 10] > 10'd255)
                        ? 10'd1023 : {black_stage1[lane*10 +: 8], 2'b00};
                else
                    O_tdata[lane*10 +: 10] <= shadow_lift(black_stage1[lane*10 +: 10]);
            end
        end
    end
endmodule
