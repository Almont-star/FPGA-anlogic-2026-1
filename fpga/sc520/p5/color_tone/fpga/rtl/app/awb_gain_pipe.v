// Exact saturated Q16 AWB gain, one request per clock, 50 register stages.
// Equivalent to min(floor(({sum_g,16'b0}) / denominator), 20'hfffff).
// This is NOT an approximate reciprocal or a frame-rate gain update.
module awb_gain_pipe (
    input wire        I_clk,
    input wire        I_rst_n,
    input wire        I_valid,
    input wire [31:0] I_sum_g,
    input wire [31:0] I_denominator,
    output reg        O_valid,
    output reg [19:0] O_gain
);
    localparam integer QUOTIENT_BITS = 20;
    localparam integer LATENCY = 50;
    localparam integer ALIGN_STAGES = LATENCY - (QUOTIENT_BITS + 1);

    reg [31:0] remainder_pipe [0:QUOTIENT_BITS];
    reg [31:0] denominator_pipe [0:QUOTIENT_BITS];
    reg [19:0] dividend_pipe [0:QUOTIENT_BITS];
    reg [19:0] quotient_pipe [0:QUOTIENT_BITS];
    reg [QUOTIENT_BITS:0] overflow_pipe;
    reg [LATENCY-2:0] valid_pipe;
    reg [19:0] aligned_gain [0:ALIGN_STAGES-2];
    // The committed vendor netlist resets ONLY the output registers. Its
    // 49 internal valid stages have configuration INIT=0, but are not cleared
    // by rst. Preserve that behavior, including requests in flight at reset.
    initial valid_pipe = {(LATENCY-1){1'b0}};

    // q >= 2^20 iff floor(numerator / 2^20) >= denominator.
    // numerator={sum_g,16'b0}, so the skipped high quotient bits can be
    // decided with ONE comparison. Division by zero matches vendor saturation.
    always @(posedge I_clk) begin
        remainder_pipe[0] <= {4'd0, I_sum_g[31:4]};
        denominator_pipe[0] <= I_denominator;
        dividend_pipe[0] <= {I_sum_g[3:0], 16'd0};
        quotient_pipe[0] <= 20'd0;
        overflow_pipe[0] <= ({4'd0, I_sum_g[31:4]} >= I_denominator);
        valid_pipe <= {valid_pipe[LATENCY-3:0], I_valid};
    end

    genvar s;
    generate for (s=1; s<=QUOTIENT_BITS; s=s+1) begin: divide_stage
        wire [32:0] shifted_remainder =
            {remainder_pipe[s-1], dividend_pipe[s-1][19]};
        wire [32:0] difference =
            shifted_remainder - {1'b0, denominator_pipe[s-1]};
        // For non-overflow requests r<d before EVERY step. Therefore
        // difference[32] is the borrow flag and a nonnegative result fits 32 bits.
        // Overflow requests are ignored and saturated after stage 20.
        always @(posedge I_clk) begin
            remainder_pipe[s] <= difference[32] ?
                shifted_remainder[31:0] : difference[31:0];
            denominator_pipe[s] <= denominator_pipe[s-1];
            dividend_pipe[s] <= {dividend_pipe[s-1][18:0], 1'b0};
            quotient_pipe[s] <= {quotient_pipe[s-1][18:0], !difference[32]};
            overflow_pipe[s] <= overflow_pipe[s-1];
        end
    end endgenerate

    // Keep the committed AWB pixel/gain alignment unchanged. Only 20 gain
    // bits traverse this tail, not a 48-bit quotient plus a 32-bit divisor.
    integer k;
    always @(posedge I_clk) begin
        aligned_gain[0] <= overflow_pipe[QUOTIENT_BITS] ?
            20'hfffff : quotient_pipe[QUOTIENT_BITS];
        for (k=1; k<ALIGN_STAGES-1; k=k+1)
            aligned_gain[k] <= aligned_gain[k-1];
    end
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            O_valid <= 1'b0;
            O_gain <= 20'd0;
        end else begin
            O_valid <= valid_pipe[LATENCY-2];
            O_gain <= aligned_gain[ALIGN_STAGES-2];
        end
    end
endmodule
