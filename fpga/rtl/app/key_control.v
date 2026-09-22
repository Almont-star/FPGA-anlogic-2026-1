module key_control #(
    parameter integer DEBOUNCE_CYCLES = 20'd1_000_000
)(
    input  wire       I_clk,
    input  wire       I_rst_n,
    input  wire [3:0] I_key_n,
    output reg  [3:0] O_press
);
    reg [3:0] S_sync0, S_sync1, S_stable;
    reg [19:0] S_count [0:3];
    integer i;

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            S_sync0 <= 4'hf;
            S_sync1 <= 4'hf;
            S_stable <= 4'hf;
            O_press <= 4'd0;
            for(i = 0; i < 4; i = i + 1)
                S_count[i] <= 20'd0;
        end else begin
            S_sync0 <= I_key_n;
            S_sync1 <= S_sync0;
            O_press <= 4'd0;
            for(i = 0; i < 4; i = i + 1) begin
                if(S_sync1[i] == S_stable[i])
                    S_count[i] <= 20'd0;
                else if(S_count[i] == DEBOUNCE_CYCLES - 1) begin
                    S_count[i] <= 20'd0;
                    S_stable[i] <= S_sync1[i];
                    if(S_sync1[i] == 1'b0)
                        O_press[i] <= 1'b1;
                end else
                    S_count[i] <= S_count[i] + 1'b1;
            end
        end
    end
endmodule
