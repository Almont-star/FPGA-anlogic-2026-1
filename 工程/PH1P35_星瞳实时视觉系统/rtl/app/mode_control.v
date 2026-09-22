module mode_control(
    input  wire       I_clk,
    input  wire       I_rst_n,
    input  wire [3:0] I_key_press,
    input  wire       I_frame_start,
    output reg  [1:0] O_mode_active,
    output reg  [1:0] O_threshold_preset,
    output reg        O_armed,
    output reg        O_clear_alarm
);
    reg [1:0] S_mode_requested;
    localparam [1:0] MODE_RAW = 2'd0;

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_mode_requested <= MODE_RAW;
            O_mode_active <= MODE_RAW;
            O_threshold_preset <= 2'd1;
            O_armed <= 1'b0;
            O_clear_alarm <= 1'b0;
        end else begin
            O_clear_alarm <= 1'b0;
            if(I_key_press[0])
                S_mode_requested <= S_mode_requested + 1'b1;
            if(I_key_press[1])
                O_armed <= ~O_armed;
            if(I_key_press[2])
                O_clear_alarm <= 1'b1;
            if(I_key_press[3]) begin
                if(O_threshold_preset == 2'd2)
                    O_threshold_preset <= 2'd0;
                else
                    O_threshold_preset <= O_threshold_preset + 1'b1;
            end
            if(I_frame_start)
                O_mode_active <= S_mode_requested;
        end
    end
endmodule
