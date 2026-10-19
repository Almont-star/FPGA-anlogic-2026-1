`timescale 1ns/1ps
module tb_xt_detail_enhance_hdmi;
    localparam W=1280;
    reg clk=0,rst=0,en=0,vs=0,hs=0,de=0;
    reg [23:0] rgb=0;
    wire ovs,ohs,ode,vs2,hs2,de2;
    wire [23:0] out_rgb,out2;
    reg [23:0] line_rgb[0:W-1],q[0:3],q2[0:3];
    reg [3:0] qvs=0,qhs=0,qde=0;
    integer checks=0,changed=0,noise_before=0,noise_after=0;
    integer row,x,i,k,d,clipped,seed=32'h48271624;
    reg [23:0] e1,e2;
    always #5 clk=~clk;
    xt_detail_enhance_hdmi #(.IMG_WIDTH(W)) dut(clk,rst,en,vs,hs,de,rgb,ovs,ohs,ode,out_rgb);
    xt_detail_enhance_hdmi #(.IMG_WIDTH(W),.PROTECT_MIXER_OSD(0)) plain(clk,rst,en,vs,hs,de,rgb,vs2,hs2,de2,out2);

    function integer yvalue;
        input [23:0] p;
        begin yvalue=(p[23:16]+2*p[15:8]+p[7:0])/4; end
    endfunction
    function [23:0] reference_pixel;
        input integer col,r,active,protect;
        integer l,c,rr,lo,hi,mid,blur,diff,delta,sum,ch;
        reg [23:0] result;
        begin
            result=line_rgb[col]; delta=0;
            if(active && col>0 && col<W-1 && !(protect &&
                ((col<161 && r<160) || (col>=374 && col<576 && r>=120 && r<144)))) begin
                l=yvalue(line_rgb[col-1]); c=yvalue(line_rgb[col]); rr=yvalue(line_rgb[col+1]);
                lo=l; if(c<lo)lo=c; if(rr<lo)lo=rr;
                hi=l; if(c>hi)hi=c; if(rr>hi)hi=rr;
                mid=l+c+rr-lo-hi;
                if(hi-lo<=12) begin
                    delta=(mid-c)/2;
                    if(delta>2)delta=2; if(delta< -2)delta=-2;
                end else begin
                    blur=(l+2*c+rr+2)/4;
                    diff=c-blur;
                    if(diff>=4 || diff<=-4)delta=diff/4;
                    if(delta>4)delta=4; if(delta< -4)delta=-4;
                    if(c+delta>hi)delta=hi-c;
                    if(c+delta<lo)delta=lo-c;
                end
                for(ch=0;ch<3;ch=ch+1) begin
                    sum=line_rgb[col][8*ch+:8]+delta;
                    if(sum<0)sum=0; if(sum>255)sum=255;
                    result[8*ch+:8]=sum;
                end
            end
            reference_pixel=result;
        end
    endfunction
    task tick;
        input [23:0] expected,expected2;
        begin
            @(posedge clk);
            if(!rst) begin
                qvs=0;qhs=0;qde=0;
                for(k=0;k<4;k=k+1)begin q[k]=0;q2[k]=0;end
            end else begin
                for(k=3;k>0;k=k-1)begin q[k]=q[k-1];q2[k]=q2[k-1];end
                q[0]=de?expected:24'd0;q2[0]=de?expected2:24'd0;
                qvs={qvs[2:0],vs};qhs={qhs[2:0],hs};qde={qde[2:0],de};
            end
            #1;
            if({ovs,ohs,ode}!=={qvs[3],qhs[3],qde[3]} || {vs2,hs2,de2}!=={ovs,ohs,ode})
                $fatal(1,"sync latency mismatch check=%0d",checks);
            if(out_rgb!==q[3] || out2!==q2[3])
                $fatal(1,"pixel mismatch check=%0d row=%0d x=%0d got=%h/%h expect=%h/%h",checks,row,x,out_rgb,out2,q[3],q2[3]);
            checks=checks+1;
            @(negedge clk);
        end
    endtask
    task blank;
        input integer clocks;
        begin
            de=0;rgb=24'hff0080;
            repeat(clocks)begin hs=~hs;tick(0,0);end
            hs=0;
        end
    endtask
    task frame;
        input integer active;
        begin en=active;vs=1;blank(2);vs=0;blank(6);end
    endtask
    task send_line;
        input integer r,active;
        begin
            for(x=0;x<W;x=x+1) begin
                rgb=line_rgb[x];de=1;hs=0;
                e1=reference_pixel(x,r,active,1);e2=reference_pixel(x,r,active,0);
                if(e2!=rgb)changed=changed+1;
                tick(e1,e2);
            end
            blank(8);
        end
    endtask
    initial begin
        for(i=0;i<4;i=i+1)begin q[i]=0;q2[i]=0;end
        repeat(3)tick(0,0);rst=1;
        // Explicitly exercise every channel value with all possible corrections.
        for(i=0;i<256;i=i+1)for(d=-4;d<=4;d=d+1)begin
            clipped=i+d;if(clipped<0)clipped=0;if(clipped>255)clipped=255;
            if(dut.clip_channel(i[7:0],d[5:0])!==clipped[7:0])$fatal(1,"channel clipping failed");
        end
        // Every flat grey value is invariant, including black and white.
        frame(1);
        for(row=0;row<256;row=row+1)begin
            for(i=0;i<W;i=i+1)line_rgb[i]={3{row[7:0]}};
            send_line(row,1);
        end
        // Narrow horizontal noise is reduced, not sharpened back up.
        frame(1);row=0;
        for(i=0;i<W;i=i+1)line_rgb[i]=(i%5==2)?24'h686868:24'h646464;
        for(i=1;i<W-1;i=i+1)begin
            noise_before=noise_before+yvalue(line_rgb[i])-100;
            noise_after=noise_after+yvalue(reference_pixel(i,0,1,0))-100;
        end
        if(noise_after*2!=noise_before)$fatal(1,"noise attenuation failed");
        send_line(0,1);
        // Known soft transition: 120 is sharpened to 119, 140 to 141.
        frame(1);row=0;
        for(i=0;i<W;i=i+1)case(i%8)
            0,1,2:line_rgb[i]=24'h646464;
            3:line_rgb[i]=24'h787878;
            4:line_rgb[i]=24'ha0a0a0;
            5:line_rgb[i]=24'h8c8c8c;
            default:line_rgb[i]=24'h646464;
        endcase
        if(reference_pixel(163,0,1,0)!=24'h777777 || reference_pixel(165,0,1,0)!=24'h8d8d8d)
            $fatal(1,"soft edge sharpening failed");
        send_line(0,1);
        // Random RGB, OSD rectangles, line edges, clipping and frame boundaries.
        frame(1);
        for(row=0;row<161;row=row+1)begin
            for(i=0;i<W;i=i+1)begin
                if(i%11==0)line_rgb[i]=24'hffffff;
                else if(i%11==1)line_rgb[i]=0;
                else line_rgb[i]=$random(seed);
            end
            if(row==20)en=0; // Frame enable must not change mid-frame.
            send_line(row,1);
        end
        frame(0);send_line(0,0);en=1;send_line(1,0);
        frame(1);send_line(0,1);
        // Reset while active must clear pipeline, then a fresh frame restarts x/y.
        de=1;rgb=24'hff0000;rst=0;repeat(3)tick(0,0);
        de=0;rst=1;frame(1);send_line(0,1);
        if(changed<100)$fatal(1,"filter coverage missing");
        $display("horizontal-noise absolute error: %0d -> %0d",noise_before,noise_after);
        $display("tb_xt_detail_enhance_hdmi PASS checks=%0d changed=%0d",checks,changed);
        $finish;
    end
    initial begin #10000000;$fatal(1,"detail test timeout");end
endmodule
