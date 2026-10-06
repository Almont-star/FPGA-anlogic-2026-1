`timescale 1ns/1ps
module tb_raw_blacklevel_tone;
    reg clk = 0;
    always #5 clk = ~clk;
    reg rst_n = 0;
    reg [39:0] data = 0;
    reg valid = 0, user = 0, last = 0;
    reg [9:0] dest = 0;
    wire [39:0] od [0:3];
    wire ov [0:3], ou [0:3], ol [0:3];
    wire [9:0] ot [0:3];
    genvar g;
    generate for (g=0; g<4; g=g+1) begin: dut
        xt_raw_blacklevel_tone #(.MODE(g==3 ? 2:g), .BLACK_LEVEL(g==3 ? 0:64)) core
          (clk,rst_n,data,valid,user,last,dest,od[g],ov[g],ou[g],ol[g],ot[g]);
    end endgenerate

    // Reference uses integer arithmetic, including multiplication/division.
    function integer curve_ref;
        input integer z;
        integer y;
        begin
            if (z <= 4) y=4*z;
            else if (z <= 32) y=16+12*(z-4);
            else if (z <= 64) y=352+5*(z-32);
            else if (z <= 128) y=512+3*(z-64);
            else if (z <= 256) y=704+(z-128);
            else if (z <= 512) y=832+(z-256)/2;
            else if (z < 959) y=960+(z-512)/8+(z-512)/64;
            else y=1023;
            if (y>1023) y=1023;
            curve_ref=y;
        end
    endfunction
    function integer expected;
        input integer raw, mode_index;
        integer z;
        begin
            z=raw-(mode_index==3 ? 0:64);
            if(z<0) z=0;
            if(mode_index==0) expected=raw;
            else if(mode_index==1) expected=z;
            else expected=curve_ref(z);
        end
    endfunction
    reg [39:0] queued_data=0;
    reg queued_valid=0, queued_user=0, queued_last=0;
    reg [9:0] queued_dest=0;
    integer checks=0, cycles=0, m, l, value, wanted;
    integer coverage[0:3][0:3][0:1023];
    integer previous[0:3];
    integer standalone_users=0, together_users=0, gaps=0, resets=0;
    reg monotonic = 0;
    always @(posedge clk) begin
        #1;
        cycles=cycles+1;
        for(m=0;m<4;m=m+1) begin
            if(!rst_n) begin
                if ({od[m],ov[m],ou[m],ol[m],ot[m]} !== 53'd0)
                    $fatal(1,"reset output mode=%0d",m);
                checks=checks+1;
            end else begin
                if ({ov[m],ou[m],ol[m],ot[m]} !==
                    {queued_valid,queued_user,queued_last,queued_dest})
                    $fatal(1,"metadata latency mode=%0d cycle=%0d",m,cycles);
                checks=checks+1;
                for(l=0;l<4;l=l+1) begin
                    value=queued_data[l*10+:10];
                    wanted=queued_valid ? expected(value,m):0;
                    if(od[m][l*10+:10] !== wanted[9:0])
                        $fatal(1,"data mode=%0d lane=%0d raw=%0d got=%0d want=%0d cycle=%0d",m,l,value,od[m][l*10+:10],wanted,cycles);
                    checks=checks+1;
                    if(queued_valid) coverage[m][l][value]=coverage[m][l][value]+1;
                end
                if(monotonic && queued_valid) begin
                    if (od[m][9:0] < previous[m]) $fatal(1,"not monotonic mode=%0d",m);
                    previous[m]=od[m][9:0];
                    checks=checks+1;
                end
            end
        end
        if(!rst_n) begin
            queued_data=0; queued_valid=0; queued_user=0; queued_last=0; queued_dest=0;
            resets=resets+1;
        end else begin
            queued_data=data; queued_valid=valid; queued_user=user; queued_last=last; queued_dest=dest;
            if(user && !valid) standalone_users=standalone_users+1;
            if(user && valid) together_users=together_users+1;
            if(!valid) gaps=gaps+1;
        end
    end
    task drive;
        input [39:0] d;
        input v,u,e;
        input [9:0] t;
        begin
            @(negedge clk); data=d; valid=v; user=u; last=e; dest=t;
        end
    endtask
    integer n,a,b,c,d,seed=32'h134bc921,r;
    reg [39:0] stimulus;
    initial begin
        for(m=0;m<4;m=m+1) begin
            previous[m]=0;
            for(l=0;l<4;l=l+1) for(n=0;n<1024;n=n+1) coverage[m][l][n]=0;
        end
        repeat(3) @(negedge clk);
        rst_n=1;
        // All four lanes cover every RAW value, including monotonic output.
        monotonic=1;
        for(n=0;n<1024;n=n+1) begin
            stimulus={4{n[9:0]}};
            drive(stimulus,1,n==0,n==1023,n[9:0]);
        end
        drive(40'hffffffffff,0,1,1,10'h3ff);
        drive(0,0,0,0,0);
        monotonic=0;
        // Four different lane sequences exercise packing/order and boundaries.
        for(n=0;n<1024;n=n+1) begin
            a=n; b=1023-n; c=(n+65)%1024; d=(n*17+959)%1024;
            drive({d[9:0],c[9:0],b[9:0],a[9:0]},1,n==0,n%320==319,n[9:0]);
            if(n%13==0) drive(40'habcdefffff,0,n%26==0,n%39==0,10'h155);
        end
        // Deterministic random traffic; SOF can occur on an invalid cycle.
        for(n=0;n<12000;n=n+1) begin
            r=$random(seed); stimulus[31:0]=r; r=$random(seed); stimulus[39:32]=r[7:0];
            r=$random(seed);
            drive(stimulus,(r&3)!=0,n%337==0,n%320==319,r[19:10]);
            if(n==0 || n==338 || n==1024 || n==11997) begin
                rst_n=0;
                drive(40'hffffffffff,1,1,1,10'h3ff);
                drive(40'h123456789a,0,1,0,10'h2aa);
                rst_n=1;
            end
        end
        drive(40'hffffffffff,1,1,1,10'h3ff);
        drive(0,0,0,0,0);
        drive(0,0,0,0,0);
        @(negedge clk);
        for(m=0;m<4;m=m+1) for(l=0;l<4;l=l+1) for(n=0;n<1024;n=n+1) begin
            if(coverage[m][l][n]==0) $fatal(1,"missing coverage mode=%0d lane=%0d raw=%0d",m,l,n);
            checks=checks+1;
        end
        if(standalone_users==0 || together_users==0 || gaps==0 || resets<8) $fatal(1,"control coverage incomplete");
        if(expected(0,0)!=0 || expected(1023,0)!=1023 || expected(1023,1)!=959 ||
           expected(64,2)!=0 || expected(1023,2)!=1023 || expected(0,3)!=0 || expected(1023,3)!=1023)
            $fatal(1,"reference endpoint contracts");
        $display("tb_raw_blacklevel_tone PASS checks=%0d cycles=%0d modes=4 lanes=4 exhaustive=1024 standalone_user=%0d valid_user=%0d gaps=%0d resets=%0d",checks,cycles,standalone_users,together_users,gaps,resets);
        $finish;
    end
    initial begin #1000000; $fatal(1,"timeout"); end
endmodule
