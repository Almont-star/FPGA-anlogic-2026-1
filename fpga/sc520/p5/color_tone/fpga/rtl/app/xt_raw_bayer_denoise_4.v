// Causal Bayer denoise: only samples at the same CFA phase participate.
// Four-pixel stream, four clocks of latency, no frame-tail flush required.
module xt_raw_bayer_denoise_4 #(
    parameter integer WIDTH=1280,
    parameter integer BYPASS=0,
    parameter integer ROW_RANGE=16,
    parameter integer MAX_CORRECTION=12,
    parameter integer IMPULSE_ENABLE=1,
    parameter integer FLAT_AVERAGE=1,
    parameter integer IMPULSE_RANGE=16,
    parameter integer IMPULSE_MARGIN=12
)(
    input wire I_clk, I_rst_n,
    input wire [39:0] I_tdata,
    input wire I_tvalid, I_tuser, I_tlast,
    input wire [9:0] I_tdest,
    output reg [39:0] O_tdata,
    output reg O_tvalid, O_tuser, O_tlast,
    output reg [9:0] O_tdest
);
    localparam integer GROUPS=WIDTH/4;
    reg [39:0] two_rows[0:2*GROUPS-1];
    reg [39:0] four_rows[0:2*GROUPS-1];
    reg [9:0] xpos, ypos;
    wire [9:0] bx=I_tuser ? 10'd0:xpos;
    wire [9:0] by=I_tuser ? 10'd0:ypos;
    wire [10:0] address=(by[0] ? GROUPS:0)+bx;
    reg [39:0] row0_a,row2_a,row4_a;
    reg [39:0] prev0,prev2,prev4;
    reg [39:0] median0_b,median2_b,median4_b,original_b;
    reg [39:0] median_c,low_c,high_c,original_c;
    reg [39:0] neighbor_low_b,neighbor_high_b,neighbor_low_c,neighbor_high_c;
    reg [47:0] sum_left_b,sum_row2_b,sum_row4_b;
    reg [39:0] average_c;
    reg [12:0] meta_a,meta_b,meta_c;
    reg inside_a,inside_b,inside_c;
    integer lane;

    function [9:0] median3;
        input [9:0] a,b,c;
        begin
            median3=(a>b) ? ((b>c) ? b:((a>c) ? c:a))
                           : ((a>c) ? a:((b>c) ? c:b));
        end
    endfunction
    function [9:0] minimum3;
        input [9:0] a,b,c;
        begin minimum3=(a<b) ? ((a<c) ? a:c):((b<c) ? b:c); end
    endfunction
    function [9:0] maximum3;
        input [9:0] a,b,c;
        begin maximum3=(a>b) ? ((a>c) ? a:c):((b>c) ? b:c); end
    endfunction
    function [9:0] horizontal;
        input [39:0] current,previous;
        input integer n;
        reg [9:0] left2,left4;
        begin
            left4=previous[n*10+:10];
            left2=(n<2) ? previous[(n+2)*10+:10]:current[(n-2)*10+:10];
            horizontal=median3(current[n*10+:10],left2,left4);
        end
    endfunction
    // The current pixel is deliberately excluded from this consensus test.
    function [9:0] neighbor_extreme;
        input [39:0] current,previous,row2,previous2,row4,previous4;
        input integer n;
        input high;
        reg [9:0] left2,left4,a,b;
        begin
            left4=previous[n*10+:10];
            left2=(n<2) ? previous[(n+2)*10+:10]:current[(n-2)*10+:10];
            if(high) begin
                a=maximum3(row2[n*10+:10],previous2[n*10+:10],
                    (n<2) ? previous2[(n+2)*10+:10]:row2[(n-2)*10+:10]);
                b=maximum3(row4[n*10+:10],previous4[n*10+:10],
                    (n<2) ? previous4[(n+2)*10+:10]:row4[(n-2)*10+:10]);
                neighbor_extreme=maximum3((left2>left4 ? left2:left4),a,b);
            end else begin
                a=minimum3(row2[n*10+:10],previous2[n*10+:10],
                    (n<2) ? previous2[(n+2)*10+:10]:row2[(n-2)*10+:10]);
                b=minimum3(row4[n*10+:10],previous4[n*10+:10],
                    (n<2) ? previous4[(n+2)*10+:10]:row4[(n-2)*10+:10]);
                neighbor_extreme=minimum3((left2<left4 ? left2:left4),a,b);
            end
        end
    endfunction
    function [11:0] row_sum;
        input [39:0] current,previous;
        input integer n;
        input left_only;
        reg [9:0] left2,left4;
        begin
            left4=previous[n*10+:10];
            left2=(n<2) ? previous[(n+2)*10+:10]:current[(n-2)*10+:10];
            // The +4 in the two-sample row supplies round-to-nearest for /8.
            row_sum={2'b0,left2}+{2'b0,left4}+
                (left_only ? 12'd4:{2'b0,current[n*10+:10]});
        end
    endfunction
    function [9:0] neighbor_average;
        input [11:0] a,b,c;
        reg [13:0] total;
        begin total={2'b0,a}+{2'b0,b}+{2'b0,c};neighbor_average=total[12:3];end
    endfunction
    function [9:0] filtered;
        input [9:0] original,middle,lo,hi,neighbor_lo,neighbor_hi,average;
        input active;
        reg [10:0] difference,span,neighbor_span;
        reg impulse;
        begin
            difference=(original>middle) ? {1'b0,original}-{1'b0,middle}
                                         : {1'b0,middle}-{1'b0,original};
            span={1'b0,hi}-{1'b0,lo};
            neighbor_span={1'b0,neighbor_hi}-{1'b0,neighbor_lo};
            // Retain the F9 small-noise rule. A larger outlier is replaced
            // only when all eight same-CFA neighbors agree, including both
            // older rows and both pixels to the left. Arithmetic is widened
            // so values near RAW10 white/black cannot wrap around.
            impulse=IMPULSE_ENABLE && neighbor_span<=IMPULSE_RANGE &&
                (({1'b0,original}>{1'b0,neighbor_hi}+IMPULSE_MARGIN) ||
                 ({1'b0,original}+IMPULSE_MARGIN<{1'b0,neighbor_lo}));
            filtered=original;
            if(!BYPASS && active)begin
                if(span<=ROW_RANGE && difference<=MAX_CORRECTION)
                    filtered=(FLAT_AVERAGE && neighbor_span<=IMPULSE_RANGE) ? average:middle;
                if(impulse)filtered=FLAT_AVERAGE ? average:middle;
            end
        end
    endfunction

    // Read-before-write history retains rows y-2 and y-4 for each parity.
    // Memories are not reset. The first four rows explicitly pass through,
    // so stale memory from an earlier frame/reset is never used for filtering.
    always @(posedge I_clk) begin
        if(I_rst_n && I_tvalid) begin
            two_rows[address]<=I_tdata;
            four_rows[address]<=two_rows[address];
        end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            xpos<=0; ypos<=0;
            row0_a<=0;row2_a<=0;row4_a<=0;
            prev0<=0;prev2<=0;prev4<=0;
            median0_b<=0;median2_b<=0;median4_b<=0;original_b<=0;
            median_c<=0;low_c<=0;high_c<=0;original_c<=0;
            neighbor_low_b<=0;neighbor_high_b<=0;neighbor_low_c<=0;neighbor_high_c<=0;
            sum_left_b<=0;sum_row2_b<=0;sum_row4_b<=0;average_c<=0;
            meta_a<=0;meta_b<=0;meta_c<=0;
            inside_a<=0;inside_b<=0;inside_c<=0;
            O_tdata<=0;O_tvalid<=0;O_tuser<=0;O_tlast<=0;O_tdest<=0;
        end else begin
            if(I_tuser) begin xpos<=0;ypos<=0;end
            if(I_tvalid) begin
                xpos<=I_tlast ? 10'd0:bx+1'b1;
                ypos<=I_tlast ? by+1'b1:by;
                row0_a<=I_tdata;
                row2_a<=two_rows[address];
                row4_a<=four_rows[address];
            end
            meta_a<={I_tdest,I_tuser,I_tlast,I_tvalid};
            inside_a<=by>=4 && bx>=1;

            if(meta_a[0]) begin
                for(lane=0;lane<4;lane=lane+1) begin
                    median0_b[lane*10+:10]<=horizontal(row0_a,prev0,lane);
                    median2_b[lane*10+:10]<=horizontal(row2_a,prev2,lane);
                    median4_b[lane*10+:10]<=horizontal(row4_a,prev4,lane);
                    neighbor_low_b[lane*10+:10]<=neighbor_extreme(row0_a,prev0,row2_a,prev2,row4_a,prev4,lane,1'b0);
                    neighbor_high_b[lane*10+:10]<=neighbor_extreme(row0_a,prev0,row2_a,prev2,row4_a,prev4,lane,1'b1);
                    sum_left_b[lane*12+:12]<=row_sum(row0_a,prev0,lane,1'b1);
                    sum_row2_b[lane*12+:12]<=row_sum(row2_a,prev2,lane,1'b0);
                    sum_row4_b[lane*12+:12]<=row_sum(row4_a,prev4,lane,1'b0);
                end
                prev0<=row0_a;prev2<=row2_a;prev4<=row4_a;
            end
            original_b<=row0_a;
            meta_b<=meta_a;inside_b<=inside_a;

            for(lane=0;lane<4;lane=lane+1) begin
                median_c[lane*10+:10]<=median3(median0_b[lane*10+:10],median2_b[lane*10+:10],median4_b[lane*10+:10]);
                low_c[lane*10+:10]<=minimum3(median0_b[lane*10+:10],median2_b[lane*10+:10],median4_b[lane*10+:10]);
                high_c[lane*10+:10]<=maximum3(median0_b[lane*10+:10],median2_b[lane*10+:10],median4_b[lane*10+:10]);
                average_c[lane*10+:10]<=neighbor_average(sum_left_b[lane*12+:12],sum_row2_b[lane*12+:12],sum_row4_b[lane*12+:12]);
            end
            original_c<=original_b;
            neighbor_low_c<=neighbor_low_b;neighbor_high_c<=neighbor_high_b;
            meta_c<=meta_b;inside_c<=inside_b;

            for(lane=0;lane<4;lane=lane+1)
                O_tdata[lane*10+:10]<=meta_c[0] ? filtered(original_c[lane*10+:10],median_c[lane*10+:10],
                    low_c[lane*10+:10],high_c[lane*10+:10],
                    neighbor_low_c[lane*10+:10],neighbor_high_c[lane*10+:10],average_c[lane*10+:10],inside_c):10'd0;
            {O_tdest,O_tuser,O_tlast,O_tvalid}<=meta_c;
        end
    end
endmodule
