module image_frame_rx #(
    parameter integer WIDTH=160, HEIGHT=90,
    parameter integer SRC_WIDTH=1280, SRC_HEIGHT=720,
    parameter integer BLOCK_BYTES=512, GAP_TIMEOUT_CYCLES=150000,
    parameter integer ADDR_WIDTH=$clog2(WIDTH*HEIGHT*3)
)(
    input wire I_clk, I_rst_n,
    input wire [7:0] I_data,
    input wire I_valid, I_fault,
    input wire [ADDR_WIDTH-1:0] I_read_addr,
    output reg [7:0] O_read_data,
    output reg O_frame_valid, O_have_frame,
    output reg O_good_pulse, O_error_pulse,
    output reg [31:0] O_frame_id,
    output reg [31:0] O_pixel_crc,
    output reg [15:0] O_good_count, O_bad_count
);
    localparam integer FRAME_BYTES=WIDTH*HEIGHT*3;
    localparam SEARCH=0, HEADER=1, BLOCK_HEADER=2, PIXELS=3,
               BLOCK_CRC_HIGH=4, BLOCK_CRC_LOW=5, FRAME_CRC=6;
    reg [2:0] state;
    reg [1:0] magic_index, block_header_index, frame_crc_index;
    reg [5:0] header_index;
    reg [31:0] incoming_id, frame_crc, pixel_crc, gap_count;
    reg [15:0] block_index, block_length, block_offset, block_crc;
    reg [7:0] block_crc_high;
    reg [ADDR_WIDTH:0] pixels_received;
    reg header_ok, block_header_ok, frame_crc_ok;
    reg published_bank;
    reg [7:0] memory0 [0:FRAME_BYTES-1];
    reg [7:0] memory1 [0:FRAME_BYTES-1];

    function [15:0] crc16_byte;
        input [15:0] crc; input [7:0] value;
        reg [15:0] c; integer bit_number;
        begin
            c=crc^{value,8'b0};
            for(bit_number=0;bit_number<8;bit_number=bit_number+1)
                c=c[15] ? (c<<1)^16'h1021 : c<<1;
            crc16_byte=c;
        end
    endfunction
    function [31:0] crc32_byte;
        input [31:0] crc; input [7:0] value;
        reg [31:0] c; integer bit_number;
        begin
            c=crc^{24'b0,value};
            for(bit_number=0;bit_number<8;bit_number=bit_number+1)
                c=c[0] ? (c>>1)^32'hedb88320 : c>>1;
            crc32_byte=c;
        end
    endfunction
    function [7:0] expected_header;
        input [5:0] index;
        begin
            case(index)
                4:expected_header=2; 5:expected_header=8'h20;
                6:expected_header=1; 7:expected_header=0;
                12,24:expected_header=SRC_WIDTH&255;
                13,25:expected_header=(SRC_WIDTH>>8)&255;
                14,26:expected_header=SRC_HEIGHT&255;
                15,27:expected_header=(SRC_HEIGHT>>8)&255;
                16:expected_header=WIDTH&255;
                17:expected_header=(WIDTH>>8)&255;
                18:expected_header=HEIGHT&255;
                19:expected_header=(HEIGHT>>8)&255;
                28:expected_header=FRAME_BYTES&255;
                29:expected_header=(FRAME_BYTES>>8)&255;
                30:expected_header=(FRAME_BYTES>>16)&255;
                31:expected_header=(FRAME_BYTES>>24)&255;
                default:expected_header=0;
            endcase
        end
    endfunction
    wire header_byte_ok=(header_index>=8 && header_index<=11) ||
        I_data==expected_header(header_index);
    reg [7:0] expected_block_header;
    always @* begin
        case(block_header_index)
            0:expected_block_header=block_index[7:0];
            1:expected_block_header=block_index[15:8];
            2:expected_block_header=block_length[7:0];
            default:expected_block_header=block_length[15:8];
        endcase
    end
    wire [31:0] final_crc=~frame_crc;
    wire [7:0] expected_frame_crc=final_crc>>(frame_crc_index*8);

    // The bank being received is never the published bank. No RAM reset is needed.
    always @(posedge I_clk) begin
        if(I_rst_n && I_valid && !I_fault && state==PIXELS) begin
            if(published_bank) memory0[pixels_received]<=I_data;
            else memory1[pixels_received]<=I_data;
        end
        if(!I_rst_n) O_read_data<=0;
        else if(O_have_frame && I_read_addr<FRAME_BYTES) begin
            if(published_bank) O_read_data<=memory1[I_read_addr];
            else O_read_data<=memory0[I_read_addr];
        end else O_read_data<=0;
    end

    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=SEARCH; magic_index<=0; header_index<=0;
            block_header_index<=0; frame_crc_index<=0;
            incoming_id<=0; frame_crc<=32'hffffffff; pixel_crc<=32'hffffffff; gap_count<=0;
            block_index<=0; block_length<=0; block_offset<=0;
            block_crc<=16'hffff; block_crc_high<=0; pixels_received<=0;
            header_ok<=1; block_header_ok<=1; frame_crc_ok<=1;
            published_bank<=0; O_have_frame<=0; O_frame_valid<=0;
            O_good_pulse<=0; O_error_pulse<=0; O_frame_id<=0; O_pixel_crc<=0;
            O_good_count<=0; O_bad_count<=0;
        end else begin
            O_frame_valid<=0; O_good_pulse<=0; O_error_pulse<=0;
            if(I_fault) begin
                state<=SEARCH; magic_index<=0; gap_count<=0;
                O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
            end else if(I_valid) begin
                gap_count<=0;
                case(state)
                    SEARCH: case(magic_index)
                        0:magic_index<=I_data==8'hd9 ? 1:0;
                        1:magic_index<=I_data==8'ha6 ? 2:(I_data==8'hd9 ? 1:0);
                        2:magic_index<=I_data==8'hc3 ? 3:(I_data==8'hd9 ? 1:0);
                        3:begin
                            magic_index<=I_data==8'hd9 ? 1:0;
                            if(I_data==8'h5a) begin
                                state<=HEADER; header_index<=4; header_ok<=1;
                                incoming_id<=0; frame_crc<=32'hffffffff;
                                pixel_crc<=32'hffffffff;
                                pixels_received<=0; block_index<=0;
                            end
                        end
                    endcase
                    HEADER: begin
                        frame_crc<=crc32_byte(frame_crc,I_data);
                        header_ok<=header_ok && header_byte_ok;
                        case(header_index)
                            8:incoming_id[7:0]<=I_data;
                            9:incoming_id[15:8]<=I_data;
                            10:incoming_id[23:16]<=I_data;
                            11:incoming_id[31:24]<=I_data;
                        endcase
                        if(header_index==31) begin
                            if(header_ok && header_byte_ok) begin
                                state<=BLOCK_HEADER; block_header_index<=0;
                                block_length<=FRAME_BYTES<BLOCK_BYTES ? FRAME_BYTES:BLOCK_BYTES;
                                block_crc<=16'hffff; block_header_ok<=1;
                            end else begin
                                state<=SEARCH; magic_index<=0;
                                O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
                            end
                        end else header_index<=header_index+1'b1;
                    end
                    BLOCK_HEADER: begin
                        block_crc<=crc16_byte(block_crc,I_data);
                        block_header_ok<=block_header_ok && I_data==expected_block_header;
                        if(block_header_index==3) begin
                            if(block_header_ok && I_data==expected_block_header) begin
                                state<=PIXELS; block_offset<=0;
                            end else begin
                                state<=SEARCH; magic_index<=0;
                                O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
                            end
                        end else block_header_index<=block_header_index+1'b1;
                    end
                    PIXELS: begin
                        block_crc<=crc16_byte(block_crc,I_data);
                        frame_crc<=crc32_byte(frame_crc,I_data);
                        pixel_crc<=crc32_byte(pixel_crc,I_data);
                        pixels_received<=pixels_received+1'b1;
                        if(block_offset==block_length-1) state<=BLOCK_CRC_HIGH;
                        else block_offset<=block_offset+1'b1;
                    end
                    BLOCK_CRC_HIGH: begin block_crc_high<=I_data; state<=BLOCK_CRC_LOW; end
                    BLOCK_CRC_LOW: begin
                        if(block_crc=={block_crc_high,I_data}) begin
                            if(pixels_received==FRAME_BYTES) begin
                                state<=FRAME_CRC; frame_crc_index<=0; frame_crc_ok<=1;
                            end else begin
                                state<=BLOCK_HEADER; block_header_index<=0;
                                block_index<=block_index+1'b1;
                                block_length<=FRAME_BYTES-pixels_received<BLOCK_BYTES ?
                                    FRAME_BYTES-pixels_received:BLOCK_BYTES;
                                block_crc<=16'hffff; block_header_ok<=1;
                            end
                        end else begin
                            state<=SEARCH; magic_index<=0;
                            O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
                        end
                    end
                    FRAME_CRC: begin
                        frame_crc_ok<=frame_crc_ok && I_data==expected_frame_crc;
                        if(frame_crc_index==3) begin
                            state<=SEARCH; magic_index<=0;
                            if(frame_crc_ok && I_data==expected_frame_crc) begin
                                published_bank<=~published_bank; O_have_frame<=1;
                                O_frame_id<=incoming_id; O_frame_valid<=1;
                                O_pixel_crc<=~pixel_crc;
                                O_good_pulse<=1; O_good_count<=O_good_count+1'b1;
                            end else begin
                                O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
                            end
                        end else frame_crc_index<=frame_crc_index+1'b1;
                    end
                    default:begin state<=SEARCH; magic_index<=0; end
                endcase
            end else if(state!=SEARCH) begin
                if(gap_count>=GAP_TIMEOUT_CYCLES-1) begin
                    state<=SEARCH; magic_index<=0; gap_count<=0;
                    O_error_pulse<=1; O_bad_count<=O_bad_count+1'b1;
                end else gap_count<=gap_count+1'b1;
            end else begin
                // A stale partial magic prefix must not span an arbitrary idle interval.
                if(gap_count>=GAP_TIMEOUT_CYCLES-1) begin magic_index<=0; gap_count<=0; end
                else gap_count<=gap_count+1'b1;
            end
        end
    end
endmodule
