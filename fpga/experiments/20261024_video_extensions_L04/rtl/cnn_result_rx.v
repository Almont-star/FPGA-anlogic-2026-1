module cnn_result_rx #(
    parameter integer UART_BIT_CYCLES=434,
    parameter integer FRESH_CYCLES=100000000,
    parameter integer PACKET_TIMEOUT_CYCLES=500000
)(
    input wire I_clk,I_rst_n,I_uart,
    input wire I_result_accept,
    input wire [31:0] I_result_frame_id,
    output reg O_update,O_fresh,
    output reg [1:0] O_label,
    output reg [7:0] O_margin,
    output reg [31:0] O_frame_id
);
    wire [7:0] byte_data;
    wire byte_valid,framing_error;
    link_uart_rx #(.BIT_CYCLES(UART_BIT_CYCLES)) u_uart_rx(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_rx(I_uart),
        .O_data(byte_data),.O_valid(byte_valid),.O_framing_error(framing_error));
    reg [4:0] index;
    reg [31:0] gap_timer,fresh_timer,expected_id,packet_id;
    reg authorized,shape_ok,have_result;
    reg [1:0] label;
    reg [7:0] margin,crc_hi;
    reg [15:0] crc;
    function [15:0] crc_byte;
        input [15:0] c;input [7:0] b;
        reg [15:0] v;integer k;
        begin
            v=c^{b,8'b0};
            for(k=0;k<8;k=k+1) v=v[15]?(v<<1)^16'h1021:v<<1;
            crc_byte=v;
        end
    endfunction
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            index<=0;gap_timer<=0;fresh_timer<=0;expected_id<=0;
            packet_id<=0;authorized<=0;shape_ok<=0;have_result<=0;label<=0;
            margin<=0;crc_hi<=0;crc<=16'hffff;
            O_update<=0;O_fresh<=0;O_label<=0;O_margin<=0;O_frame_id<=0;
        end else begin
            O_update<=0;
            if(I_result_accept) begin
                expected_id<=I_result_frame_id;
                authorized<=!have_result || I_result_frame_id!=O_frame_id;
            end
            if(O_fresh) begin
                if(fresh_timer>=FRESH_CYCLES-1) begin
                    fresh_timer<=0;O_fresh<=0;O_update<=1;
                end else fresh_timer<=fresh_timer+1'b1;
            end
            if(index!=0) begin
                if(gap_timer>=PACKET_TIMEOUT_CYCLES-1) begin index<=0;gap_timer<=0;end
                else gap_timer<=gap_timer+1'b1;
            end
            if(framing_error) begin index<=0;gap_timer<=0;end
            else if(byte_valid) begin
                gap_timer<=0;
                case(index)
                    0:if(byte_data==8'hd3) index<=1;
                    1:if(byte_data==8'ha2) begin index<=2;crc<=16'hffff;shape_ok<=1;end
                      else if(byte_data!=8'hd3) index<=0;
                    default:begin
                        index<=index+1'b1;
                        if(index<=13) crc<=crc_byte(crc,byte_data);
                        case(index)
                            2:if(byte_data!=3) shape_ok<=0;
                            3:begin label<=byte_data[1:0];if(byte_data>3)shape_ok<=0;end
                            4:packet_id[7:0]<=byte_data;
                            5:packet_id[15:8]<=byte_data;
                            6:packet_id[23:16]<=byte_data;
                            7:packet_id[31:24]<=byte_data;
                            8:if(byte_data!=48)shape_ok<=0;
                            9:if(byte_data!=13)shape_ok<=0;
                            10,11:if(byte_data!=64)shape_ok<=0;
                            12:margin<=byte_data;
                            13:if(byte_data!=1)shape_ok<=0;
                            14:crc_hi<=byte_data;
                            15:begin
                                index<=0;
                                if(shape_ok && {crc_hi,byte_data}==crc && authorized &&
                                   packet_id==expected_id && !I_result_accept) begin
                                    O_label<=label;O_margin<=margin;O_frame_id<=packet_id;
                                    O_update<=1;O_fresh<=1;fresh_timer<=0;authorized<=0;have_result<=1;
                                end
                            end
                        endcase
                    end
                endcase
            end
        end
    end
endmodule
