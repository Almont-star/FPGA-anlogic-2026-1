module red_mask_96(
    input  wire [95:0] I_tdata,
    input  wire [1:0]  I_preset,
    output wire [3:0]  O_mask
);
    reg [7:0] S_r_min, S_delta;
    always @(*) begin
        case(I_preset)
            2'd0: begin S_r_min = 8'd120; S_delta = 8'd40; end
            2'd2: begin S_r_min = 8'd180; S_delta = 8'd80; end
            default: begin S_r_min = 8'd150; S_delta = 8'd60; end
        endcase
    end

    function F_is_red;
        input [23:0] I_pixel;
        input [7:0] I_r_min;
        input [7:0] I_delta;
        reg [8:0] rg;
        reg [8:0] rb;
        begin
            rg = {1'b0, I_pixel[23:16]} - {1'b0, I_pixel[15:8]};
            rb = {1'b0, I_pixel[23:16]} - {1'b0, I_pixel[7:0]};
            F_is_red = (I_pixel[23:16] >= I_r_min) &&
                       (I_pixel[23:16] >= I_pixel[15:8]) &&
                       (I_pixel[23:16] >= I_pixel[7:0]) &&
                       (rg >= I_delta) && (rb >= I_delta);
        end
    endfunction

    assign O_mask = {F_is_red(I_tdata[95:72], S_r_min, S_delta),
                     F_is_red(I_tdata[71:48], S_r_min, S_delta),
                     F_is_red(I_tdata[47:24], S_r_min, S_delta),
                     F_is_red(I_tdata[23:0],  S_r_min, S_delta)};
endmodule
