`include "xt_params.vh"
// Stateless four-lane RGB mapping; no frame buffer, multiplier or divider.
// Poster and pseudo-colour deliberately expand the camera's useful 0..127
// indoor range. Values at/above 128 saturate instead of wrapping.
module style_map_96(input wire[95:0] I_tdata,I_gray,input wire[2:0] I_style,output wire[95:0] O_tdata);
    function[7:0] F_poster_channel;
        input[7:0] x;
        reg[1:0] level;
        begin
            level=x[7]?2'b11:x[6:5];
            F_poster_channel={4{level}};
        end
    endfunction
    function[2:0] F_pseudo_index;
        input[7:0] y;
        begin
            F_pseudo_index=y[7]?3'd7:y[6:4];
        end
    endfunction
    function[23:0] F_map;
        input[23:0] rgb; input[7:0] y; input[2:0] style;reg[2:0]pseudo_index;
        begin
            pseudo_index=F_pseudo_index(y);
            case(style)
                `XT_STYLE_GRAY: F_map={y,y,y};
                `XT_STYLE_BINARY: F_map=(y>=`XT_BINARY_THRESHOLD)?24'hffffff:24'h000000;
                `XT_STYLE_POSTER: F_map={F_poster_channel(rgb[23:16]),F_poster_channel(rgb[15:8]),F_poster_channel(rgb[7:0])};
                `XT_STYLE_PSEUDO: case(pseudo_index)
                    0:F_map=24'h000080; 1:F_map=24'h0000ff; 2:F_map=24'h00ffff; 3:F_map=24'h00ff00;
                    4:F_map=24'h80ff00; 5:F_map=24'hffff00; 6:F_map=24'hff8000; 7:F_map=24'hff0000;
                endcase
                `XT_STYLE_DUOTONE: F_map=(y>=`XT_BINARY_THRESHOLD)?`XT_DUOTONE_LIGHT:`XT_DUOTONE_DARK;
                default:F_map=rgb;
            endcase
        end
    endfunction
    genvar lane;
    generate for(lane=0;lane<4;lane=lane+1) begin:g_lane
        assign O_tdata[lane*24+:24]=F_map(I_tdata[lane*24+:24],I_gray[lane*24+:8],I_style);
    end endgenerate
endmodule
