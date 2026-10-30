// Module: gray_96; combinational RGB-to-gray conversion for four RGB24 pixels.
// Clock/reset: none (combinational); stream control must bypass this module unchanged.
// Resources: adders only. TODO(阶段3): evaluate colorimetric accuracy against scoring scenes.
module gray_96(
    input  wire [95:0] I_tdata,
    output wire [95:0] O_tdata
);
    function [23:0] F_gray;
        input [23:0] I_pixel;
        reg [7:0] y;
        begin
            y = {2'b0, I_pixel[23:18]} + {1'b0, I_pixel[15:9]} + {2'b0, I_pixel[7:2]};
            F_gray = {y, y, y};
        end
    endfunction

    assign O_tdata = {F_gray(I_tdata[95:72]), F_gray(I_tdata[71:48]),
                      F_gray(I_tdata[47:24]), F_gray(I_tdata[23:0])};
endmodule
