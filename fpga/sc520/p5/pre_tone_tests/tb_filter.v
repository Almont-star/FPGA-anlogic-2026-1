`timescale 1ns/1ps
module tb_filter;
    reg clk=0;
    always #5 clk=~clk;
    reg rst=0,bypass=0,valid=0,user=0,last=0;
    reg [95:0] data=0;
    wire [95:0] out;
    wire ov,ou,ol;
    sc520_rgb_denoise_4 #(.WIDTH(`W),.HEIGHT(`H),.RANGE(16)) dut(
        .I_clk(clk),.I_rst_n(rst),.I_bypass(bypass),.I_tdata(data),
        .I_valid(valid),.I_user(user),.I_last(last),
        .O_tdata(out),.O_valid(ov),.O_user(ou),.O_last(ol));
    integer fd,rc,n=0;
    reg [199:0] vec;
    initial begin
        fd=$fopen("vectors.hex","r");
        if(!fd)$fatal(1,"vectors missing");
        while(!$feof(fd)) begin
            rc=$fscanf(fd,"%h\n",vec);
            if(rc==1)begin
                @(negedge clk);
                data=vec[95:0];valid=vec[96];user=vec[97];last=vec[98];
                bypass=vec[99];rst=vec[100];
                @(posedge clk);#1;
                if({ou,ol,ov,out}!=={vec[198],vec[199],vec[197],vec[196:101]})
                    $fatal(1,"cycle %0d want %h got %h",n,{vec[198],vec[199],vec[197],vec[196:101]},{ou,ol,ov,out});
                n=n+1;
            end
        end
        $display("FILTER PASS cycles=%0d",n);
        $finish;
    end
endmodule
