module sc520_monitor(
    input wire I_clk, I_rst_n,
    input wire I_hs_valid, input wire [15:0] I_hs_data,
    input wire I_frame_start, I_frame_end, input wire [1:0] I_lane_error,
    input wire I_valid, I_user, I_last, input wire [39:0] I_data,
    output reg O_publish, output reg [159:0] O_snapshot,
    output reg O_frame_toggle
);
    reg hs_d, header_pending;
    reg [7:0] wc_low;
    reg [15:0] bytes, last_bytes;
    reg [9:0] csi_lines, last_csi_lines;
    reg [3:0] csi_errors, last_csi_errors;
    reg [31:0] frames;
    reg [9:0] x, y, lines;
    reg [19:0] beats;
    reg [3:0] raw_errors;
    reg [19:0] sum00, sum01, sum10, sum11;
    reg [10:0] n00, n01, n10, n11;
    reg have_frame;
    // CSI bytes arrive lane 0 first, in I_hs_data[15:8]. CRC covers
    // payload only; its low byte is transmitted first in the footer.
    reg [1:0] crc_state;
    reg [15:0] crc, words_left;
    reg [11:0] crc_errors, last_crc_errors;
    reg [10:0] crc_checked, last_crc_checked;
    function [15:0] crc_byte;
        input [15:0] seed;
        input [7:0] data;
        integer k;
        reg [15:0] c;
        begin
            c=seed;
            for(k=0;k<8;k=k+1)
                c=(c[0]^data[k]) ? ((c>>1)^16'h8408) : (c>>1);
            crc_byte=c;
        end
    endfunction
    wire [9:0] cx=I_user ? 10'd0 : x;
    wire [9:0] cy=I_user ? 10'd0 : y;
    wire sample=I_valid && cx<32 && cy<32;
    wire [10:0] even_sum={1'b0,I_data[9:0]}+{1'b0,I_data[29:20]};
    wire [10:0] odd_sum={1'b0,I_data[19:10]}+{1'b0,I_data[39:30]};
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            hs_d<=0; header_pending<=0; wc_low<=0; bytes<=0; last_bytes<=0;
            csi_lines<=0; last_csi_lines<=0; csi_errors<=0; last_csi_errors<=0;
            frames<=0; O_frame_toggle<=0;
            crc_state<=0; crc<=16'hffff; words_left<=0;
            crc_errors<=0; last_crc_errors<=0;
            crc_checked<=0; last_crc_checked<=0;
        end else begin
            hs_d<=I_hs_valid;
            header_pending<=I_hs_valid && !hs_d && I_hs_data[15:8]==8'h2b;
            if(I_hs_valid && !hs_d) wc_low<=I_hs_data[7:0];
            if(I_frame_start) begin
                csi_lines<=0; csi_errors<=0; bytes<=0;
                crc_errors<=0; crc_checked<=0;
            end
            if(I_hs_valid && !hs_d) begin
                crc_state<=I_hs_data[15:8]==8'h2b ? 1:0;
                crc<=16'hffff;
            end else if(!I_hs_valid) begin
                if(crc_state!=0) begin
                    csi_errors[3]<=1;
                    if(crc_errors!=12'hfff) crc_errors<=crc_errors+1'b1;
                end
                crc_state<=0;
            end else case(crc_state)
                1: begin
                    words_left<={I_hs_data[15:8],wc_low}>>1;
                    // This diagnostic accepts the board's even-length RAW10
                    // packets. Other lengths are explicitly flagged.
                    if(wc_low[0] || {I_hs_data[15:8],wc_low}==0) begin
                        crc_state<=0; csi_errors[3]<=1;
                        if(crc_errors!=12'hfff) crc_errors<=crc_errors+1'b1;
                    end else crc_state<=2;
                end
                2: begin
                    crc<=crc_byte(crc_byte(crc,I_hs_data[15:8]),I_hs_data[7:0]);
                    words_left<=words_left-1'b1;
                    if(words_left==1) crc_state<=3;
                end
                3: begin
                    crc_state<=0;
                    if(crc_checked!=11'h7ff) crc_checked<=crc_checked+1'b1;
                    if({I_hs_data[7:0],I_hs_data[15:8]}!=crc) begin
                        csi_errors[3]<=1;
                        if(crc_errors!=12'hfff) crc_errors<=crc_errors+1'b1;
                    end
                end
                default: begin end
            endcase
            if(|I_lane_error) csi_errors[0]<=1;
            if(header_pending && I_hs_valid) begin
                bytes<={I_hs_data[15:8],wc_low}; csi_lines<=csi_lines+1'b1;
                if({I_hs_data[15:8],wc_low}!=1600) csi_errors[1]<=1;
            end
            if(I_frame_end) begin
                last_bytes<=bytes; last_csi_lines<=csi_lines;
                last_csi_errors<=csi_errors | (csi_lines==720 ? 4'd0 : 4'd4);
                frames<=frames+1'b1; O_frame_toggle<=~O_frame_toggle;
                last_crc_errors<=crc_errors; last_crc_checked<=crc_checked;
            end
        end
    end
    // RAW samples are a 128x32 window: exactly 1024 samples per phase.
    // Publish the completed frame at the following SOF, including a SOF
    // that shares a cycle with its first valid beat.
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            x<=0; y<=0; lines<=0; beats<=0; raw_errors<=0; have_frame<=0;
            sum00<=0; sum01<=0; sum10<=0; sum11<=0;
            n00<=0; n01<=0; n10<=0; n11<=0; O_publish<=0; O_snapshot<=0;
        end else begin
            O_publish<=0;
            if(I_user) begin
                if(have_frame) begin
                    O_snapshot<={frames,last_bytes,last_csi_lines,last_csi_errors,
                        beats,lines,(raw_errors | (beats==230400 && lines==720 ? 4'd0:4'd4)),
                        sum00[19:10],sum01[19:10],sum10[19:10],sum11[19:10],
                        (n00==1024 && n01==1024 && n10==1024 && n11==1024),last_crc_errors,last_crc_checked};
                    O_publish<=1;
                end
                have_frame<=1; raw_errors<=0; beats<=I_valid ? 20'd1:20'd0;
                lines<=(I_valid && I_last) ? 10'd1:10'd0;
                x<=(I_valid && !I_last) ? 10'd1:10'd0;
                y<=(I_valid && I_last) ? 10'd1:10'd0;
                sum00<=sample ? {9'd0,even_sum}:20'd0;
                sum01<=sample ? {9'd0,odd_sum}:20'd0; sum10<=0; sum11<=0;
                n00<=sample ? 11'd2:11'd0; n01<=sample ? 11'd2:11'd0; n10<=0; n11<=0;
            end else if(I_valid) begin
                beats<=beats+1'b1;
                if(I_last) begin
                    if(x!=319) raw_errors[0]<=1;
                    x<=0; y<=y+1'b1; lines<=lines+1'b1;
                end else begin
                    x<=x+1'b1;
                    if(x>=319) raw_errors[1]<=1;
                end
                if(sample) begin
                    if(!cy[0]) begin
                        sum00<=sum00+even_sum; sum01<=sum01+odd_sum;
                        n00<=n00+2'd2; n01<=n01+2'd2;
                    end else begin
                        sum10<=sum10+even_sum; sum11<=sum11+odd_sum;
                        n10<=n10+2'd2; n11<=n11+2'd2;
                    end
                end
            end
        end
    end
endmodule
