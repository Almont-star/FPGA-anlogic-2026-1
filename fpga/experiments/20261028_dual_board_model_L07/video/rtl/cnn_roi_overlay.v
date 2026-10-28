module cnn_roi_overlay(
    input wire I_src_clk,I_src_rst_n,I_fresh,
    input wire [2:0] I_state,
    input wire [1:0] I_identity,
    input wire I_warning,
    input wire [10:0] I_x,I_width,
    input wire [9:0] I_y,I_height,
    input wire [31:0] I_inference_ms,
    input wire [15:0] I_age_ms,
    input wire I_clk,I_rst_n,I_vsync,I_hsync,I_de,
    input wire [23:0] I_data,
    output reg O_vsync,O_hsync,O_de,
    output reg [23:0] O_data
);
    // Decimal conversion is iterative, avoiding a divider in the pixel path.
    reg [16:0] infer_binary,age_binary;
    reg [19:0] infer_work,age_work,infer_bcd,age_bcd;
    reg [4:0] digit_step;
    reg digit_busy;
    reg [19:0] infer_adjust,age_adjust;
    integer n;
    always @*begin
        infer_adjust=infer_work;age_adjust=age_work;
        for(n=0;n<5;n=n+1)begin
            if(infer_work[n*4+:4]>=5)infer_adjust[n*4+:4]=infer_work[n*4+:4]+3;
            if(age_work[n*4+:4]>=5)age_adjust[n*4+:4]=age_work[n*4+:4]+3;
        end
    end
    always @(posedge I_src_clk or negedge I_src_rst_n)begin
        if(!I_src_rst_n)begin
            infer_binary<=0;age_binary<=0;infer_work<=0;age_work<=0;infer_bcd<=0;age_bcd<=0;
            digit_step<=0;digit_busy<=0;
        end else if(!digit_busy)begin
            infer_binary<=I_inference_ms>99999?17'd99999:I_inference_ms[16:0];
            age_binary<={1'b0,I_age_ms};infer_work<=0;age_work<=0;digit_step<=0;digit_busy<=1;
        end else begin
            infer_work<={infer_adjust[18:0],infer_binary[16]};
            age_work<={age_adjust[18:0],age_binary[16]};
            infer_binary<=infer_binary<<1;age_binary<=age_binary<<1;
            if(digit_step==16)begin
                infer_bcd<={infer_adjust[18:0],infer_binary[16]};
                age_bcd<={age_adjust[18:0],age_binary[16]};digit_busy<=0;
            end else digit_step<=digit_step+1'b1;
        end
    end
    localparam PAYLOAD_BITS=89;
    wire [PAYLOAD_BITS-1:0] source_payload={I_fresh,I_state,I_identity,I_warning,
        I_x,I_y,I_width,I_height,infer_bcd,age_bcd};
    reg [PAYLOAD_BITS-1:0] mailbox;
    reg request_toggle,ack_toggle;
    (* ASYNC_REG="TRUE" *) reg ack_meta,ack_sync;
    (* ASYNC_REG="TRUE" *) reg request_meta,request_sync;
    always @(posedge I_src_clk or negedge I_src_rst_n) begin
        if(!I_src_rst_n) begin mailbox<=0;request_toggle<=0;ack_meta<=0;ack_sync<=0;end
        else begin
            ack_meta<=ack_toggle;ack_sync<=ack_meta;
            if(ack_sync==request_toggle && source_payload!=mailbox) begin
                mailbox<=source_payload;request_toggle<=!request_toggle;
            end
        end
    end
    reg [PAYLOAD_BITS-1:0] displayed;
    reg vs_d,de_d;
    reg [10:0] x;
    reg [9:0] y;
    wire fresh;wire [2:0] state;wire [1:0] identity;wire warning;
    wire [10:0] bx,bw;wire [9:0] by,bh;
    wire [19:0] infer_digits,age_digits;
    assign {fresh,state,identity,warning,bx,by,bw,bh,infer_digits,age_digits}=displayed;
    wire face=fresh && (state==1 || state==2);
    wire [11:0] right={1'b0,bx}+{1'b0,bw};
    wire [10:0] bottom={1'b0,by}+{1'b0,bh};
    wire box=face && x>=bx && {1'b0,x}<right && y>=by && {1'b0,y}<bottom &&
        (x<bx+3 || {1'b0,x}+3>=right || y<by+3 || {1'b0,y}+3>=bottom);
    wire [23:0] color=warning?24'hff3030:24'h20ff40;
    function [34:0] glyph;
        input [7:0] c;
        begin
            case(c)
                "A":glyph=35'b01110_10001_10001_11111_10001_10001_10001;
                "B":glyph=35'b11110_10001_10001_11110_10001_10001_11110;
                "C":glyph=35'b01111_10000_10000_10000_10000_10000_01111;
                "D":glyph=35'b11110_10001_10001_10001_10001_10001_11110;
                "E":glyph=35'b11111_10000_10000_11110_10000_10000_11111;
                "F":glyph=35'b11111_10000_10000_11110_10000_10000_10000;
                "G":glyph=35'b01111_10000_10000_10111_10001_10001_01111;
                "H":glyph=35'b10001_10001_10001_11111_10001_10001_10001;
                "I":glyph=35'b11111_00100_00100_00100_00100_00100_11111;
                "J":glyph=35'b00111_00010_00010_00010_00010_10010_01100;
                "K":glyph=35'b10001_10010_10100_11000_10100_10010_10001;
                "L":glyph=35'b10000_10000_10000_10000_10000_10000_11111;
                "M":glyph=35'b10001_11011_10101_10101_10001_10001_10001;
                "N":glyph=35'b10001_11001_11001_10101_10011_10011_10001;
                "O":glyph=35'b01110_10001_10001_10001_10001_10001_01110;
                "P":glyph=35'b11110_10001_10001_11110_10000_10000_10000;
                "Q":glyph=35'b01110_10001_10001_10001_10101_10010_01101;
                "R":glyph=35'b11110_10001_10001_11110_10100_10010_10001;
                "S":glyph=35'b01111_10000_10000_01110_00001_00001_11110;
                "T":glyph=35'b11111_00100_00100_00100_00100_00100_00100;
                "U":glyph=35'b10001_10001_10001_10001_10001_10001_01110;
                "V":glyph=35'b10001_10001_10001_10001_10001_01010_00100;
                "W":glyph=35'b10001_10001_10001_10101_10101_11011_10001;
                "X":glyph=35'b10001_10001_01010_00100_01010_10001_10001;
                "Y":glyph=35'b10001_10001_01010_00100_00100_00100_00100;
                "Z":glyph=35'b11111_00001_00010_00100_01000_10000_11111;
                "0":glyph=35'b01110_10001_10011_10101_11001_10001_01110;
                "1":glyph=35'b00100_01100_00100_00100_00100_00100_01110;
                "2":glyph=35'b01110_10001_00001_00010_00100_01000_11111;
                "3":glyph=35'b11110_00001_00001_01110_00001_00001_11110;
                "4":glyph=35'b00010_00110_01010_10010_11111_00010_00010;
                "5":glyph=35'b11111_10000_10000_11110_00001_00001_11110;
                "6":glyph=35'b01110_10000_10000_11110_10001_10001_01110;
                "7":glyph=35'b11111_00001_00010_00100_01000_01000_01000;
                "8":glyph=35'b01110_10001_10001_01110_10001_10001_01110;
                "9":glyph=35'b01110_10001_10001_01111_00001_00001_01110;
                "a":glyph=35'b00000_00000_01110_00001_01111_10001_01111;
                "i":glyph=35'b00100_00000_01100_00100_00100_00100_01110;
                "t":glyph=35'b01000_01000_11100_01000_01000_01001_00110;
                "e":glyph=35'b00000_00000_01110_10001_11111_10000_01111;
                "s":glyph=35'b00000_00000_01111_10000_01110_00001_11110;
                "w":glyph=35'b00000_00000_10001_10001_10101_11011_10001;
                "n":glyph=35'b00000_00000_11110_10001_10001_10001_10001;
                "g":glyph=35'b00000_00000_01111_10001_01111_00001_01110;
                "y":glyph=35'b00000_00000_10001_10001_01111_00001_01110;
                "o":glyph=35'b00000_00000_01110_10001_10001_10001_01110;
                "z":glyph=35'b00000_00000_11111_00010_00100_01000_11111;
                "h":glyph=35'b10000_10000_11110_10001_10001_10001_10001;
                "u":glyph=35'b00000_00000_10001_10001_10001_10011_01101;
                "j":glyph=35'b00010_00000_00110_00010_00010_10010_01100;
                "_":glyph=35'b00000_00000_00000_00000_00000_00000_11111;
                ":":glyph=35'b00000_00100_00100_00000_00100_00100_00000;
                default:glyph=0;
            endcase
        end
    endfunction
    // Text layout uses power-of-two cells, with no division in the HDMI path.
    reg [7:0] character;
    reg [34:0] bitmap;
    reg text_pixel;
    reg [4:0] character_index;
    reg [2:0] text_col,text_row;
    reg [239:0] status_text;
    reg [3:0] digit;
    reg [10:0] text_x;
    always @*begin
        character=32;bitmap=0;text_pixel=0;character_index=0;text_col=0;text_row=0;digit=0;text_x=x-24;
        status_text="AI WAIT                       ";
        if(fresh)case(state)
            0:status_text="AI NO FACE                    ";
            1:case(identity)
                1:status_text="AI ai_test NORMAL             ";
                2:status_text="AI wangyao WARN               ";
                3:status_text="AI zhoujinhao WARN            ";
                default:status_text="AI MODEL ERROR                ";
            endcase
            2:status_text="AI UNKNOWN WARN               ";
            3:status_text="AI QUALITY                    ";
            4:status_text="AI MODEL ERROR                ";
            5:status_text="AI LINK ERROR                 ";
            6:status_text="AI INFERENCE ERROR            ";
            default:status_text="AI MODEL ERROR                ";
        endcase
        else if(state==5)status_text="AI LINK ERROR                 ";
        if(x>=24 && x<504 && y>=96 && y<110)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y-96)>>1;
            character=status_text[239-character_index*8-:8];
        end else if(x>=24 && x<504 && y>=114 && y<128)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y-114)>>1;
            case(character_index)
                0:character="A";1:character="I";3:character="M";4:character="S";5:character=":";
                6,7,8,9,10:begin digit=infer_digits>>((10-character_index)*4);character=48+digit;end
                13:character="A";14:character="G";15:character="E";16:character=":";
                17,18,19,20,21:begin digit=age_digits>>((21-character_index)*4);character=48+digit;end
            endcase
        end
        bitmap=glyph(character);
        if(text_col<5 && text_row<7)text_pixel=bitmap[34-text_row*5-text_col];
    end
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            request_meta<=0;request_sync<=0;ack_toggle<=0;displayed<=0;
            x<=0;y<=0;vs_d<=0;de_d<=0;O_vsync<=0;O_hsync<=0;O_de<=0;O_data<=0;
        end else begin
            request_meta<=request_toggle;request_sync<=request_meta;
            vs_d<=I_vsync;de_d<=I_de;
            if(I_vsync && !vs_d) begin
                x<=0;y<=0;
                if(request_sync!=ack_toggle)begin displayed<=mailbox;ack_toggle<=request_sync;end
            end else if(I_de) x<=x+1'b1;
            else if(de_d) begin x<=0;y<=y+1'b1;end
            O_vsync<=I_vsync;O_hsync<=I_hsync;O_de<=I_de;
            O_data<=I_data;
            if(I_de && box)O_data<=color;
            if(I_de && text_pixel)O_data<=face?color:24'hffff40;
        end
    end
endmodule
