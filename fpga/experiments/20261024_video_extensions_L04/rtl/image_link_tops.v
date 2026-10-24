// L03: the receiver's published bank is consumed before its transfer ACK is sent.
// A compliant video sender cannot publish another image while this scan/CNN runs.
module image_ai_core #(
    parameter integer WIDTH=160,HEIGHT=90,SRC_WIDTH=1280,SRC_HEIGHT=720,
    parameter integer BLOCK_BYTES=512,UART_BIT_CYCLES=434,
    parameter integer GAP_TIMEOUT_CYCLES=150000,
    parameter integer ENABLE_CNN=(WIDTH==160 && HEIGHT==90)
)(
    input wire I_clk,I_rst_n,
    input wire [7:0] I_data,
    input wire I_valid,I_fault,
    output wire O_link_return,
    output reg O_good_pulse,O_error_pulse,
    output reg [31:0] O_verified_count
);
    localparam integer FRAME_BYTES=WIDTH*HEIGHT*3;
    localparam integer ADDR_BITS=$clog2(FRAME_BYTES);
    localparam SCAN_IDLE=0,SCAN_WAIT0=1,SCAN_WAIT1=2,SCAN_PIXEL=3,CNN_WAIT=4;
    wire frame_valid,have_frame,rx_good,rx_error;
    wire [31:0] frame_id,pixel_crc;
    wire [15:0] received_good,received_bad;
    reg [15:0] read_addr;
    wire [7:0] read_data;
    image_frame_rx #(.WIDTH(WIDTH),.HEIGHT(HEIGHT),.SRC_WIDTH(SRC_WIDTH),
        .SRC_HEIGHT(SRC_HEIGHT),.BLOCK_BYTES(BLOCK_BYTES),.GAP_TIMEOUT_CYCLES(GAP_TIMEOUT_CYCLES)) u_frame_rx(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_data(I_data),.I_valid(I_valid),.I_fault(I_fault),
        .O_good_pulse(rx_good),.O_error_pulse(rx_error),.O_frame_valid(frame_valid),
        .O_have_frame(have_frame),.O_frame_id(frame_id),.O_pixel_crc(pixel_crc),
        .O_good_count(received_good),.O_bad_count(received_bad),
        .I_read_addr(read_addr[ADDR_BITS-1:0]),.O_read_data(read_data));
    reg [2:0] scan_state;
    reg [31:0] read_crc,expected_crc,report_id;
    reg report_valid,result_valid;
    reg [7:0] report_flags;
    reg [15:0] verified_good,scan_bad;
    wire reply_error;
    reg [7:0] scan_x,scan_y,red,green;
    reg [1:0] component;
    reg [9:0] load_index;
    reg cnn_start,cnn_abort;
    wire cnn_done,cnn_busy;
    wire [1:0] cnn_label;
    wire [7:0] cnn_margin;
    wire in_roi=(scan_x>=48 && scan_x<112 && !scan_x[0] &&
                 scan_y>=13 && scan_y<77 && scan_y[0]);
    wire load_valid=ENABLE_CNN && scan_state==SCAN_PIXEL && component==2 && in_roi && !frame_valid;
    wire [9:0] weighted_gray={2'b0,red}+{1'b0,green,1'b0}+{2'b0,read_data};
    tiny_cnn u_cnn(.I_clk(I_clk),.I_rst_n(I_rst_n && !cnn_abort),
        .I_load_valid(load_valid),.I_load_addr(load_index),.I_load_data({1'b0,weighted_gray[9:3]}),
        .I_start(cnn_start),.O_busy(cnn_busy),.O_done(cnn_done),.O_label(cnn_label),.O_margin(cnn_margin));
    function [31:0] crc32_byte;
        input [31:0] c; input [7:0] b;
        reg [31:0] v; integer n;
        begin
            v=c^{24'b0,b};
            for(n=0;n<8;n=n+1) v=v[0] ? (v>>1)^32'hedb88320 : v>>1;
            crc32_byte=v;
        end
    endfunction
    wire [31:0] next_read_crc=crc32_byte(read_crc,read_data);
    image_reply #(.UART_BIT_CYCLES(UART_BIT_CYCLES)) u_reply(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_report_valid(report_valid),
        .I_report_seq(report_id),.I_report_length(FRAME_BYTES[15:0]),
        .I_report_flags(report_flags),.I_good_count(verified_good),
        .I_bad_count(received_bad+scan_bad),.I_result_valid(result_valid),
        .I_result_label(cnn_label),.I_result_margin(cnn_margin),
        .O_tx(O_link_return),.O_error_pulse(reply_error));
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            scan_state<=SCAN_IDLE; read_addr<=0; read_crc<=32'hffffffff;
            expected_crc<=0; report_id<=0; report_valid<=0; result_valid<=0; report_flags<=0;
            verified_good<=0; scan_bad<=0; O_good_pulse<=0; O_error_pulse<=0; O_verified_count<=0;
            scan_x<=0;scan_y<=0;component<=0;red<=0;green<=0;load_index<=0;cnn_start<=0;cnn_abort<=0;
        end else begin
            report_valid<=0;result_valid<=0;cnn_start<=0;cnn_abort<=0;
            O_good_pulse<=0; O_error_pulse<=rx_error||reply_error;
            if(frame_valid && scan_state!=SCAN_IDLE) begin
                // A peer which violates ACK ownership cannot produce a stale result.
                O_error_pulse<=1; scan_bad<=scan_bad+1'b1; scan_state<=SCAN_IDLE;cnn_abort<=1;
            end else case(scan_state)
                SCAN_IDLE:if(frame_valid) begin
                    read_addr<=0; read_crc<=32'hffffffff; expected_crc<=pixel_crc;
                    report_id<=frame_id; scan_state<=SCAN_WAIT0;
                    scan_x<=0;scan_y<=0;component<=0;load_index<=0;
                end
                SCAN_WAIT0:scan_state<=SCAN_WAIT1;
                SCAN_WAIT1:scan_state<=SCAN_PIXEL;
                SCAN_PIXEL:begin
                    read_crc<=next_read_crc;
                    if(component==0) red<=read_data;
                    if(component==1) green<=read_data;
                    if(load_valid) load_index<=load_index+1'b1;
                    if(component==2) begin
                        component<=0;
                        if(scan_x==WIDTH-1) begin scan_x<=0;scan_y<=scan_y+1'b1;end
                        else scan_x<=scan_x+1'b1;
                    end else component<=component+1'b1;
                    if(read_addr==FRAME_BYTES-1) begin
                        if((~next_read_crc)==expected_crc) begin
                            if(ENABLE_CNN) begin cnn_start<=1;scan_state<=CNN_WAIT;end
                            else begin
                                report_valid<=1;report_flags<=7;scan_state<=SCAN_IDLE;
                                verified_good<=verified_good+1'b1;O_verified_count<=O_verified_count+1'b1;O_good_pulse<=1;
                            end
                        end else begin
                            report_valid<=1;report_flags<=0;scan_bad<=scan_bad+1'b1;
                            O_error_pulse<=1;scan_state<=SCAN_IDLE;
                        end
                    end else begin read_addr<=read_addr+1'b1;scan_state<=SCAN_WAIT0;end
                end
                CNN_WAIT:if(cnn_done) begin
                    report_valid<=1;result_valid<=1;report_flags<=7;scan_state<=SCAN_IDLE;
                    verified_good<=verified_good+1'b1;O_verified_count<=O_verified_count+1'b1;O_good_pulse<=1;
                end
                default:begin scan_state<=SCAN_IDLE;O_error_pulse<=1;cnn_abort<=1;end
            endcase
        end
    end
endmodule

module link_image_ai(
    input wire I_sys_clk,I_rst_n,
    input wire [7:0] I_link_data,
    input wire I_link_req,
    output wire O_link_ack,O_link_return,
    output wire [3:0] O_led
);
    (* ASYNC_REG="TRUE" *) reg [1:0] reset_sync;
    always @(posedge I_sys_clk or negedge I_rst_n)
        if(!I_rst_n) reset_sync<=0;
        else reset_sync<={reset_sync[0],1'b1};
    wire [7:0] byte_data;
    wire byte_valid,byte_fault,good_pulse,error_pulse;
    wire [31:0] verified_count;
    gpio_byte_rx u_byte_rx(.I_clk(I_sys_clk),.I_rst_n(reset_sync[1]),
        .I_link_data(I_link_data),.I_link_req(I_link_req),.O_link_ack(O_link_ack),
        .O_data(byte_data),.O_valid(byte_valid),.I_ready(1'b1),.O_fault(byte_fault));
    image_ai_core u_image(.I_clk(I_sys_clk),.I_rst_n(reset_sync[1]),
        .I_data(byte_data),.I_valid(byte_valid),.I_fault(byte_fault),.O_link_return(O_link_return),
        .O_good_pulse(good_pulse),.O_error_pulse(error_pulse),.O_verified_count(verified_count));
    image_link_leds #(.ROLE_AI(1)) u_leds(.I_clk(I_sys_clk),.I_rst_n(reset_sync[1]),
        .I_good(good_pulse),.I_error(error_pulse),.O_led(O_led));
endmodule

module image_link_leds #(parameter ROLE_AI=0)(
    input wire I_clk,I_rst_n,I_good,I_error,
    output wire [3:0] O_led
);
    reg [25:0] heartbeat,recent;
    reg sticky_error;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin heartbeat<=0; recent<=0; sticky_error<=0; end
        else begin
            if(heartbeat==49999999) heartbeat<=0;
            else heartbeat<=heartbeat+1'b1;
            if(I_good) recent<=49999999;
            else if(recent!=0) recent<=recent-1'b1;
            if(I_error) sticky_error<=1;
        end
    end
    assign O_led={ROLE_AI!=0,sticky_error,recent!=0,heartbeat>=25000000};
endmodule
