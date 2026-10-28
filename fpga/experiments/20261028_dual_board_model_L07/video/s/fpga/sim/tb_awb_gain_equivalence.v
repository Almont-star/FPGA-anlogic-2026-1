`timescale 1ns/1ps
module tb_awb_gain_equivalence;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0, valid=0;
    reg [31:0] sum_g=0, denominator=1;
    wire done_new, done_old;
    wire [19:0] gain_new;
    wire [47:0] quotient_old;
    wire [19:0] gain_old = (|quotient_old[47:20]) ? 20'hfffff : quotient_old[19:0];
    awb_gain_pipe dut(.I_clk(clk),.I_rst_n(rst_n),.I_valid(valid),
        .I_sum_g(sum_g),.I_denominator(denominator),.O_valid(done_new),.O_gain(gain_new));
    divider reference_dut(.clk(clk),.rst(!rst_n),.start(valid),
        .denominator(denominator),.numerator({sum_g,16'd0}),
        .done(done_old),.quotient(quotient_old),.remainder());
    reg [49:0] expected_valid=0;
    reg [19:0] expected_gain [0:49];
    reg [47:0] num, q;
    integer j, cycle=0, checked=0, i, seed=32'h1633a91d;
    integer saturated=0, unsaturated=0;
    reg [31:0] g, d;
    always @(posedge clk) begin
        cycle=cycle+1;
        for(j=49;j>0;j=j-1) expected_gain[j]=expected_gain[j-1];
        num={sum_g,16'd0};
        q=(denominator==0) ? 48'hffffffffffff : num/denominator;
        expected_gain[0]=(|q[47:20]) ? 20'hfffff : q[19:0];
        expected_valid={expected_valid[48:0],valid};
        if(!rst_n) begin
            // Verified vendor behavior: only output stage is reset; requests
            // in the internal pipeline continue, rather than being flushed.
            expected_valid[49]=0;
            expected_gain[49]=0;
        end
        #1;
        if(done_new !== expected_valid[49] || done_old !== done_new)
            $fatal(1,"AWB valid/latency mismatch cycle=%0d old=%b new=%b model=%b",cycle,done_old,done_new,expected_valid[49]);
        if(done_new) begin
            if(gain_new !== expected_gain[49] || gain_new !== gain_old)
                $fatal(1,"AWB gain mismatch cycle=%0d new=%h vendor=%h model=%h",cycle,gain_new,gain_old,expected_gain[49]);
            checked=checked+1;
            if(gain_new==20'hfffff) saturated=saturated+1;
            else unsaturated=unsaturated+1;
        end
    end
    task request(input [31:0] green, input [31:0] den, input enable);
        begin @(negedge clk); sum_g=green; denominator=den; valid=enable; end
    endtask
    task directed;
        begin
            request(0,1,1); request(1,1,1); request(15,1,1); request(16,1,1);
            request(31,2,1); request(32,2,1); request(47,3,1); request(48,3,1);
            request(32'hffffffff,1,1); request(32'hffffffff,32'hffffffff,1);
            request(32'hffffffff,32'h10000000,1); request(32'hffffffff,32'h0fffffff,1);
            request(32'h80000000,32'hffffffff,1); request(1,0,1); request(0,0,1);
        end
    endtask
    initial begin
        repeat(5) @(negedge clk); rst_n=1;
        directed();
        for(i=0;i<2500;i=i+1) begin
            g=$random(seed); d=$random(seed);
            case(i%6)
                0: d=(g>>4);
                1: d=(g>>4)+1;
                2: begin g=g&32'h03ffffff; d=(d&32'h03ffffff)+1; end
                3: d=1;
                default: begin end
            endcase
            request(g,d,(i<600)||((i%5)!=0));
        end
        // Reset with outstanding requests; preserve vendor output-only reset.
        @(negedge clk); rst_n=0; valid=0;
        repeat(4) @(negedge clk); rst_n=1;
        directed();
        for(i=0;i<200;i=i+1) request($random(seed),$random(seed),1);
        request(0,1,0); repeat(60) @(negedge clk);
        if(checked<2100 || saturated<500 || unsaturated<500)
            $fatal(1,"insufficient gain coverage checked=%0d sat=%0d unsat=%0d",checked,saturated,unsaturated);
        $display("tb_awb_gain_equivalence PASS compared=%0d saturated=%0d unsaturated=%0d continuous/bubbles/reset latency=50",
                 checked,saturated,unsaturated);
        $finish;
    end
endmodule
