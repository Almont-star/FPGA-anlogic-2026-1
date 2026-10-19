// HDMI-domain overlay, driven by independent configuration and camera mailboxes.
// Hex fields keep the hardware small and remain readable when the camera clock stops.
module sc520_hud #(parameter DIAGNOSTIC=1, parameter DETAILS=DIAGNOSTIC, parameter [3:0] PROFILE=1, parameter PROBE=0)(
    input wire I_clk,I_rst_n,I_vs,I_hs,I_de,
    input wire [23:0] I_rgb,
    input wire [79:0] I_config,
    input wire [159:0] I_camera,
    input wire I_camera_valid,
    input wire [2:0] I_probe,
    input wire [3:0] I_fault,
    output reg O_vs,O_hs,O_de,
    output reg [23:0] O_rgb
);
    reg vs_d,de_d,line_seen;
    reg [11:0] x,y;
    reg [79:0] cfg_snapshot;
    reg [159:0] camera;
    reg camera_valid;
    reg [2:0] probe;
    reg [3:0] faults;
    wire [11:0] px=(I_de && !de_d) ? 12'd0:x;
    wire [11:0] py=(I_de && !de_d) ? (line_seen ? y+1'b1:12'd0):y;
    wire panel=I_de && px>=16 && px<656 && py>=176 && py<(DETAILS ? 296:216);
    wire [11:0] lx=px-16,ly=py-176;
    wire [5:0] column=lx[9:4];
    reg [2:0] row;
    reg [4:0] local_y;
    always @* begin
        if(ly<20) begin row=0;local_y=ly;end
        else if(ly<40) begin row=1;local_y=ly-20;end
        else if(ly<60) begin row=2;local_y=ly-40;end
        else if(ly<80) begin row=3;local_y=ly-60;end
        else if(ly<100) begin row=4;local_y=ly-80;end
        else begin row=5;local_y=ly-100;end
    end
    wire [2:0] font_row=local_y[3:1];
    reg [7:0] character;
    reg [31:0] number;
    reg [3:0] digit;
    function [7:0] hexchar;
        input [3:0] n;
        begin hexchar=n<10 ? 8'h30+n:8'h41+n-10; end
    endfunction
    function [63:0] glyph;
        input [7:0] c;
        begin case(c)
            "0":glyph=64'h3c666e7666663c00; "1":glyph=64'h1838181818187e00;
            "2":glyph=64'h3c66061c30607e00; "3":glyph=64'h3c66061c06663c00;
            "4":glyph=64'h0c1c3c6c7e0c0c00; "5":glyph=64'h7e607c0606663c00;
            "6":glyph=64'h1c30607c66663c00; "7":glyph=64'h7e66060c18181800;
            "8":glyph=64'h3c66663c66663c00; "9":glyph=64'h3c66663e060c3800;
            "A":glyph=64'h183c66667e666600; "B":glyph=64'h7c66667c66667c00;
            "C":glyph=64'h3c66606060663c00; "D":glyph=64'h786c6666666c7800;
            "E":glyph=64'h7e60607c60607e00; "F":glyph=64'h7e60607c60606000;
            "H":glyph=64'h6666667e66666600; "I":glyph=64'h7e18181818187e00;
            "L":glyph=64'h6060606060607e00; "N":glyph=64'h66767e7e6e666600;
            "P":glyph=64'h7c66667c60606000; "R":glyph=64'h7c66667c786c6600;
            "S":glyph=64'h3c66603c06663c00; "V":glyph=64'h66666666663c1800;
            "T":glyph=64'h7e18181818181800;
            "W":glyph=64'h6363636b7f776300; "Z":glyph=64'h7e060c1830607e00;
            "=":glyph=64'h00007e007e000000; default:glyph=0;
        endcase end
    endfunction
    always @* begin
        character=" "; number=0; digit=0;
        case(row)
            0: begin
                case(column)
                    0:character="S";1:character="C";2:character="5";3:character="2";4:character="0";
                    6:character=PROBE ? "P":DIAGNOSTIC ? "D":"F";7:character=hexchar(PROFILE);
                    9:character="I";10:character="=";
                    11,12,13,14:begin number={16'd0,cfg_snapshot[79:64]}; digit=14-column; character=hexchar(number>>(digit*4));end
                    16:character="C";17:character=hexchar({3'd0,cfg_snapshot[63]});
                    19:character="V";20:character=hexchar({3'd0,cfg_snapshot[62]});
                    22:character="E";23:character=hexchar(cfg_snapshot[60:57]);
                    25:character="P";26:character=hexchar(cfg_snapshot[56:53]);
                    default:character=" ";
                endcase
            end
            1: begin
                case(column)
                    0:character="A";1:character="=";
                    2,3,4,5:begin number={16'd0,cfg_snapshot[52:37]};digit=5-column;character=hexchar(number>>(digit*4));end
                    7:character="R";8:character="=";
                    9,10:begin number={24'd0,cfg_snapshot[36:29]};digit=10-column;character=hexchar(number>>(digit*4));end
                    12:character="W";13:character="=";
                    14,15:begin number={24'd0,cfg_snapshot[28:21]};digit=15-column;character=hexchar(number>>(digit*4));end
                    17:character="H";18:character=hexchar({3'd0,cfg_snapshot[20]});
                    20:character="H";21:character="Z";22:character="=";
                    23,24,25,26:begin number={16'd0,cfg_snapshot[15:0]};digit=26-column;character=hexchar(number>>(digit*4));end
                    default:character=" ";
                endcase
            end
            2: begin
                case(column)
                    0:character="F";1:character="=";
                    2,3,4,5,6,7,8,9:begin number=camera[159:128];digit=9-column;character=hexchar(number>>(digit*4));end
                    11:character="B";12:character="=";
                    13,14,15,16:begin number={16'd0,camera[127:112]};digit=16-column;character=hexchar(number>>(digit*4));end
                    18:character="L";19:character="=";
                    20,21,22:begin number={22'd0,camera[111:102]};digit=22-column;character=hexchar(number>>(digit*4));end
                    24:character="E";25:character=hexchar(camera[101:98]);
                    27:character="V";28:character=hexchar({3'd0,camera_valid});
                    default:character=" ";
                endcase
            end
            3: begin
                case(column)
                    0:character="N";1:character="=";
                    2,3,4,5,6:begin number={12'd0,camera[97:78]};digit=6-column;character=hexchar(number>>(digit*4));end
                    8:character="L";9:character="=";
                    10,11,12:begin number={22'd0,camera[77:68]};digit=12-column;character=hexchar(number>>(digit*4));end
                    14:character="E";15:character=hexchar(camera[67:64]);
                    17:character="S";18:character=hexchar({3'd0,camera[23]});
                    default:character=" ";
                endcase
            end
            4: begin
                case(column%8)
                    0:character="P";1:character=(column<16) ? "0":"1";
                    2:character=(column[3]) ? "1":"0";3:character="=";
                    4,5,6:begin
                        case(column/8)
                            0:number={22'd0,camera[63:54]};1:number={22'd0,camera[53:44]};
                            2:number={22'd0,camera[43:34]};default:number={22'd0,camera[33:24]};
                        endcase
                        digit=6-(column%8);character=hexchar(number>>(digit*4));
                    end
                    default:character=" ";
                endcase
                if(column>=32) character=" ";
            end
            5: begin
                case(column)
                    0:character="C";1:character="=";
                    2,3,4:begin number={20'd0,camera[22:11]};digit=4-column;character=hexchar(number>>(digit*4));end
                    6:character="N";7:character="=";
                    8,9,10:begin number={21'd0,camera[10:0]};digit=10-column;character=hexchar(number>>(digit*4));end
                    12:character=PROBE ? "T":" ";13:character=PROBE ? "=":" ";
                    14:character=PROBE ? hexchar({1'b0,probe}):" ";
                    16:character=PROBE ? "F":" ";17:character=PROBE ? "=":" ";
                    18:character=PROBE ? hexchar(faults):" ";
                    default:character=" ";
                endcase
            end
            default:character=" ";
        endcase
    end
    wire [63:0] bitmap=glyph(character);
    wire ink=local_y<16 && bitmap[63-{font_row,lx[3:1]}];
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            vs_d<=0;de_d<=0;line_seen<=0;x<=0;y<=0;cfg_snapshot<=0;camera<=0;camera_valid<=0;
            probe<=0;faults<=0;
            O_vs<=0;O_hs<=0;O_de<=0;O_rgb<=0;
        end else begin
            vs_d<=I_vs;de_d<=I_de;
            if(I_vs && !vs_d) begin
                x<=0;y<=0;line_seen<=0;cfg_snapshot<=I_config;camera<=I_camera;camera_valid<=I_camera_valid;
                probe<=I_probe;faults<=I_fault;
            end
            else if(I_de && !de_d) begin x<=1;y<=py;line_seen<=1;end
            else if(I_de) x<=x+1'b1;
            O_vs<=I_vs;O_hs<=I_hs;O_de<=I_de;
            O_rgb<=!I_de ? 24'd0:panel ? (ink ? 24'hffff00:24'h101820):I_rgb;
        end
    end
endmodule
