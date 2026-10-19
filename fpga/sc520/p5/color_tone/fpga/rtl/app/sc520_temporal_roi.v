`timescale 1ns/1ps

// Four consecutive pixels per input beat. RGB lanes are packed {R,G,B};
// lane zero occupies the least significant CHANNELS*SAMPLE_BITS bits.
module sc520_temporal_roi #(
    parameter WIDTH = 1280,
    parameter HEIGHT = 720,
    parameter SAMPLE_BITS = 10,
    parameter CHANNELS = 1,
    parameter BAYER = 1,
    parameter ROI_X = 624,
    parameter ROI_Y = 352,
    parameter ROI_WORDS = 8,
    parameter ROI_ROWS = 16,
    parameter CHECK_LAST = 1
) (
    input wire I_clk,
    input wire I_rst_n,
    input wire [4*CHANNELS*SAMPLE_BITS-1:0] I_data,
    input wire I_valid,
    input wire I_user,
    input wire I_last,
    output reg O_publish,
    output reg [159:0] O_snapshot
);
    localparam WORDS_PER_LINE = WIDTH / 4;
    localparam FRAME_WORDS = WORDS_PER_LINE * HEIGHT;
    localparam ROI_SIZE = ROI_WORDS * ROI_ROWS;
    localparam WORD_BITS = 4 * CHANNELS * SAMPLE_BITS;
    localparam FRAME_COUNT_BITS = $clog2(FRAME_WORDS + 2);
    localparam X_BITS = $clog2(WORDS_PER_LINE + 1);
    localparam Y_BITS = $clog2(HEIGHT + 2);
    localparam ADDR_BITS = (ROI_SIZE > 1) ? $clog2(ROI_SIZE) : 1;
    localparam STAT_SAMPLES = BAYER ? ROI_SIZE : ROI_SIZE * 4;
    localparam STAT_SHIFT = $clog2(STAT_SAMPLES);
    localparam SUM_BITS = SAMPLE_BITS + STAT_SHIFT;

    reg [WORD_BITS-1:0] history [0:ROI_SIZE-1];
    reg [WORD_BITS-1:0] pending_data, pending_previous;
    reg pending, pending_history_valid, pending_row_parity;
    reg started, previous_complete, line_error;
    reg [15:0] epoch;
    reg [FRAME_COUNT_BITS-1:0] frame_beats;
    reg [X_BITS-1:0] x_word;
    reg [Y_BITS-1:0] y_row;
    reg [9:0] roi_count;
    reg [SUM_BITS-1:0] sums [0:3];
    reg [SUM_BITS-1:0] differences [0:3];
    reg [SAMPLE_BITS-1:0] peaks [0:3];

    reg [SUM_BITS-1:0] next_sums [0:3];
    reg [SUM_BITS-1:0] next_differences [0:3];
    reg [SAMPLE_BITS-1:0] next_peaks [0:3];
    reg stats_complete, current_complete;
    reg [159:0] snapshot_value;
    reg sof_delayed, publish_delayed;
    reg [39:0] snapshot_header;
    reg [SAMPLE_BITS+1:0] reduced_sum [0:3];
    reg [SAMPLE_BITS+1:0] reduced_difference [0:3];
    reg [SAMPLE_BITS-1:0] reduced_peak [0:3];
    reg [3:0] reduced_stat_enable;
    reg reduced_history_valid;
    integer j;

    function [SAMPLE_BITS-1:0] absolute_difference;
        input [SAMPLE_BITS-1:0] a, b;
        reg [SAMPLE_BITS:0] subtraction;
        begin
            subtraction = {1'b0,a} - {1'b0,b};
            absolute_difference = subtraction[SAMPLE_BITS] ? -subtraction[SAMPLE_BITS-1:0] : subtraction[SAMPLE_BITS-1:0];
        end
    endfunction
    function [SAMPLE_BITS-1:0] maximum;
        input [SAMPLE_BITS-1:0] a, b;
        begin maximum = a > b ? a : b; end
    endfunction

    // Reduce each beat before adding to frame accumulators. Constant lane and
    // statistic indices avoid muxing whole accumulator arrays for Bayer rows.
    wire [SAMPLE_BITS+1:0] beat_sum [0:3];
    wire [SAMPLE_BITS+1:0] beat_difference [0:3];
    wire [SAMPLE_BITS-1:0] beat_peak [0:3];
    wire [3:0] beat_stat_enable;
    genvar s, l;
    generate
        if (BAYER) begin: g_bayer
            for (s = 0; s < 4; s = s + 1) begin: g_stat
                wire [SAMPLE_BITS-1:0] a = pending_data[(s%2)*SAMPLE_BITS +: SAMPLE_BITS];
                wire [SAMPLE_BITS-1:0] b = pending_data[(s%2+2)*SAMPLE_BITS +: SAMPLE_BITS];
                wire [SAMPLE_BITS-1:0] da = absolute_difference(a, pending_previous[(s%2)*SAMPLE_BITS +: SAMPLE_BITS]);
                wire [SAMPLE_BITS-1:0] db = absolute_difference(b, pending_previous[(s%2+2)*SAMPLE_BITS +: SAMPLE_BITS]);
                assign beat_sum[s] = {2'b0,a} + {2'b0,b};
                assign beat_difference[s] = {2'b0,da} + {2'b0,db};
                assign beat_peak[s] = maximum(da,db);
                assign beat_stat_enable[s] = pending && (pending_row_parity == s/2);
            end
        end else begin: g_rgb
            for (s = 0; s < 3; s = s + 1) begin: g_stat
                wire [SAMPLE_BITS-1:0] pixels [0:3];
                wire [SAMPLE_BITS-1:0] deltas [0:3];
                for (l = 0; l < 4; l = l + 1) begin: g_lane
                    assign pixels[l] = pending_data[(l*3+2-s)*SAMPLE_BITS +: SAMPLE_BITS];
                    assign deltas[l] = absolute_difference(pixels[l], pending_previous[(l*3+2-s)*SAMPLE_BITS +: SAMPLE_BITS]);
                end
                wire [SAMPLE_BITS:0] sum01 = {1'b0,pixels[0]} + {1'b0,pixels[1]};
                wire [SAMPLE_BITS:0] sum23 = {1'b0,pixels[2]} + {1'b0,pixels[3]};
                wire [SAMPLE_BITS:0] diff01 = {1'b0,deltas[0]} + {1'b0,deltas[1]};
                wire [SAMPLE_BITS:0] diff23 = {1'b0,deltas[2]} + {1'b0,deltas[3]};
                assign beat_sum[s] = {1'b0,sum01} + {1'b0,sum23};
                assign beat_difference[s] = {1'b0,diff01} + {1'b0,diff23};
                assign beat_peak[s] = maximum(maximum(deltas[0],deltas[1]), maximum(deltas[2],deltas[3]));
                assign beat_stat_enable[s] = pending;
            end
            assign beat_sum[3] = 0;
            assign beat_difference[3] = 0;
            assign beat_peak[3] = 0;
            assign beat_stat_enable[3] = 1'b0;
        end
    endgenerate

    // A registered beat reduction separates RAM read/absolute differences
    // from frame accumulation. Delay snapshot/reset by one clock so the old
    // frame's final RAM comparison is included even at back-to-back SOFs.
    always @* begin
        for (j = 0; j < 4; j = j + 1) begin
            next_sums[j] = sums[j];
            next_differences[j] = differences[j];
            next_peaks[j] = peaks[j];
            if (reduced_stat_enable[j]) begin
                next_sums[j] = sums[j] + reduced_sum[j];
                if (reduced_history_valid) begin
                    next_differences[j] = differences[j] + reduced_difference[j];
                    next_peaks[j] = maximum(peaks[j], reduced_peak[j]);
                end
            end
        end
        // Coordinates advance monotonically, and every configured ROI word
        // contributes the same channel counts. No separate sample counters
        // are needed for the supported rectangular, even-row Bayer geometry.
        stats_complete = roi_count == ROI_SIZE;
        current_complete = started && (frame_beats == FRAME_WORDS) &&
                           (roi_count == ROI_SIZE) && stats_complete && !line_error;
        snapshot_value = 160'b0;
        for (j = 0; j < 4; j = j + 1) begin
            if (snapshot_header[29]) snapshot_value[j*30 +: 10] = next_sums[j] >> STAT_SHIFT;
            if (snapshot_header[16]) begin
                snapshot_value[j*30+10 +: 10] = next_differences[j] >> STAT_SHIFT;
                snapshot_value[j*30+20 +: 10] = next_peaks[j];
            end
        end
        snapshot_value[159:120] = snapshot_header;
    end

    wire [X_BITS-1:0] input_x = I_user ? {X_BITS{1'b0}} : x_word;
    wire [Y_BITS-1:0] input_y = I_user ? {Y_BITS{1'b0}} : y_row;
    wire roi_hit = (input_x >= ROI_X/4) && (input_x < ROI_X/4 + ROI_WORDS) &&
                   (input_y >= ROI_Y) && (input_y < ROI_Y + ROI_ROWS);
    wire [ADDR_BITS-1:0] roi_address = (input_y - ROI_Y) * ROI_WORDS + input_x - ROI_X/4;
    integer k;
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            O_publish <= 1'b0;
            O_snapshot <= 160'b0;
            sof_delayed <= 1'b0;
            publish_delayed <= 1'b0;
            snapshot_header <= 0;
            reduced_stat_enable <= 0;
            reduced_history_valid <= 1'b0;
            pending <= 1'b0;
            pending_data <= 0;
            pending_previous <= 0;
            pending_history_valid <= 1'b0;
            pending_row_parity <= 1'b0;
            started <= 1'b0;
            previous_complete <= 1'b0;
            epoch <= 0;
            frame_beats <= 0;
            x_word <= 0;
            y_row <= 0;
            roi_count <= 0;
            line_error <= 1'b0;
            for (k = 0; k < 4; k = k + 1) begin
                sums[k] <= 0;
                differences[k] <= 0;
                peaks[k] <= 0;
                reduced_sum[k] <= 0;
                reduced_difference[k] <= 0;
                reduced_peak[k] <= 0;
            end
        end else begin
            O_publish <= publish_delayed;
            sof_delayed <= I_user;
            publish_delayed <= I_user && started;
            reduced_stat_enable <= beat_stat_enable;
            reduced_history_valid <= pending_history_valid;
            for (k = 0; k < 4; k = k + 1) begin
                reduced_sum[k] <= beat_sum[k];
                reduced_difference[k] <= beat_difference[k];
                reduced_peak[k] <= beat_peak[k];
            end
            pending <= 1'b0;
            if (sof_delayed) begin
                if (publish_delayed) O_snapshot <= snapshot_value;
                for (k = 0; k < 4; k = k + 1) begin
                    sums[k] <= 0;
                    differences[k] <= 0;
                    peaks[k] <= 0;
                end
            end else begin
                for (k = 0; k < 4; k = k + 1) begin
                    sums[k] <= next_sums[k];
                    differences[k] <= next_differences[k];
                    peaks[k] <= next_peaks[k];
                end
            end
            if (I_user) begin
                snapshot_header <= {8'b0, line_error, (frame_beats > FRAME_WORDS),
                                    stats_complete, previous_complete, current_complete,
                                    roi_count, (current_complete && previous_complete), epoch};
                if (started) begin
                    epoch <= epoch + 1'b1;
                end else epoch <= 0;
                started <= 1'b1;
                previous_complete <= current_complete;
                frame_beats <= 0;
                x_word <= 0;
                y_row <= 0;
                roi_count <= 0;
                line_error <= 1'b0;
            end
            if (I_valid && (started || I_user)) begin
                if (I_user) frame_beats <= 1;
                else if (frame_beats < FRAME_WORDS + 1) frame_beats <= frame_beats + 1'b1;
                if (input_x == WORDS_PER_LINE - 1) begin
                    x_word <= 0;
                    if (input_y < HEIGHT + 1) y_row <= input_y + 1'b1;
                end else begin
                    x_word <= input_x + 1'b1;
                    y_row <= input_y;
                end
                if (CHECK_LAST && (I_last != (input_x == WORDS_PER_LINE - 1))) line_error <= 1'b1;
                if (roi_hit) begin
                    // Synchronous read-before-write; no reset of the RAM array.
                    pending_previous <= history[roi_address];
                    history[roi_address] <= I_data;
                    pending_data <= I_data;
                    pending <= 1'b1;
                    pending_row_parity <= input_y[0];
                    pending_history_valid <= I_user ? current_complete : previous_complete;
                    if (I_user) roi_count <= 1;
                    else if (roi_count != 10'h3ff) roi_count <= roi_count + 1'b1;
                end
            end
        end
    end
endmodule
