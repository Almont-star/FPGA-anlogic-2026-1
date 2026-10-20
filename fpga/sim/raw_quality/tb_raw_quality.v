`timescale 1ns/1ps
module tb_raw_quality;
    reg clk=0, rst=0;
    always #5 clk=~clk;
    reg [52:0] s=0, eraw=0, et0=0, et1=0, et2=0, e19=0, e20=0;
    wire [52:0] raw19,raw20,t0,t1,t2,c19,c20;
    xt_raw_horizontal_denoise_4 #(.BYPASS(1),.RANGE(8)) d19(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(s[39:0]),.I_tvalid(s[40]),.I_tlast(s[41]),.I_tuser(s[42]),.I_tdest(s[52:43]),
        .O_tdata(raw19[39:0]),.O_tvalid(raw19[40]),.O_tlast(raw19[41]),.O_tuser(raw19[42]),.O_tdest(raw19[52:43]));
    xt_raw_horizontal_denoise_4 #(.BYPASS(0),.RANGE(8)) d20(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(s[39:0]),.I_tvalid(s[40]),.I_tlast(s[41]),.I_tuser(s[42]),.I_tdest(s[52:43]),
        .O_tdata(raw20[39:0]),.O_tvalid(raw20[40]),.O_tlast(raw20[41]),.O_tuser(raw20[42]),.O_tdest(raw20[52:43]));
    xt_raw_blacklevel_tone #(.MODE(0)) m0(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(s[39:0]),.I_tvalid(s[40]),.I_tlast(s[41]),.I_tuser(s[42]),.I_tdest(s[52:43]),
        .O_tdata(t0[39:0]),.O_tvalid(t0[40]),.O_tlast(t0[41]),.O_tuser(t0[42]),.O_tdest(t0[52:43]));
    xt_raw_blacklevel_tone #(.MODE(1)) m1(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(s[39:0]),.I_tvalid(s[40]),.I_tlast(s[41]),.I_tuser(s[42]),.I_tdest(s[52:43]),
        .O_tdata(t1[39:0]),.O_tvalid(t1[40]),.O_tlast(t1[41]),.O_tuser(t1[42]),.O_tdest(t1[52:43]));
    xt_raw_blacklevel_tone #(.MODE(2)) m2(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(s[39:0]),.I_tvalid(s[40]),.I_tlast(s[41]),.I_tuser(s[42]),.I_tdest(s[52:43]),
        .O_tdata(t2[39:0]),.O_tvalid(t2[40]),.O_tlast(t2[41]),.O_tuser(t2[42]),.O_tdest(t2[52:43]));
    xt_raw_blacklevel_tone #(.MODE(2)) n19(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(raw19[39:0]),.I_tvalid(raw19[40]),.I_tlast(raw19[41]),.I_tuser(raw19[42]),.I_tdest(raw19[52:43]),
        .O_tdata(c19[39:0]),.O_tvalid(c19[40]),.O_tlast(c19[41]),.O_tuser(c19[42]),.O_tdest(c19[52:43]));
    xt_raw_blacklevel_tone #(.MODE(2)) n20(
        .I_clk(clk),.I_rst_n(rst),.I_tdata(raw20[39:0]),.I_tvalid(raw20[40]),.I_tlast(raw20[41]),.I_tuser(raw20[42]),.I_tdest(raw20[52:43]),
        .O_tdata(c20[39:0]),.O_tvalid(c20[40]),.O_tlast(c20[41]),.O_tuser(c20[42]),.O_tdest(c20[52:43]));
    reg [52:0] qraw[0:1],q0[0:1],q1[0:1],q2[0:1],qb[0:1],q19[0:3],q20[0:3];
    integer i,cycles=0,pixels=0,changed=0;
    always @(posedge clk) begin
        cycles=cycles+1;
        if(!rst) begin
            for(i=0;i<2;i=i+1)begin qraw[i]<=0;q0[i]<=0;q1[i]<=0;q2[i]<=0;qb[i]<=0;end
            for(i=0;i<4;i=i+1)begin q19[i]<=0;q20[i]<=0;end
        end else begin
            qraw[0]<=eraw;q0[0]<=et0;q1[0]<=et1;q2[0]<=et2;qb[0]<=et0;
            qraw[1]<=qraw[0];q0[1]<=q0[0];q1[1]<=q1[0];q2[1]<=q2[0];qb[1]<=qb[0];
            q19[0]<=e19;q20[0]<=e20;
            for(i=1;i<4;i=i+1)begin q19[i]<=q19[i-1];q20[i]<=q20[i-1];end
        end
        #1;
        if(raw19!==qb[1])$fatal(1,"bypass cycle=%0d actual=%h expected=%h",cycles,raw19,qb[1]);
        if(raw20!==qraw[1])$fatal(1,"raw cycle=%0d actual=%h expected=%h",cycles,raw20,qraw[1]);
        if(t0!==q0[1] || t1!==q1[1] || t2!==q2[1])$fatal(1,"tone cycle=%0d actual=%h/%h/%h expected=%h/%h/%h",cycles,t0,t1,t2,q0[1],q1[1],q2[1]);
        if(c19!==q19[3] || c20!==q20[3])$fatal(1,"combined cycle=%0d actual=%h/%h expected=%h/%h",cycles,c19,c20,q19[3],q20[3]);
        if(raw20[40])begin pixels=pixels+4;if(raw20[39:0]!=raw19[39:0])changed=changed+1;end
    end
    integer fd,n,r;
    reg [4095:0] path;
    initial begin
        if(!$value$plusargs("vectors=%s",path))$fatal(1,"vectors argument required");
        fd=$fopen(path,"r");if(!fd)$fatal(1,"vector open failed");
        while(!$feof(fd))begin
            @(negedge clk);
            n=$fscanf(fd,"%h %h %h %h %h %h %h %h\n",r,s,eraw,et0,et1,et2,e19,e20);
            if(n!=8)$fatal(1,"malformed fixture cycle=%0d fields=%0d",cycles,n);
            rst=r;
        end
        $fclose(fd);
        repeat(6)begin @(negedge clk);s=0;eraw=0;et0=0;et1=0;et2=0;e19=0;e20=0;end
        @(negedge clk);
        if(pixels<1800000 || changed<1000)$fatal(1,"missing coverage pixels=%0d changed=%0d",pixels,changed);
        $display("PASS raw_quality cycles=%0d pixels=%0d changed_words=%0d latency_raw=2 latency_combined=4",cycles,pixels,changed);
        $finish;
    end
    initial begin #20000000;$fatal(1,"timeout");end
endmodule
