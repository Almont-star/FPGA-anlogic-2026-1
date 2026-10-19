// Lightweight horizontal 1x3 filter. No line/frame RAM or temporal averaging.
// Four registered stages in both processing and bypass (sample n -> n+3).
module xt_detail_enhance_hdmi #(
    parameter integer IMG_WIDTH = 1280,
    parameter PROTECT_MIXER_OSD = 1'b1
)(
    input wire I_clk, I_rst_n, I_enable,
    input wire I_video_vsync, I_video_hsync, I_video_de,
    input wire [23:0] I_video_data,
    output wire O_video_vsync, O_video_hsync, O_video_de,
    output reg [23:0] O_video_data
);
    function [7:0] luma;
        input [23:0] rgb;
        reg [9:0] sum;
        begin
            sum = {2'b0,rgb[23:16]} + {1'b0,rgb[15:8],1'b0} + {2'b0,rgb[7:0]};
            luma = sum[9:2];
        end
    endfunction
    function [7:0] minimum;
        input [7:0] a,b,c;
        begin minimum = (a < b) ? ((a < c) ? a : c) : ((b < c) ? b : c); end
    endfunction
    function [7:0] maximum;
        input [7:0] a,b,c;
        begin maximum = (a > b) ? ((a > c) ? a : c) : ((b > c) ? b : c); end
    endfunction
    function [7:0] median;
        input [7:0] a,b,c;
        begin
            if(a < b) median = (b < c) ? b : ((a < c) ? c : a);
            else median = (a < c) ? a : ((b < c) ? c : b);
        end
    endfunction
    function signed [5:0] correction;
        input [7:0] center, mid, low, high, blur;
        reg signed [9:0] detail, delta, target;
        begin
            delta = 0;
            if((high-low) <= 8'd12) begin
                // Move toward the median by half, limited to two levels.
                detail = $signed({1'b0,mid}) - $signed({1'b0,center});
                delta = detail < 0 ? -((-detail) >>> 1) : (detail >>> 1);
                if(delta > 2) delta = 2;
                if(delta < -2) delta = -2;
            end else begin
                // Quarter-strength unsharp mask, deadband and no local overshoot.
                detail = $signed({1'b0,center}) - $signed({1'b0,blur});
                if(detail >= 4) delta = detail >>> 2;
                else if(detail <= -4) delta = -((-detail) >>> 2);
                if(delta > 4) delta = 4;
                if(delta < -4) delta = -4;
                target = $signed({1'b0,center}) + delta;
                if(target > $signed({1'b0,high})) delta = $signed({1'b0,high}) - $signed({1'b0,center});
                if(target < $signed({1'b0,low})) delta = $signed({1'b0,low}) - $signed({1'b0,center});
            end
            correction = delta[5:0];
        end
    endfunction
    function [7:0] clip_channel;
        input [7:0] channel;
        input signed [5:0] delta;
        reg signed [9:0] sum;
        begin
            sum = $signed({1'b0,channel}) + delta;
            if(sum < 0) clip_channel = 0;
            else if(sum > 255) clip_channel = 255;
            else clip_channel = sum[7:0];
        end
    endfunction

    reg prev_vs, prev_de, line_seen, enable_frame;
    reg [11:0] x,y, prev_x,prev_y;
    reg [23:0] prev_rgb;
    reg [7:0] left_luma, center_luma;
    reg left_de, center_enabled;
    reg [3:0] vs_pipe,hs_pipe,de_pipe;
    wire frame_start = I_video_vsync && !prev_vs;
    wire [11:0] x_now = (!prev_de || frame_start) ? 12'd0 : x + 1'b1;
    wire [11:0] y_now = frame_start ? 12'd0 :
        ((!prev_de && I_video_de) ? (line_seen ? y + 1'b1 : 12'd0) : y);
    wire [7:0] right_luma = luma(I_video_data);
    wire [7:0] low_now = minimum(left_luma,center_luma,right_luma);
    wire [7:0] high_now = maximum(left_luma,center_luma,right_luma);
    wire [9:0] blur_sum = {2'b0,left_luma} + {1'b0,center_luma,1'b0} + {2'b0,right_luma} + 10'd2;
    // Include the one-pixel neighborhood margin so glyphs cannot bleed into camera pixels.
    wire protected_pixel = PROTECT_MIXER_OSD &&
        (((prev_x < 12'd161) && (prev_y < 12'd160)) ||
         ((prev_x >= 12'd374) && (prev_x < 12'd576) && (prev_y >= 12'd120) && (prev_y < 12'd144)));
    wire process_center = center_enabled && left_de && prev_de && I_video_de &&
        (prev_x > 0) && (prev_x < IMG_WIDTH-1) && !protected_pixel;
    reg [7:0] c1,m1,lo1,hi1,b1;
    reg enable1;
    reg [23:0] rgb1,rgb2;
    reg signed [5:0] delta2;

    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            prev_vs<=0; prev_de<=0; line_seen<=0; enable_frame<=0;
            x<=0; y<=0; prev_x<=0; prev_y<=0; prev_rgb<=0;
            left_luma<=0; center_luma<=0; left_de<=0; center_enabled<=0;
            vs_pipe<=0; hs_pipe<=0; de_pipe<=0;
            c1<=0; m1<=0; lo1<=0; hi1<=0; b1<=0; enable1<=0;
            rgb1<=0; rgb2<=0; delta2<=0; O_video_data<=0;
        end else begin
            prev_vs<=I_video_vsync; prev_de<=I_video_de;
            if(frame_start) begin enable_frame<=I_enable; line_seen<=I_video_de; x<=0; y<=0; end
            else if(I_video_de) begin x<=x_now; y<=y_now; line_seen<=1; end
            prev_x<=x_now; prev_y<=y_now; prev_rgb<=I_video_data;
            center_enabled<=frame_start ? I_enable : enable_frame;
            left_luma<=center_luma; center_luma<=right_luma; left_de<=prev_de;
            vs_pipe<={vs_pipe[2:0],I_video_vsync};
            hs_pipe<={hs_pipe[2:0],I_video_hsync};
            de_pipe<={de_pipe[2:0],I_video_de};
            c1<=center_luma; m1<=median(left_luma,center_luma,right_luma);
            lo1<=low_now; hi1<=high_now; b1<=blur_sum[9:2];
            enable1<=process_center; rgb1<=prev_rgb;
            delta2<=enable1 ? correction(c1,m1,lo1,hi1,b1) : 6'sd0;
            rgb2<=rgb1;
            O_video_data<=de_pipe[2] ? {clip_channel(rgb2[23:16],delta2),
                clip_channel(rgb2[15:8],delta2),clip_channel(rgb2[7:0],delta2)} : 24'd0;
        end
    end
    assign O_video_vsync=vs_pipe[3];
    assign O_video_hsync=hs_pipe[3];
    assign O_video_de=de_pipe[3];
endmodule
