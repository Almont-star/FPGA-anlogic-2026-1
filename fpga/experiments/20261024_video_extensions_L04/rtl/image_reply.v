module image_reply #(
    parameter integer UART_BIT_CYCLES=434
)(
    input wire I_clk,I_rst_n,I_report_valid,
    input wire [31:0] I_report_seq,
    input wire [15:0] I_report_length,
    input wire [7:0] I_report_flags,
    input wire [15:0] I_good_count,I_bad_count,
    input wire I_result_valid,
    input wire [1:0] I_result_label,
    input wire [7:0] I_result_margin,
    output wire O_tx,
    output reg O_error_pulse
);
    localparam IDLE=0,BUILD_CRC=1,SEND=2,DRAIN=3;
    reg [1:0] state;
    reg [7:0] packet[0:31];
    reg [4:0] byte_index,crc_index,last_byte;
    reg has_result;
    reg [15:0] crc;
    wire uart_ready;
    integer n;
    function [15:0] crc_byte;
        input [15:0] c; input [7:0] b;
        reg [15:0] v; integer k;
        begin
            v=c^{b,8'h00};
            for(k=0;k<8;k=k+1) v=v[15] ? (v<<1)^16'h1021 : v<<1;
            crc_byte=v;
        end
    endfunction
    wire [15:0] next_crc=crc_byte(crc,packet[crc_index]);
    link_uart_tx #(.BIT_CYCLES(UART_BIT_CYCLES)) u_uart(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_data(packet[byte_index]),
        .I_valid(state==SEND),.O_ready(uart_ready),.O_tx(O_tx));
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=IDLE; byte_index<=0; crc_index<=2; crc<=16'hffff; O_error_pulse<=0;last_byte<=15;has_result<=0;
            for(n=0;n<32;n=n+1) packet[n]<=0;
        end else begin
            O_error_pulse<=0;
            if(I_report_valid && state!=IDLE) O_error_pulse<=1;
            case(state)
                IDLE:if(I_report_valid) begin
                    packet[0]<=8'hd3; packet[1]<=8'h91; packet[2]<=2; packet[3]<=I_report_flags;
                    packet[4]<=I_report_seq[7:0]; packet[5]<=I_report_seq[15:8];
                    packet[6]<=I_report_seq[23:16]; packet[7]<=I_report_seq[31:24];
                    packet[8]<=I_report_length[7:0]; packet[9]<=I_report_length[15:8];
                    packet[10]<=I_good_count[7:0]; packet[11]<=I_good_count[15:8];
                    packet[12]<=I_bad_count[7:0]; packet[13]<=I_bad_count[15:8];
                    has_result<=I_result_valid;last_byte<=I_result_valid ? 31:15;
                    packet[16]<=8'hd3;packet[17]<=8'ha2;packet[18]<=3;packet[19]<={6'b0,I_result_label};
                    packet[20]<=I_report_seq[7:0];packet[21]<=I_report_seq[15:8];
                    packet[22]<=I_report_seq[23:16];packet[23]<=I_report_seq[31:24];
                    packet[24]<=48;packet[25]<=13;packet[26]<=64;packet[27]<=64;
                    packet[28]<=I_result_margin;packet[29]<=1;
                    crc<=16'hffff; crc_index<=2; byte_index<=0; state<=BUILD_CRC;
                end
                BUILD_CRC:begin
                    crc<=next_crc;
                    if(crc_index==13) begin
                        packet[14]<=next_crc[15:8]; packet[15]<=next_crc[7:0];
                        if(has_result) begin crc<=16'hffff;crc_index<=18;end
                        else state<=SEND;
                    end else if(crc_index==29) begin
                        packet[30]<=next_crc[15:8];packet[31]<=next_crc[7:0];state<=SEND;
                    end else crc_index<=crc_index+1'b1;
                end
                SEND:if(uart_ready) begin
                    if(byte_index==last_byte) state<=DRAIN;
                    else byte_index<=byte_index+1'b1;
                end
                DRAIN:if(uart_ready) state<=IDLE;
                default:state<=IDLE;
            endcase
        end
    end
endmodule
