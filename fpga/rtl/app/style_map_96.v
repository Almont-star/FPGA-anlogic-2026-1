`include "xt_params.vh"
// Stateless four-lane RGB mapping; no frame buffer, multiplier or divider.
module style_map_96(input wire[95:0] I_tdata,I_gray,input wire[2:0] I_style,output wire[95:0] O_tdata);
    function[23:0] F_map;
        input[23:0] rgb; input[7:0] y; input[2:0] style;
        begin
            case(style)
                `XT_STYLE_GRAY: F_map={y,y,y};
                `XT_STYLE_BINARY: F_map=(y>=`XT_BINARY_THRESHOLD)?24'hffffff:24'h000000;
                `XT_STYLE_POSTER: F_map={{4{rgb[23:22]}},{4{rgb[15:14]}},{4{rgb[7:6]}}};
                `XT_STYLE_PSEUDO: case(y[7:5])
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
