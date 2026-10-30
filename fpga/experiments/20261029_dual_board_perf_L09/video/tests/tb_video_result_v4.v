`timescale 1ns/1ps
module tb_video_result_v4;
 reg clk=0,rst=0,uart=1,accept=0,cancel=0,link_error=0;
 always #5 clk=~clk;
 reg[31:0] expect_id=0,expect_crc=32'h12345678;
 wire update,fresh,valid;wire[2:0]state;wire[1:0]identity;wire warn;
 wire[10:0]x,w;wire[9:0]y,h;wire[15:0]age;wire[31:0]fid,ms;
 wire fresh_display,fresh_stale;
    cnn_result_rx #(.UART_BIT_CYCLES(8),.FRESH_CYCLES(6000),.AGE_TICK_CYCLES(10),.PACKET_TIMEOUT_CYCLES(200)) dut(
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
  initpkt(1,1,1,0);sendpkt(0);checkcount(0);
  authorize(1);sendpkt(1);checkcount(0);sendpkt(0);checkcount(1);
  if(!fresh||state!=1||identity!=1||warn||x!=100||y!=200||w!=300||h!=400||ms!=1234||fid!=1)$fatal(1,"registered decode");
  sendpkt(0);checkcount(1);authorize(1);sendpkt(0);checkcount(1);
  authorize(2);initpkt(3,1,2,1);sendpkt(0);checkcount(1);
  initpkt(2,1,2,1);p[32]=0;sendpkt(0);checkcount(1);
  initpkt(2,1,2,0);sendpkt(0);checkcount(1);
  initpkt(2,1,2,1);p[12]=255;p[13]=255;sendpkt(0);checkcount(1);
  initpkt(2,1,2,1);p[2]=3;sendpkt(0);checkcount(1);
  initpkt(2,1,3,1);sendpkt(0);checkcount(2);
  if(state!=1||identity!=3||!warn)$fatal(1,"warning identity3");
  authorize(3);initpkt(3,2,0,1);sendpkt(0);checkcount(3);
  if(state!=2||identity!=0||!warn)$fatal(1,"unknown decode");
  authorize(4);initpkt(4,0,0,0);p[12]=1;sendpkt(0);checkcount(3);
  initpkt(4,0,0,0);sendpkt(0);checkcount(4);
  if(state!=0||x||y||w||h||!fresh)$fatal(1,"no face decode");
  authorize(5);initpkt(5,3,0,0);sendpkt(0);checkcount(5);if(state!=3)$fatal(1,"quality");
  authorize(6);initpkt(6,4,0,0);sendpkt(0);checkcount(6);if(state!=4)$fatal(1,"model error");
  authorize(7);@(negedge clk);cancel=1;@(negedge clk);cancel=0;
  initpkt(7,1,1,0);sendpkt(0);checkcount(6);
  authorize(7);sendpkt(0);checkcount(7);repeat(6100)@(negedge clk);
  if(fresh||age<600)$fatal(1,"expiry age=%0d",age);
  @(negedge clk);link_error=1;@(negedge clk);link_error=0;repeat(2)@(negedge clk);
  if(state!=5||fresh)$fatal(1,"link status");
  // Partial packet and UART gap must not splice into a later valid result.
  authorize(8);initpkt(8,6,0,0);txbyte(p[0]);txbyte(p[1]);txbyte(p[2]);repeat(250)@(negedge clk);
  sendpkt(0);checkcount(8);if(state!=6)$fatal(1,"gap resync");
  // Full unsigned Q15 separation range: -32767 to +32767 is 65534.
  authorize(9);initpkt(9,1,1,0);p[24]=8'hff;p[25]=8'hff;sendpkt(0);checkcount(8);
  p[24]=8'hfe;sendpkt(0);checkcount(9);
  authorize(10);initpkt(10,1,1,0);p[21]=8'h80;sendpkt(0);checkcount(9);
  // Unsolicited zero-payload fault events never complete an image, even
  // when an authorized snapshot is waiting. CRC-correct bad events reject.
  initpkt(0,4,0,0);for(i=8;i<36;i=i+1)p[i]=0;p[7]=8'h80;
  p[8]=1;sendpkt(0);checkcount(9);if(state!=1)$fatal(1,"fault frame id accepted");p[8]=0;
  p[32]=1;sendpkt(0);checkcount(9);if(state!=1)$fatal(1,"fault CRC metadata accepted");p[32]=0;
  p[20]=1;sendpkt(0);checkcount(9);if(state!=1)$fatal(1,"fault score accepted");p[20]=0;
  p[28]=1;sendpkt(0);checkcount(9);if(state!=1)$fatal(1,"fault duration accepted");p[28]=0;
  p[4]=0;sendpkt(0);checkcount(9);if(state!=1)$fatal(1,"illegal event state");p[4]=4;
  sendpkt(1);checkcount(9);if(state!=1)$fatal(1,"bad fault CRC accepted");
  sendpkt(0);checkcount(9);
  if(state!=4||!fresh||identity||warn||x||y||w||h||fid!=9)$fatal(1,"model event");
  @(negedge clk);link_error=1;@(negedge clk);link_error=0;repeat(2)@(negedge clk);
  if(state!=4||!fresh)$fatal(1,"generic timeout hid model fault");
  p[4]=6;sendpkt(0);checkcount(9);if(state!=6||!fresh)$fatal(1,"accelerator event");
  initpkt(10,1,1,0);sendpkt(0);checkcount(10);if(state!=1||fid!=10)$fatal(1,"fault consumed authorization");
  $display("PASS tb_video_result_v4 commits=%0d",commits);$finish;
 end
 initial begin #20000000;$fatal(1,"timeout");end
endmodule
