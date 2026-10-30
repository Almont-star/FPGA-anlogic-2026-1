module cnn_roi_overlay #(
    parameter CONTROLLED=0
)(
    input wire I_src_clk,I_src_rst_n,I_fresh,I_display_valid,I_stale,
    input wire [2:0] I_state,
    input wire [1:0] I_identity,
    input wire I_warning,
    input wire [10:0] I_x,I_width,
    input wire [9:0] I_y,I_height,
    input wire [31:0] I_inference_ms,
    input wire [15:0] I_age_ms,
    input wire [31:0] I_frame_id,I_perf_frame_id,I_capture_cycles,I_tx_cycles,I_wait_cycles,I_interval_cycles,
    input wire [2:0] I_perf_flags,
    input wire I_clk,I_rst_n,I_vsync,I_hsync,I_de,
    input wire [23:0] I_data,
    output reg O_vsync,O_hsync,O_de,
    output reg [23:0] O_data,
    input wire I_ai_enable,
    input wire [31:0] I_mode_epoch,
    input wire [2:0] I_control_state,
    input wire I_result_manual
);
    wire effective_enable=CONTROLLED?I_ai_enable:1'b1;
    wire [31:0] effective_epoch=CONTROLLED?I_mode_epoch:32'd0;
    wire [2:0] effective_control=CONTROLLED?I_control_state:3'd0;
    wire effective_manual=CONTROLLED?I_result_manual:1'b0;
    // Preserve the original 246 fields at the low end, then the 40 BCD bits.
    reg [281:0] conversion_fields,published_fields;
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
            digit_step<=0;digit_busy<=0;conversion_fields<=0;published_fields<=0;
        end else if(!digit_busy && (!I_display_valid || (I_frame_id==I_perf_frame_id && I_perf_flags[0])))begin
            conversion_fields<={effective_epoch,effective_control,effective_manual,I_display_valid,I_stale,I_fresh,I_state,I_identity,I_warning,I_x,I_y,I_width,I_height,I_frame_id,I_perf_frame_id,I_capture_cycles,I_tx_cycles,I_wait_cycles,I_interval_cycles,I_perf_flags};
            infer_binary<=I_inference_ms>99999?17'd99999:I_inference_ms[16:0];
            age_binary<={1'b0,I_age_ms};infer_work<=0;age_work<=0;digit_step<=0;digit_busy<=1;
        end else if(digit_busy)begin
            infer_work<={infer_adjust[18:0],infer_binary[16]};
            age_work<={age_adjust[18:0],age_binary[16]};
            infer_binary<=infer_binary<<1;age_binary<=age_binary<<1;
            if(digit_step==16)begin
                published_fields<=conversion_fields;
                infer_bcd<={infer_adjust[18:0],infer_binary[16]};
                age_bcd<={age_adjust[18:0],age_binary[16]};digit_busy<=0;
            end else digit_step<=digit_step+1'b1;
        end
    end
    localparam PAYLOAD_BITS=322;
    wire [PAYLOAD_BITS-1:0] source_payload={published_fields,infer_bcd,age_bcd};
    reg [PAYLOAD_BITS-1:0] mailbox;
    reg request_toggle,ack_toggle;
    (* ASYNC_REG="TRUE" *) reg ack_meta,ack_sync;
    (* ASYNC_REG="TRUE" *) reg request_meta,request_sync;
    wire normal_mode_ready;
    always @(posedge I_src_clk or negedge I_src_rst_n) begin
        if(!I_src_rst_n) begin mailbox<=0;request_toggle<=0;ack_meta<=0;ack_sync<=0;end
        else begin
            ack_meta<=ack_toggle;ack_sync<=ack_meta;
            if(ack_sync==request_toggle && source_payload!=mailbox && (!CONTROLLED || normal_mode_ready)) begin
                mailbox<=source_payload;request_toggle<=!request_toggle;
            end
        end
    end
    // This held mailbox cannot be blocked behind BCD or a SOF-held result.
    // Every enable transition has a new epoch supplied by the controller.
    localparam [32:0] RESET_MODE=CONTROLLED?33'd0:{1'b1,32'd0};
    wire [32:0] source_mode={effective_enable,effective_epoch};
    reg [32:0] mode_mailbox;
    reg mode_request_toggle,mode_ack_toggle;
    (* ASYNC_REG="TRUE" *) reg mode_ack_meta,mode_ack_sync;
    (* ASYNC_REG="TRUE" *) reg mode_request_meta,mode_request_sync;
    // A slow pixel clock may still be receiving a preceding fast request.
    // Do not send a future normal epoch before pixel has ACKed its fast epoch.
    assign normal_mode_ready=mode_ack_sync==mode_request_toggle && mode_mailbox[31:0]==source_payload[321:290];
    always @(posedge I_src_clk or negedge I_src_rst_n)begin
        if(!I_src_rst_n)begin
            mode_mailbox<=RESET_MODE;mode_request_toggle<=0;
            mode_ack_meta<=0;mode_ack_sync<=0;
        end else begin
            mode_ack_meta<=mode_ack_toggle;mode_ack_sync<=mode_ack_meta;
            if(mode_ack_sync==mode_request_toggle && source_mode!=mode_mailbox)begin
                mode_mailbox<=source_mode;mode_request_toggle<=!mode_request_toggle;
            end
        end
    end
    reg [32:0] desired_mode;
    reg display_enable;
    reg [31:0] display_epoch;
    wire mode_pending=mode_request_sync!=mode_ack_toggle;
    // A fast message arriving on this very SOF takes precedence too.
    wire [32:0] next_mode=mode_pending?mode_mailbox:desired_mode;
    wire mode_changed=next_mode!={display_enable,display_epoch};
    reg [PAYLOAD_BITS-1:0] displayed;
    reg vs_d,de_d;
    reg [10:0] x;
    reg [9:0] y;
    wire display_valid,stale,fresh;wire [2:0] state;wire [1:0] identity;wire warning;
    wire [10:0] bx,bw;wire [9:0] by,bh;
    wire [19:0] infer_digits,age_digits;
    wire [31:0] result_frame,perf_frame,cap_cycles,tx_cycles,wait_cycles,interval_cycles;
    wire [2:0] perf_flags;
    wire [31:0] result_epoch;
    wire [2:0] control_state;
    wire result_manual;
    assign {result_epoch,control_state,result_manual,display_valid,stale,fresh,state,identity,warning,bx,by,bw,bh,result_frame,perf_frame,cap_cycles,tx_cycles,wait_cycles,interval_cycles,perf_flags,infer_digits,age_digits}=displayed;
    wire face=display_valid && (state==1 || state==2);
    wire [11:0] right={1'b0,bx}+{1'b0,bw};
    wire [10:0] bottom={1'b0,by}+{1'b0,bh};
    wire box=face && x>=bx && {1'b0,x}<right && y>=by && {1'b0,y}<bottom &&
        ((x<bx+3 || {1'b0,x}+3>=right) && (!stale || !y[3]) ||
         (y<by+3 || {1'b0,y}+3>=bottom) && (!stale || !x[3]));
    wire [23:0] color=stale?24'hffbf00:warning?24'hff3030:24'h20ff40;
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
    reg [239:0] perf_text;
    reg [239:0] control_text,source_text;
    reg [31:0] hex_value;
    always @*begin
        perf_text="                              ";hex_value=0;
        control_text="AUTO                          ";
        case(control_state)
            1:control_text="KEY CAPTURE                   ";
            2:control_text="KEY QUEUED                    ";
            3:control_text="KEY RUNNING                   ";
        endcase
        source_text=result_manual?"SRC:KEY                       ":"SRC:AUTO                      ";
        character=32;bitmap=0;text_pixel=0;character_index=0;text_col=0;text_row=0;digit=0;text_x=x-24;
        status_text="AI WAIT                       ";
        if(stale && face)begin
            case(identity)
                1:status_text="LAST ai_test                  ";
                2:status_text="LAST wangyao                  ";
                3:status_text="LAST zhoujinhao               ";
                default:status_text="LAST UNKNOWN                  ";
            endcase
        end else if(fresh)case(state)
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
        if(perf_flags[0] && result_frame==perf_frame && x>=24 && x<504 && y>=132 && y<164)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y<146?(y-132):(y-150))>>1;
            if(y<146)begin
                perf_text="CAP:         TX:              ";
                hex_value=character_index<12?cap_cycles:tx_cycles;
            end else begin
                perf_text="WAIT:         UPD:            ";
                hex_value=character_index<13?wait_cycles:interval_cycles;
            end
            character=perf_text[239-character_index*8-:8];
            if(y<146 && ((character_index>=4 && character_index<=11)||(character_index>=16 && character_index<=23)))begin
                digit=hex_value>>((character_index<12?11-character_index:23-character_index)*4);
                character=digit<10?48+digit:65+digit-10;
            end
            if(y>=150 && ((character_index>=5 && character_index<=12)||(character_index>=18 && character_index<=25)))begin
                digit=hex_value>>((character_index<13?12-character_index:25-character_index)*4);
                character=digit<10?48+digit:65+digit-10;
            end
            if(y>=146 && y<150)character=32;
        end
        if(perf_flags[0] && result_frame==perf_frame && x>=24 && x<504 && y>=168 && y<182)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y-168)>>1;
            perf_text="FID:         FLAGS:           ";
            character=perf_text[239-character_index*8-:8];
            if(character_index>=4 && character_index<=11)begin
                digit=result_frame>>((11-character_index)*4);
                character=digit<10?48+digit:65+digit-10;
            end
            if(character_index==19)character=48+{1'b0,perf_flags};
        end
        if(CONTROLLED && x>=24 && x<504 && y>=78 && y<92)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y-78)>>1;
            character=control_text[239-character_index*8-:8];
        end
        if(CONTROLLED && (fresh || display_valid || stale) && x>=24 && x<504 && y>=186 && y<200)begin
            character_index=text_x[8:4];text_col=text_x[3:1];text_row=(y-186)>>1;
            character=source_text[239-character_index*8-:8];
        end
        bitmap=glyph(character);
        if(text_col<5 && text_row<7)text_pixel=bitmap[34-text_row*5-text_col];
    end
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            request_meta<=0;request_sync<=0;ack_toggle<=0;displayed<=0;
            mode_request_meta<=0;mode_request_sync<=0;mode_ack_toggle<=0;
            desired_mode<=RESET_MODE;display_enable<=!CONTROLLED;display_epoch<=0;
            x<=0;y<=0;vs_d<=0;de_d<=0;O_vsync<=0;O_hsync<=0;O_de<=0;O_data<=0;
        end else begin
            request_meta<=request_toggle;request_sync<=request_meta;
            mode_request_meta<=mode_request_toggle;mode_request_sync<=mode_request_meta;
            if(mode_pending)begin desired_mode<=mode_mailbox;mode_ack_toggle<=mode_request_sync;end
            // Obsolete ordinary payloads must release their source even without VS.
            if(CONTROLLED && request_sync!=ack_toggle && mailbox[321:290]!=next_mode[31:0])
                ack_toggle<=request_sync;
            vs_d<=I_vsync;de_d<=I_de;
            if(I_vsync && !vs_d) begin
                x<=0;y<=0;
                if(CONTROLLED && (mode_pending || mode_changed))begin
                    display_enable<=next_mode[32];display_epoch<=next_mode[31:0];
                    displayed<=0;
                end else if(request_sync!=ack_toggle)begin
                    ack_toggle<=request_sync;
                    if(!CONTROLLED || (display_enable && mailbox[321:290]==next_mode[31:0]))
                        displayed<=mailbox;
                end
            end else if(I_de) x<=x+1'b1;
            else if(de_d) begin x<=0;y<=y+1'b1;end
            O_vsync<=I_vsync;O_hsync<=I_hsync;O_de<=I_de;
            O_data<=I_data;
            if(I_de && display_enable && box)O_data<=color;
            if(I_de && display_enable && text_pixel)O_data<=face?color:24'hffff40;
        end
    end
endmodule
