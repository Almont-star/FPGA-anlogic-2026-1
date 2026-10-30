module image_frame_tx #(
    parameter integer WIDTH=160, HEIGHT=90, SRC_WIDTH=1280, SRC_HEIGHT=720,
    parameter integer BLOCK_BYTES=512, UART_BIT_CYCLES=434,
    parameter integer BYTE_TIMEOUT_CYCLES=50000, RESPONSE_TIMEOUT_CYCLES=1500000000,
    parameter integer RETRY_CYCLES=200000, MAX_ATTEMPTS=3,
    parameter integer CONTROLLED=0
)(
    input wire I_clk,I_rst_n,I_frame_ready,
    input wire I_submit_enable,
    input wire [31:0] I_frame_id,
    output reg O_release,
    output wire [15:0] O_read_addr,
    input wire [7:0] I_read_data,
    output wire [7:0] O_link_data,
    output wire O_link_req,
    input wire I_link_ack,I_link_return,
    output reg O_good_pulse,O_error_pulse,
    output wire O_busy,
    output reg [31:0] O_good_count,O_retry_count,
    output reg [31:0] O_result_frame_id,
    output reg O_result_accept,O_result_cancel,
    output wire [31:0] O_result_pixel_crc,
    input wire I_result_valid,
    input wire [31:0] I_result_frame_id,
    output reg [31:0] O_perf_frame_id,O_capture_cycles,O_tx_cycles,O_wait_cycles,O_interval_cycles,
    output reg [2:0] O_perf_flags
);
    localparam integer FRAME_BYTES=WIDTH*HEIGHT*3;
    localparam IDLE=0,HEADER=1,BLOCK_HEADER=2,READ_WAIT0=3,READ_WAIT1=4,
        PIXEL=5,BLOCK_CRC_HI=6,BLOCK_CRC_LO=7,TRAILER=8,DRAIN=9,
        WAIT_REPLY=10,QUIET=11,WAIT_RELEASE=12;
    reg [3:0] state;
    reg [31:0] frame_id,timer,frame_crc,pixel_crc;
    reg ack_seen;
    assign O_result_pixel_crc=~pixel_crc;
    reg [15:0] pixel_index,block_index,block_length,block_position,block_crc;
    reg [5:0] header_index;
    reg [1:0] field_index;
    reg [7:0] attempts;
    reg [7:0] send_data;
    wire byte_ready,byte_fault;
    wire sending=state==HEADER || state==BLOCK_HEADER || state==PIXEL ||
        state==BLOCK_CRC_HI || state==BLOCK_CRC_LO || state==TRAILER;
    assign O_read_addr=pixel_index;
    assign O_busy=state!=IDLE;

    wire failed;
    wire submit_enabled=CONTROLLED==0 || I_submit_enable;
    // 50 MHz wall-clock observations. Capture is release-to-buffer-ready,
    // including next-frame alignment, not sensor exposure time.
    reg [31:0] capture_count,capture_pending,tx_count,wait_count,interval_count;
    reg capture_running,have_interval;
    function [31:0] increment_sat;
        input [31:0] value;
        begin increment_sat=value==32'hffffffff ? value : value+1'b1;end
    endfunction
    always @(posedge I_clk)begin
        if(!I_rst_n)begin
            capture_count<=0;capture_pending<=0;tx_count<=0;wait_count<=0;interval_count<=0;
            capture_running<=1;have_interval<=0;O_perf_flags<=0;O_perf_frame_id<=0;
            O_capture_cycles<=0;O_tx_cycles<=0;O_wait_cycles<=0;O_interval_cycles<=0;
        end else begin
            interval_count<=increment_sat(interval_count);
            if(capture_running)capture_count<=increment_sat(capture_count);
            if(O_release)begin capture_count<=0;capture_running<=1;end
            if(state==IDLE && I_frame_ready && submit_enabled)begin
                capture_pending<=capture_count;capture_running<=0;tx_count<=0;wait_count<=0;
            end else begin
                if(state>=HEADER && state<=DRAIN)tx_count<=increment_sat(tx_count);
                if(state==WAIT_REPLY)wait_count<=increment_sat(wait_count);
            end
            if(state==WAIT_REPLY && ack_seen && I_result_valid && I_result_frame_id==frame_id && !byte_fault)begin
                O_perf_frame_id<=frame_id;O_capture_cycles<=capture_pending;
                O_tx_cycles<=tx_count;O_wait_cycles<=increment_sat(wait_count);
                O_interval_cycles<=have_interval?increment_sat(interval_count):0;
                O_perf_flags<={attempts>1,have_interval,1'b1};
                have_interval<=1;interval_count<=0;
            end
        end
    end

    function [15:0] crc16_byte;
        input [15:0] c; input [7:0] b;
        reg [15:0] v; integer n;
        begin
            v=c^{b,8'h00};
            for(n=0;n<8;n=n+1) v=v[15] ? (v<<1)^16'h1021 : v<<1;
            crc16_byte=v;
        end
    endfunction
    function [31:0] crc32_byte;
        input [31:0] c; input [7:0] b;
        reg [31:0] v; integer n;
        begin
            v=c^{24'b0,b};
            for(n=0;n<8;n=n+1) v=v[0] ? (v>>1)^32'hedb88320 : v>>1;
            crc32_byte=v;
        end
    endfunction
    function [7:0] header_byte;
        input [5:0] n;
        begin
            case(n)
                0:header_byte=8'hd9; 1:header_byte=8'ha6;
                2:header_byte=8'hc3; 3:header_byte=8'h5a;
                4:header_byte=2; 5:header_byte=8'h20;
                6:header_byte=1; 7:header_byte=0;
                8:header_byte=frame_id[7:0]; 9:header_byte=frame_id[15:8];
                10:header_byte=frame_id[23:16]; 11:header_byte=frame_id[31:24];
                12:header_byte=SRC_WIDTH; 13:header_byte=SRC_WIDTH>>8;
                14:header_byte=SRC_HEIGHT; 15:header_byte=SRC_HEIGHT>>8;
                16:header_byte=WIDTH; 17:header_byte=WIDTH>>8;
                18:header_byte=HEIGHT; 19:header_byte=HEIGHT>>8;
                20,21,22,23:header_byte=0;
                24:header_byte=SRC_WIDTH; 25:header_byte=SRC_WIDTH>>8;
                26:header_byte=SRC_HEIGHT; 27:header_byte=SRC_HEIGHT>>8;
                28:header_byte=FRAME_BYTES; 29:header_byte=FRAME_BYTES>>8;
                30:header_byte=FRAME_BYTES>>16; default:header_byte=FRAME_BYTES>>24;
            endcase
        end
    endfunction
    always @* begin
        send_data=0;
        case(state)
            HEADER:send_data=header_byte(header_index);
            BLOCK_HEADER:case(field_index)
                0:send_data=block_index[7:0]; 1:send_data=block_index[15:8];
                2:send_data=block_length[7:0]; 3:send_data=block_length[15:8];
            endcase
            PIXEL:send_data=I_read_data;
            BLOCK_CRC_HI:send_data=block_crc[15:8];
            BLOCK_CRC_LO:send_data=block_crc[7:0];
            TRAILER:send_data=(~frame_crc)>>(field_index*8);
            default:send_data=0;
        endcase
    end
    gpio_byte_tx #(.TIMEOUT_CYCLES(BYTE_TIMEOUT_CYCLES)) u_byte_tx(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_data(send_data),.I_valid(sending),
        .O_ready(byte_ready),.O_link_data(O_link_data),.O_link_req(O_link_req),
        .I_link_ack(I_link_ack),.O_fault(byte_fault));

    wire [7:0] uart_data;
    wire uart_valid,uart_error;
    link_uart_rx #(.BIT_CYCLES(UART_BIT_CYCLES)) u_uart_rx(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_rx(I_link_return),
        .O_data(uart_data),.O_valid(uart_valid),.O_framing_error(uart_error));
    reg [4:0] reply_index;
    reg [15:0] reply_crc,reply_wire_crc,reply_length;
    reg [31:0] reply_id,reply_gap;
    reg [7:0] reply_version,reply_flags;
    reg reply_done,reply_crc_ok;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            reply_index<=0; reply_crc<=16'hffff; reply_wire_crc<=0;
            reply_length<=0; reply_id<=0; reply_gap<=0;
            reply_version<=0; reply_flags<=0; reply_done<=0; reply_crc_ok<=0;
        end else begin
            reply_done<=0;
            if(state==IDLE || state==QUIET || state==WAIT_RELEASE || uart_error || byte_fault) begin
                reply_index<=0; reply_gap<=0; reply_crc<=16'hffff;
            end else if(uart_valid) begin
                reply_gap<=0;
                if(reply_index==0) begin if(uart_data==8'hd3) reply_index<=1; end
                else if(reply_index==1) begin
                    if(uart_data==8'h91) begin reply_index<=2; reply_crc<=16'hffff; end
                    else reply_index<=uart_data==8'hd3 ? 1:0;
                end else begin
                    if(reply_index<=13) reply_crc<=crc16_byte(reply_crc,uart_data);
                    case(reply_index)
                        2:reply_version<=uart_data; 3:reply_flags<=uart_data;
                        4:reply_id[7:0]<=uart_data; 5:reply_id[15:8]<=uart_data;
                        6:reply_id[23:16]<=uart_data; 7:reply_id[31:24]<=uart_data;
                        8:reply_length[7:0]<=uart_data; 9:reply_length[15:8]<=uart_data;
                        14:reply_wire_crc[15:8]<=uart_data;
                        15:begin
                            reply_done<=1;
                            reply_crc_ok<=reply_crc=={reply_wire_crc[15:8],uart_data};
                        end
                    endcase
                    if(reply_index==15) reply_index<=0;
                    else reply_index<=reply_index+1'b1;
                end
            end else if(reply_index!=0) begin
                if(reply_gap>=150000-1) begin reply_index<=0; reply_gap<=0; end
                else reply_gap<=reply_gap+1'b1;
            end
        end
    end
    wire good_reply=reply_done && reply_crc_ok && reply_version==2 &&
        reply_flags==7 && reply_id==frame_id && reply_length==FRAME_BYTES;
    wire active=state!=IDLE && state!=QUIET && state!=WAIT_RELEASE;
    assign failed=(active && byte_fault) ||
        ((state==DRAIN || state==WAIT_REPLY) && uart_error) ||
        (state==DRAIN && reply_done) ||
        (state==WAIT_REPLY && ((reply_done && !ack_seen && !good_reply) || timer>=RESPONSE_TIMEOUT_CYCLES-1));
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=IDLE; frame_id<=0; timer<=0; frame_crc<=32'hffffffff;
            pixel_index<=0; block_index<=0; block_length<=0; block_position<=0;
            block_crc<=16'hffff; header_index<=0; field_index<=0; attempts<=0;
            O_release<=0; O_good_pulse<=0; O_error_pulse<=0;
            O_good_count<=0; O_retry_count<=0;O_result_frame_id<=0;O_result_accept<=0;O_result_cancel<=0;pixel_crc<=32'hffffffff;ack_seen<=0;
        end else begin
            O_release<=0; O_good_pulse<=0; O_error_pulse<=0;O_result_accept<=0;O_result_cancel<=0;
            if(state==WAIT_REPLY && ack_seen && I_result_valid && I_result_frame_id==frame_id && !byte_fault) begin
                O_good_pulse<=1;O_good_count<=O_good_count+1'b1;O_release<=1;state<=WAIT_RELEASE;
            end else if(failed) begin
                O_error_pulse<=1;O_result_cancel<=1;ack_seen<=0;O_retry_count<=O_retry_count+1'b1;timer<=0;
                if(attempts>=MAX_ATTEMPTS) begin O_release<=1; state<=WAIT_RELEASE; end
                else state<=QUIET;
            end else case(state)
                IDLE:if(I_frame_ready && submit_enabled) begin
                    frame_id<=I_frame_id; attempts<=1;ack_seen<=0;pixel_crc<=32'hffffffff;
                    header_index<=0; pixel_index<=0; block_index<=0;
                    block_length<=FRAME_BYTES>BLOCK_BYTES ? BLOCK_BYTES:FRAME_BYTES;
                    block_position<=0; block_crc<=16'hffff; frame_crc<=32'hffffffff;
                    timer<=0; state<=HEADER;
                end
                HEADER:if(byte_ready) begin
                    if(header_index>=4) frame_crc<=crc32_byte(frame_crc,send_data);
                    if(header_index==31) begin field_index<=0; state<=BLOCK_HEADER; end
                    else header_index<=header_index+1'b1;
                end
                BLOCK_HEADER:if(byte_ready) begin
                    block_crc<=crc16_byte(block_crc,send_data);
                    if(field_index==3) state<=READ_WAIT0;
                    else field_index<=field_index+1'b1;
                end
                READ_WAIT0:state<=READ_WAIT1;
                READ_WAIT1:state<=PIXEL;
                PIXEL:if(byte_ready) begin
                    block_crc<=crc16_byte(block_crc,I_read_data);
                    frame_crc<=crc32_byte(frame_crc,I_read_data);
                    pixel_crc<=crc32_byte(pixel_crc,I_read_data);
                    pixel_index<=pixel_index+1'b1;
                    if(block_position==block_length-1) state<=BLOCK_CRC_HI;
                    else begin block_position<=block_position+1'b1; state<=READ_WAIT0; end
                end
                BLOCK_CRC_HI:if(byte_ready) state<=BLOCK_CRC_LO;
                BLOCK_CRC_LO:if(byte_ready) begin
                    field_index<=0;
                    if(pixel_index==FRAME_BYTES) state<=TRAILER;
                    else begin
                        block_index<=block_index+1'b1; block_position<=0;
                        block_length<=FRAME_BYTES-pixel_index>BLOCK_BYTES ? BLOCK_BYTES:FRAME_BYTES-pixel_index;
                        block_crc<=16'hffff; state<=BLOCK_HEADER;
                    end
                end
                TRAILER:if(byte_ready) begin
                    if(field_index==3) begin state<=DRAIN; timer<=0; end
                    else field_index<=field_index+1'b1;
                end
                DRAIN:if(byte_ready) begin state<=WAIT_REPLY; timer<=0; end
                WAIT_REPLY:begin
                    timer<=timer+1'b1;
                    if(good_reply && !ack_seen)begin
                        ack_seen<=1;O_result_accept<=1;O_result_frame_id<=frame_id;
                    end
                end
                QUIET:if(timer>=RETRY_CYCLES-1 && byte_ready) begin
                    attempts<=attempts+1'b1;header_index<=0;pixel_index<=0;ack_seen<=0;pixel_crc<=32'hffffffff;
                    block_index<=0; block_length<=FRAME_BYTES>BLOCK_BYTES ? BLOCK_BYTES:FRAME_BYTES;
                    block_position<=0; block_crc<=16'hffff; frame_crc<=32'hffffffff;
                    state<=HEADER; timer<=0;
                end else if(timer>=RESPONSE_TIMEOUT_CYCLES-1) begin
                    // A stuck-high ACK must not retain this snapshot forever.
                    O_error_pulse<=1; O_release<=1; state<=WAIT_RELEASE;
                end else timer<=timer+1'b1;
                WAIT_RELEASE:if(!I_frame_ready) state<=IDLE;
                default:begin state<=IDLE; O_release<=1; O_error_pulse<=1; end
            endcase
        end
    end
endmodule

