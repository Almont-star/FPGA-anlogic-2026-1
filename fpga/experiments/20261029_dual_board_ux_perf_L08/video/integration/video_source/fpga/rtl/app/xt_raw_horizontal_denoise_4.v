// Two-clock RAW10 filter; horizontal neighbors share the center's CFA phase.
module xt_raw_horizontal_denoise_4 #(
    parameter integer BYPASS = 0,
    parameter integer RANGE = 8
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
    reg [39:0] previous_word;
    reg have_left;
    reg [39:0] data_stage1;
    reg valid_stage1, user_stage1, last_stage1;
    reg [9:0] dest_stage1;
    integer lane;

    function [9:0] filter_lane;
        input [39:0] current, previous;
        input integer n;
        reg [9:0] center, left2, left4, low, high;
        reg [10:0] span;
        reg [11:0] weighted;
        begin
            center = current[n*10 +: 10];
            left2 = (n < 2) ? previous[(n+2)*10 +: 10]
                            : current[(n-2)*10 +: 10];
            left4 = previous[n*10 +: 10];
            low = (center < left2) ? center : left2;
            low = (low < left4) ? low : left4;
            high = (center > left2) ? center : left2;
            high = (high > left4) ? high : left4;
            span = {1'b0, high} - {1'b0, low};
            weighted = {2'b0, center} + {2'b0, center}
                     + {2'b0, left2} + {2'b0, left4} + 12'd2;
            filter_lane = (span <= RANGE) ? weighted[11:2] : center;
        end
    endfunction

    always @(posedge I_clk) begin
        if (!I_rst_n) begin
            previous_word <= 40'd0;
            have_left <= 1'b0;
            data_stage1 <= 40'd0;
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
            // SOF may occupy an invalid cycle; word history advances only on valid.
            if (I_tuser)
                have_left <= 1'b0;
            if (I_tvalid) begin
                previous_word <= I_tdata;
                have_left <= !I_tlast;
            end
            for (lane = 0; lane < 4; lane = lane + 1) begin
                if (!I_tvalid)
                    data_stage1[lane*10 +: 10] <= 10'd0;
                else if (BYPASS || !have_left || I_tuser)
                    data_stage1[lane*10 +: 10] <= I_tdata[lane*10 +: 10];
                else
                    data_stage1[lane*10 +: 10] <= filter_lane(I_tdata, previous_word, lane);
            end
            valid_stage1 <= I_tvalid;
            user_stage1 <= I_tuser;
            last_stage1 <= I_tlast;
            dest_stage1 <= I_tdest;
            O_tdata <= data_stage1;
            O_tvalid <= valid_stage1;
            O_tuser <= user_stage1;
            O_tlast <= last_stage1;
            O_tdest <= dest_stage1;
        end
    end
endmodule
