`timescale 1ns/1ps
module tb_video_retention_L08;
 reg clk=0,rst=0,uart=1,accept=0,cancel=0,link_error=0;
 always #5 clk=~clk;
 reg[31:0] expect_id=0,expect_crc=32'h12345678;
 wire update,fresh,valid;wire[2:0]state;wire[1:0]identity;wire warn;
 wire[10:0]x,w;wire[9:0]y,h;wire[15:0]age;wire[31:0]fid,ms;
 wire fresh_display,fresh_stale;
    cnn_result_rx #(.UART_BIT_CYCLES(8),.FRESH_CYCLES(12000),.DISPLAY_CYCLES(60000),.AGE_TICK_CYCLES(6),.PACKET_TIMEOUT_CYCLES(200)) dut(
  .I_clk(clk),.I_rst_n(rst),.I_uart(uart),.I_result_accept(accept),.I_result_cancel(cancel),.I_link_error(link_error),
  .I_result_frame_id(expect_id),.I_result_pixel_crc(expect_crc),.O_update(update),.O_fresh(fresh),.O_display_valid(fresh_display),.O_stale(fresh_stale),.O_packet_valid(valid),
  .O_state(state),.O_identity(identity),.O_warning(warn),.O_x(x),.O_width(w),.O_y(y),.O_height(h),
  .O_age_ms(age),.O_frame_id(fid),.O_inference_ms(ms));
 reg[7:0]p[0:39];integer i,j,commits=0;reg[15:0]crc;
 always@(posedge clk)if(valid)commits=commits+1;
 function[15:0]crc16;input[15:0]c;input[7:0]b;reg[15:0]v;integer k;
 begin v=c^{b,8'b0};for(k=0;k<8;k=k+1)v=v[15]?(v<<1)^16'h1021:v<<1;crc16=v;end endfunction
 task txbyte;input[7:0]v;begin
  @(negedge clk);uart=0;repeat(8)@(negedge clk);
  for(j=0;j<8;j=j+1)begin uart=v[j];repeat(8)@(negedge clk);end
  uart=1;repeat(8)@(negedge clk);
 end endtask
 task initpkt;input[31:0]id;input[2:0]st;input[1:0]ident;input warning;begin
  for(i=0;i<40;i=i+1)p[i]=0;
  p[0]=8'hd3;p[1]=8'ha4;p[2]=4;p[3]=40;p[4]=st;p[5]=ident;p[6]=warning;p[7]=1;
  p[8]=id;p[9]=id>>8;p[10]=id>>16;p[11]=id>>24;
  if(st==1||st==2)begin p[12]=100;p[14]=200;p[16]=44;p[17]=1;p[18]=144;p[19]=1;end
  p[20]=0;p[21]=100;p[22]=0;p[23]=80;p[24]=0;p[25]=10;
  p[28]=8'hd2;p[29]=4;p[32]=8'h78;p[33]=8'h56;p[34]=8'h34;p[35]=8'h12;p[36]=1;
 end endtask
 task sendpkt;input corrupt;begin
  crc=16'hffff;for(i=2;i<38;i=i+1)crc=crc16(crc,p[i]);
  p[38]=crc>>8;p[39]=crc^(corrupt?1:0);
  for(i=0;i<40;i=i+1)txbyte(p[i]);repeat(5)@(negedge clk);
 end endtask
 task authorize;input[31:0]id;begin
  @(negedge clk);expect_id=id;accept=1;@(negedge clk);accept=0;
 end endtask
 task checkcount;input integer n;begin if(commits!=n)$fatal(1,"commit count %0d expected %0d",commits,n);end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;repeat(4)@(negedge clk);
  authorize(1);initpkt(1,1,1,0);sendpkt(0);checkcount(1);
  if(!fresh || !fresh_display || fresh_stale)$fatal(1,"fresh display");
  wait(dut.display_timer==11999);@(negedge clk);
  if(!fresh || fresh_stale)$fatal(1,"2s early transition");
  @(negedge clk);if(fresh || !fresh_display || !fresh_stale || identity!=1 || warn)$fatal(1,"2s stale transition/alarm");
  sendpkt(0);checkcount(1);authorize(1);sendpkt(0);checkcount(1);
  if(dut.display_timer<18000)$fatal(1,"duplicate refreshed clock");
  authorize(2);initpkt(3,1,2,1);sendpkt(0);checkcount(1);
  initpkt(2,1,2,1);sendpkt(1);checkcount(1);
  if(!fresh_stale || identity!=1 || dut.display_timer<24000)$fatal(1,"bad/wrong transaction changed result");
  wait(dut.display_timer==59999);@(negedge clk);
  if(!fresh_display)$fatal(1,"10s early expiry");
  @(negedge clk);if(fresh_display || fresh_stale || identity || w || h)$fatal(1,"10s clear");
  initpkt(2,1,2,1);sendpkt(0);checkcount(2);
  if(!fresh_display || !fresh || fresh_stale || identity!=2 || !warn || age>10)$fatal(1,"replacement");
  authorize(3);initpkt(3,0,0,0);sendpkt(0);checkcount(3);
  if(fresh_display || fresh_stale || identity || w || h || state!=0)$fatal(1,"no face clear");
  authorize(4);initpkt(4,1,3,1);sendpkt(0);checkcount(4);
  authorize(5);initpkt(5,3,0,0);sendpkt(0);checkcount(5);
  if(fresh_display || identity || w || h || state!=3)$fatal(1,"quality clear");
  authorize(6);initpkt(6,1,1,0);sendpkt(0);checkcount(6);
  link_error=1;@(negedge clk);link_error=0;
  if(fresh_display || identity || w || h || fresh || state!=5)$fatal(1,"link timeout clear");
  authorize(7);initpkt(7,1,2,1);sendpkt(0);checkcount(7);
  initpkt(0,6,0,0);p[7]=8'h80;
  for(i=20;i<36;i=i+1)p[i]=0;sendpkt(0);checkcount(7);
  if(fresh_display || identity || w || h || state!=6)$fatal(1,"inference event clear");
  authorize(8);initpkt(8,1,1,0);sendpkt(0);checkcount(8);
  rst=0;@(negedge clk);if(fresh_display || fresh_stale || identity || w || h)$fatal(1,"reset clear");
  $display("PASS tb_video_retention_L08 boundaries, age, replacement, duplicate/bad/wrong, no face/quality/fault/link/reset, unchanged handshake/freshness");$finish;
 end
 initial begin #3000000;$fatal(1,"watchdog");end
endmodule
