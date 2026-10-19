`timescale 1ns/1ps
module tb_brightness_hud;
    reg clk=0, rst=0, vs=0, de=0;
    always #5 clk=~clk;
    wire [23:0] rgb2,rgb3;
    wire vs2,hs2,de2,vs3,hs3,de3;
    reg [159:0] camera=0;
    wire [79:0] cfg={16'hee4b,1'b1,1'b1,1'b1,4'd0,4'd5,16'h3221,
                     8'h00,8'h00,1'b1,4'd0,16'd59};
    sc520_hud #(.DIAGNOSTIC(0),.DETAILS(1),.PROFILE(2)) f2
      (clk,rst,vs,1'b0,de,24'h345678,cfg,camera,1'b1,vs2,hs2,de2,rgb2);
    sc520_hud #(.DIAGNOSTIC(0),.DETAILS(1),.PROFILE(3)) f3
      (clk,rst,vs,1'b0,de,24'h345678,cfg,camera,1'b1,vs3,hs3,de3,rgb3);
    integer x,y,checks=0;
    initial begin
        camera[159:128]=32'h12345678;
        camera[127:112]=1600; camera[111:102]=720;
        camera[97:78]=230400; camera[77:68]=720;camera[23]=1;
        camera[63:54]=10'h051;camera[53:44]=10'h060;
        camera[43:34]=10'h060;camera[33:24]=10'h056;
        repeat(4) @(negedge clk);rst=1;vs=1;
        repeat(4) @(negedge clk);vs=0;
        for(y=0;y<720;y=y+1)begin
            for(x=0;x<1280;x=x+1)begin
                @(negedge clk);de=1;
                @(posedge clk);#1;
                if({vs2,hs2,de2,vs3,hs3,de3}!==6'b001001)$fatal(1,"HUD sync");
                if(y<176 || y>=296 || x<16 || x>=656)
                    if(rgb2!==24'h345678 || rgb3!==24'h345678)$fatal(1,"outside panel");
                if(y==176 && x==16+6*16)
                    if(f2.character!=="F" || f3.character!=="F")$fatal(1,"full identity");
                if(y==176 && x==16+7*16)
                    if(f2.character!=="2" || f3.character!=="3")$fatal(1,"profile identity");
                if(y==256 && x==16+5*16)
                    if(f2.character!=="5" || f3.character!=="5")$fatal(1,"RAW statistic");
                if(y==256 && x==16+6*16)
                    if(f2.character!=="1" || f3.character!=="1")$fatal(1,"RAW statistic");
                checks=checks+1;
            end
            @(negedge clk);de=0;repeat(10)@(negedge clk);
        end
        $display("tb_brightness_hud PASS profiles=F2,F3 rawStats=051 native720p checks=%0d",checks);
        $finish;
    end
    initial begin #20000000;$fatal(1,"timeout");end
endmodule
