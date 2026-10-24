module cnn_roi_overlay(
    input wire I_src_clk,I_src_rst_n,I_fresh,
    input wire [1:0] I_label,
    input wire I_clk,I_rst_n,I_vsync,I_hsync,I_de,
    input wire [23:0] I_data,
    output reg O_vsync,O_hsync,O_de,
    output reg [23:0] O_data
);
    wire [2:0] source_payload={I_fresh,I_label};
    reg [2:0] mailbox;
    reg request_toggle,ack_toggle;
    (* ASYNC_REG="TRUE" *) reg ack_meta,ack_sync;
    (* ASYNC_REG="TRUE" *) reg request_meta,request_sync;
    // Mailbox remains stable until the destination consumes it at frame blanking.
    always @(posedge I_src_clk or negedge I_src_rst_n) begin
        if(!I_src_rst_n) begin mailbox<=0;request_toggle<=0;ack_meta<=0;ack_sync<=0;end
        else begin
            ack_meta<=ack_toggle;ack_sync<=ack_meta;
            if(ack_sync==request_toggle && source_payload!=mailbox) begin
                mailbox<=source_payload;request_toggle<=!request_toggle;
            end
        end
    end
    reg [2:0] displayed;
    reg vs_d,de_d;
    reg [10:0] x;
    reg [9:0] y;
    wire fresh=displayed[2];
    wire [1:0] label=displayed[1:0];
    wire box=fresh && label!=0 && x>=384 && x<896 && y>=104 && y<616 &&
             (x<387 || x>=893 || y<107 || y>=613);
    wire [23:0] color=label==3?24'hff3030:24'h20ff40;
    function [34:0] glyph;
        input [7:0] c;
        begin
            case(c)
                "R":glyph=35'b11110_10001_10001_11110_10100_10010_10001;
                "O":glyph=35'b01110_10001_10001_10001_10001_10001_01110;
                "I":glyph=35'b11111_00100_00100_00100_00100_00100_11111;
                "C":glyph=35'b01111_10000_10000_10000_10000_10000_01111;
                "N":glyph=35'b10001_11001_11001_10101_10011_10011_10001;
                "A":glyph=35'b01110_10001_10001_11111_10001_10001_10001;
                "B":glyph=35'b11110_10001_10001_11110_10001_10001_11110;
                "W":glyph=35'b10001_10001_10001_10101_10101_11011_10001;
                "T":glyph=35'b11111_00100_00100_00100_00100_00100_00100;
                "?":glyph=35'b01110_10001_00001_00010_00100_00000_00100;
                "-":glyph=35'b00000_00000_00000_11111_00000_00000_00000;
                default:glyph=0;
            endcase
        end
    endfunction
    reg [7:0] character;
    reg [34:0] bitmap;
    reg text_pixel;
    integer text_col,text_row,character_index;
    always @* begin
        character=32;bitmap=0;text_pixel=0;
        text_col=0;text_row=0;character_index=0;
        // A separate label describes a fixed ROI classifier, not a detector.
        if(x>=384 && x<528 && y>=76 && y<90) begin
            character_index=(x-384)/12;
            text_col=((x-384)%12)/2;text_row=(y-76)/2;
            case(character_index)
                0:character="R";1:character="O";2:character="I";
                4:character="C";5,6:character="N";
                8:character=!fresh?"W":label==1?"A":label==2?"B":label==3?"?":"-";
                9:if(!fresh)character="A";
                10:if(!fresh)character="I";
                11:if(!fresh)character="T";
            endcase
            bitmap=glyph(character);
            if(text_col<5 && text_row<7)text_pixel=bitmap[34-text_row*5-text_col];
        end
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
            if(I_de && text_pixel)O_data<=fresh?(label==0?24'hffffff:color):24'hffff40;
        end
    end
endmodule
