`timescale 1ns/1ps
// Characterize the committed vendor divider using TD's official primitive models.
module tb_divider_reference;
    reg clk=0; always #5 clk=~clk;
    reg rst=1, start=0;
    reg [31:0] sum_g=0, denominator=1;
    wire [47:0] quotient;
    wire done;
    divider reference_dut(.clk(clk),.rst(rst),.start(start),
        .denominator(denominator),.numerator({sum_g,16'd0}),
        .done(done),.quotient(quotient),.remainder());
    reg [47:0] expected [0:2047];
    integer accepted_at [0:2047];
    integer tail=0, head=0, cycle=0, latency=-1, i;
    reg [47:0] num;
    always @(posedge clk) begin
        cycle=cycle+1;
        if(!rst && start) begin
            num={sum_g,16'd0};
            expected[tail]=(denominator==0) ? 48'hffffffffffff : num/denominator;
            accepted_at[tail]=cycle;
            tail=tail+1;
        end
        #1;
        if(!rst && done) begin
            if(head>=tail) $fatal(1,"unexpected divider done");
            if(quotient !== expected[head])
                $fatal(1,"vendor divide mismatch item=%0d q=%h expected=%h",head,quotient,expected[head]);
            if(latency<0) latency=cycle-accepted_at[head];
            if(cycle-accepted_at[head] != latency) $fatal(1,"variable divider latency");
            head=head+1;
        end
    end
    task request(input [31:0] g, input [31:0] d, input valid);
        begin @(negedge clk); sum_g=g; denominator=d; start=valid; end
    endtask
    initial begin
        repeat(4) @(negedge clk); rst=0;
        request(1,1,1); request(0,1,1); request(32'hffffffff,1,1);
        request(32'hffffffff,32'hffffffff,1); request(16,1,1);
        request(15,1,1); request(31,2,1); request(32,2,1);
        request(1,0,1); request(0,0,1);
        for(i=0;i<1000;i=i+1) request($random,$random,(i<300)||((i%5)!=0));
        request(0,1,0); repeat(60) @(negedge clk);
        if(head != tail || head<800) $fatal(1,"divider coverage incomplete");
        if(latency != 49) $fatal(1,"50-stage divider latency not expected: offset=%0d",latency);
        $display("tb_divider_reference PASS requests=%0d latency_registers=%0d cycle_offset=%0d",head,latency+1,latency);
        $finish;
    end
endmodule
