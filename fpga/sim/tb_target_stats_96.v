`timescale 1ns/1ps
module tb_target_stats_96;
 reg clk=0,rst_n=0,user=0,last=0,valid=0;reg[3:0]mask=0;wire done,hit;wire[19:0]count;wire[11:0]minx,maxx,miny,maxy;integer x,y;always#5 clk=~clk;
 target_stats_96 #(.IMG_WIDTH(8),.IMG_HEIGHT(4),.MIN_RED_PIXELS(4),.MIN_BOX_SIZE(2))dut(.I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_tlast(last),.I_tvalid(valid),.I_mask(mask),.O_frame_done(done),.O_target_valid(hit),.O_pixel_count(count),.O_min_x(minx),.O_max_x(maxx),.O_min_y(miny),.O_max_y(maxy));
 reg seen_done=0;
 always@(posedge clk) if(done) seen_done<=1'b1;
 initial begin repeat(2)@(posedge clk);rst_n=1;for(y=0;y<4;y=y+1)for(x=0;x<2;x=x+1)begin @(negedge clk);valid=1;user=(x==0&&y==0);last=(x==1);mask=((y==1||y==2)&&(x==0))?4'hf:0;end @(negedge clk);valid=0;repeat(2)@(posedge clk);if(!seen_done||!hit||count!=8||minx!=0||maxx!=3||miny!=1||maxy!=2)$fatal(1,"statistics mismatch");$display("tb_target_stats_96 PASS");$finish;end
endmodule
