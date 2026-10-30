module cnn_result_rx #(
    parameter integer UART_BIT_CYCLES=434,
    parameter integer FRESH_CYCLES=100000000,
    parameter integer DISPLAY_CYCLES=500000000,
    parameter integer PACKET_TIMEOUT_CYCLES=500000,
    parameter integer AGE_TICK_CYCLES=50000
)(
    input wire I_clk,I_rst_n,I_uart,
    input wire I_result_accept,I_result_cancel,I_link_error,
    input wire [31:0] I_result_frame_id,I_result_pixel_crc,
    output reg O_update,O_fresh,O_packet_valid,
    output reg O_display_valid,O_stale,
    output reg [2:0] O_state,
    output reg [1:0] O_identity,
    output reg O_warning,
    output reg [10:0] O_x,O_width,
    output reg [9:0] O_y,O_height,
    output reg [15:0] O_detect,O_margin,O_age_ms,
    output reg signed [15:0] O_score,
    output reg [31:0] O_frame_id,O_inference_ms
);
    wire [7:0] byte_data;
    wire byte_valid,framing_error;
    link_uart_rx #(.BIT_CYCLES(UART_BIT_CYCLES)) u_uart_rx(
        .I_clk(I_clk),.I_rst_n(I_rst_n),.I_rx(I_uart),
        .O_data(byte_data),.O_valid(byte_valid),.O_framing_error(framing_error));
    reg [5:0] index;
    reg [31:0] gap_timer,fresh_timer,display_timer,age_tick,expected_id,expected_crc;
    reg authorized,have_result;
    reg [7:0] packet[2:37];
    reg [7:0] crc_hi;
    reg [15:0] crc;
    wire [31:0] packet_id={packet[11],packet[10],packet[9],packet[8]};
    wire [31:0] pixel_crc={packet[35],packet[34],packet[33],packet[32]};
    wire [15:0] px={packet[13],packet[12]},py={packet[15],packet[14]};
    wire [15:0] pw={packet[17],packet[16]},ph={packet[19],packet[18]};
    wire face=packet[4]==1 || packet[4]==2;
    wire valid_box=pw!=0 && ph!=0 && px<1280 && py<720 &&
        {1'b0,px}+{1'b0,pw}<=1280 && {1'b0,py}+{1'b0,ph}<=720;
    wire valid_state=packet[4]<=6 && packet[5]<=3 && packet[6]<=1 &&
        (packet[4]!=1 || (packet[5]>=1 && packet[6]==(packet[5]!=1))) &&
        (packet[4]==1 || packet[5]==0) &&
        (packet[4]!=2 || packet[6]==1) &&
        (face || packet[6]==0) && (face?valid_box:(px==0 && py==0 && pw==0 && ph==0));
    wire shape_ok=packet[2]==4 && packet[3]==40 &&
        (packet[7]==1 || packet[7]==8'h80) &&
        packet[26]==0 && packet[27]==0 && packet[36]==1 && packet[37]==0 &&
        !packet[21][7] && {packet[25],packet[24]}!=16'hffff && valid_state;
    wire fault_event=packet[7]==8'h80 && (packet[4]==4 || packet[4]==6) &&
        packet_id==0 && pixel_crc==0 && packet[5]==0 && packet[6]==0 &&
        px==0 && py==0 && pw==0 && ph==0 &&
        {packet[21],packet[20],packet[23],packet[22],packet[25],packet[24]}==48'b0 &&
        {packet[31],packet[30],packet[29],packet[28]}==0;
    function [15:0] crc_byte;
        input [15:0] c;input [7:0] b;
        reg [15:0] v;integer k;
        begin v=c^{b,8'b0};
            for(k=0;k<8;k=k+1) v=v[15]?(v<<1)^16'h1021:v<<1;
            crc_byte=v;
        end
    endfunction
    integer i;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            index<=0;gap_timer<=0;fresh_timer<=0;display_timer<=0;age_tick<=0;expected_id<=0;expected_crc<=0;
            authorized<=0;have_result<=0;crc_hi<=0;crc<=16'hffff;
            for(i=2;i<38;i=i+1)packet[i]<=0;
            O_display_valid<=0;O_stale<=0;
            O_update<=0;O_fresh<=0;O_packet_valid<=0;O_state<=0;O_identity<=0;
            O_warning<=0;O_x<=0;O_y<=0;O_width<=0;O_height<=0;
            O_detect<=0;O_margin<=0;O_score<=0;O_frame_id<=0;O_inference_ms<=0;O_age_ms<=0;
        end else begin
            O_update<=0;O_packet_valid<=0;
            if(I_result_accept) begin
                expected_id<=I_result_frame_id;expected_crc<=I_result_pixel_crc;
                authorized<=!have_result || I_result_frame_id!=O_frame_id;
            end
            if(I_result_cancel)authorized<=0;
            if(have_result && O_age_ms!=16'hffff)begin
                if(age_tick>=AGE_TICK_CYCLES-1)begin age_tick<=0;O_age_ms<=O_age_ms+1'b1;end
                else age_tick<=age_tick+1'b1;
            end
            if(O_display_valid) begin
                if(display_timer>=DISPLAY_CYCLES-1)begin
                    O_display_valid<=0;O_stale<=0;O_identity<=0;O_warning<=0;
                    O_x<=0;O_y<=0;O_width<=0;O_height<=0;O_update<=1;
                end else begin
                    display_timer<=display_timer+1'b1;
                    if(display_timer>=FRESH_CYCLES-1)O_stale<=1;
                end
            end
            if(O_fresh) begin
                if(fresh_timer>=FRESH_CYCLES-1) begin
                    fresh_timer<=0;O_fresh<=0;O_update<=1;
                end else fresh_timer<=fresh_timer+1'b1;
            end
            // A recent authenticated model/accelerator fault is more specific than
            // the expected image timeout while the AI receiver is disabled.
            if(I_link_error && !(O_fresh && (O_state==4 || O_state==6)))begin
                O_fresh<=0;O_state<=5;O_update<=1;O_display_valid<=0;O_stale<=0;
                O_identity<=0;O_warning<=0;O_x<=0;O_y<=0;O_width<=0;O_height<=0;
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
                    1:if(byte_data==8'ha4) begin index<=2;crc<=16'hffff;end
                      else if(byte_data!=8'hd3) index<=0;
                    default:begin
                        index<=index+1'b1;
                        if(index<=37)begin packet[index]<=byte_data;crc<=crc_byte(crc,byte_data);end
                        if(index==38)crc_hi<=byte_data;
                        if(index==39)begin
                            index<=0;
                            if(shape_ok && {crc_hi,byte_data}==crc && fault_event) begin
                                O_display_valid<=0;O_stale<=0;
                                O_state<=packet[4][2:0];O_identity<=0;O_warning<=0;
                                O_x<=0;O_y<=0;O_width<=0;O_height<=0;
                                O_detect<=0;O_score<=0;O_margin<=0;O_inference_ms<=0;
                                O_update<=1;O_fresh<=1;fresh_timer<=0;age_tick<=0;O_age_ms<=0;
                                // No packet-valid pulse, frame-ID change, or authorization
                                // consumption: an event can never complete an image.
                            end else if(shape_ok && packet[7]==1 && {crc_hi,byte_data}==crc && authorized &&
                               packet_id==expected_id && pixel_crc==expected_crc &&
                               !I_result_accept && !I_result_cancel && !I_link_error) begin
                                O_display_valid<=face;O_stale<=0;display_timer<=0;
                                O_state<=packet[4][2:0];O_identity<=packet[5][1:0];O_warning<=packet[6][0];
                                O_x<=px[10:0];O_y<=py[9:0];O_width<=pw[10:0];O_height<=ph[9:0];
                                O_detect<={packet[21],packet[20]};O_score<={packet[23],packet[22]};
                                O_margin<={packet[25],packet[24]};
                                O_inference_ms<={packet[31],packet[30],packet[29],packet[28]};
                                O_frame_id<=packet_id;O_update<=1;O_packet_valid<=1;O_fresh<=1;
                                fresh_timer<=0;age_tick<=0;O_age_ms<=0;authorized<=0;have_result<=1;
                            end
                        end
                    end
                endcase
            end
        end
    end
endmodule
