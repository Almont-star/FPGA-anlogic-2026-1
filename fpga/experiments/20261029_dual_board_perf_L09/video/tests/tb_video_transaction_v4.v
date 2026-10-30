`timescale 1ns/1ps
module tb_video_transaction_v4;
 reg clk=0,peer=0,rst=0,ready=0,uart=1;always#5 clk=~clk;always#6.01 peer=~peer;
 reg[31:0]id=21;wire release_frame;wire[15:0]addr;wire[7:0]wiredata;
 wire req,ack,busy,good,error,accept,cancel,packet_valid;wire[31:0]good_count,retries,expected_id,expected_crc,result_id;
 wire[31:0]perf_id,cap_c,tx_c,wait_c,interval_c;wire[2:0]perf_flags;
 wire[7:0]read_data=addr[7:0]^8'h6d;
 image_frame_tx #(.WIDTH(4),.HEIGHT(1),.BLOCK_BYTES(8),.UART_BIT_CYCLES(8),.BYTE_TIMEOUT_CYCLES(500),
 .RESPONSE_TIMEOUT_CYCLES(10000),.RETRY_CYCLES(100)) tx(
 .I_clk(clk),.I_rst_n(rst),.I_frame_ready(ready),.I_frame_id(id),.O_release(release_frame),.O_read_addr(addr),.I_read_data(read_data),
 .O_link_data(wiredata),.O_link_req(req),.I_link_ack(ack),.I_link_return(uart),.O_busy(busy),.O_good_pulse(good),.O_error_pulse(error),
 .O_good_count(good_count),.O_retry_count(retries),.O_result_frame_id(expected_id),.O_result_accept(accept),.O_result_cancel(cancel),
 .O_result_pixel_crc(expected_crc),.I_result_valid(packet_valid),.I_result_frame_id(result_id),.O_perf_frame_id(perf_id),.O_capture_cycles(cap_c),.O_tx_cycles(tx_c),.O_wait_cycles(wait_c),.O_interval_cycles(interval_c),.O_perf_flags(perf_flags));
 cnn_result_rx #(.UART_BIT_CYCLES(8),.PACKET_TIMEOUT_CYCLES(200)) result_rx(
 .I_clk(clk),.I_rst_n(rst),.I_uart(uart),.I_result_accept(accept),.I_result_cancel(cancel),.I_link_error(error),
 .I_result_frame_id(expected_id),.I_result_pixel_crc(expected_crc),.O_packet_valid(packet_valid),.O_frame_id(result_id));
 wire[7:0]rxdata;wire rxvalid,rxfault;wire[31:0]peer_id,peer_crc;wire[15:0]peer_count,peer_bad;
 gpio_byte_rx #(.TIMEOUT_CYCLES(500)) bytes(.I_clk(peer),.I_rst_n(rst),.I_link_data(wiredata),.I_link_req(req),
 .O_link_ack(ack),.O_data(rxdata),.O_valid(rxvalid),.I_ready(1'b1),.O_fault(rxfault));
 image_frame_rx #(.WIDTH(4),.HEIGHT(1),.BLOCK_BYTES(8),.GAP_TIMEOUT_CYCLES(1000)) image(
 .I_clk(peer),.I_rst_n(rst),.I_data(rxdata),.I_valid(rxvalid),.I_fault(rxfault),.I_read_addr(4'b0),
 .O_frame_id(peer_id),.O_pixel_crc(peer_crc),.O_good_count(peer_count),.O_bad_count(peer_bad));
 integer released=0;always@(negedge clk)if(release_frame)begin ready=0;released=released+1;end
 reg[7:0]p[0:39];reg[15:0]crc;integer i,j;reg[31:0]saved_crc;
 function[15:0]crc16;input[15:0]c;input[7:0]b;reg[15:0]v;integer k;
 begin v=c^{b,8'b0};for(k=0;k<8;k=k+1)v=v[15]?(v<<1)^16'h1021:v<<1;crc16=v;end endfunction
 task txbyte;input[7:0]v;begin @(negedge clk);uart=0;repeat(8)@(negedge clk);
 for(j=0;j<8;j=j+1)begin uart=v[j];repeat(8)@(negedge clk);end uart=1;repeat(8)@(negedge clk);end endtask
 task ack_packet;input[31:0]fid;begin
  for(i=0;i<16;i=i+1)p[i]=0;p[0]=8'hd3;p[1]=8'h91;p[2]=2;p[3]=7;
  p[4]=fid;p[5]=fid>>8;p[6]=fid>>16;p[7]=fid>>24;p[8]=12;p[10]=1;
  crc=16'hffff;for(i=2;i<14;i=i+1)crc=crc16(crc,p[i]);p[14]=crc>>8;p[15]=crc;
  for(i=0;i<16;i=i+1)txbyte(p[i]);repeat(8)@(negedge clk);
 end endtask
 task result_packet;input[31:0]fid;input[31:0]pixcrc;begin
  for(i=0;i<40;i=i+1)p[i]=0;p[0]=8'hd3;p[1]=8'ha4;p[2]=4;p[3]=40;p[7]=1;
  p[8]=fid;p[9]=fid>>8;p[10]=fid>>16;p[11]=fid>>24;
  // A legitimate signed score can contain the ACK magic; it is result payload.
  p[22]=8'hd3;p[23]=8'h91;
  p[32]=pixcrc;p[33]=pixcrc>>8;p[34]=pixcrc>>16;p[35]=pixcrc>>24;p[36]=1;
  crc=16'hffff;for(i=2;i<38;i=i+1)crc=crc16(crc,p[i]);p[38]=crc>>8;p[39]=crc;
  for(i=0;i<40;i=i+1)txbyte(p[i]);repeat(10)@(negedge clk);
 end endtask
 initial begin
  repeat(4)@(negedge clk);rst=1;repeat(25)@(negedge clk);ready=1;
  wait(peer_count==1);wait(tx.state==10);saved_crc=peer_crc;
  if(peer_id!=21||peer_bad||expected_crc!==peer_crc)$fatal(1,"transport CRC/readback");
  for(i=0;i<12;i=i+1)begin
   if(image.published_bank?image.memory1[i] !== (i^8'h6d):image.memory0[i] !== (i^8'h6d))$fatal(1,"pixel %0d",i);
  end
  ack_packet(21);repeat(100)@(negedge clk);
  if(released||good_count||!tx.ack_seen)$fatal(1,"ACK released before result");
  result_packet(20,saved_crc);if(released||good_count)$fatal(1,"late frame accepted");
  result_packet(21,saved_crc);if(released!=1||good_count!=1)$fatal(1,"pair did not release");
  if(perf_id!=21 || perf_flags!=1 || cap_c<20 || tx_c==0 || wait_c<6400 || interval_c!=0)$fatal(1,"first complete video profile");
  repeat(25)@(negedge clk);id=22;ready=1;wait(peer_count==2);wait(tx.state==10);
  // No ACK: retain identical source ID/pixels while retrying the complete frame.
  wait(retries==1);if(released!=1||!ready)$fatal(1,"early release on retry");
  wait(peer_count==3);wait(tx.state==10);
  if(peer_id!=22||peer_crc!==saved_crc||peer_bad)$fatal(1,"retry snapshot mutated");
  ack_packet(22);result_packet(22,saved_crc);if(released!=2||good_count!=2)$fatal(1,"retry pair");
  if(perf_id!=22 || perf_flags!=7 || tx_c==0 || wait_c<10000 || interval_c==0)$fatal(1,"retry/interval profile");
  repeat(25)@(negedge clk);id=23;ready=1;wait(peer_count==4);
  wait(released==3);if(good_count!=2||retries!=4)$fatal(1,"finite retry exhaustion good=%0d retries=%0d",good_count,retries);
  repeat(25)@(negedge clk);result_packet(23,saved_crc);if(good_count!=2)$fatal(1,"cancelled result accepted");
  if(perf_id!=22)$fatal(1,"timeout/cancel replaced completed profile");
  $display("PASS tb_video_transaction_v4 ACK+result gating, immutable retry, late result, bounded exhaustion");$finish;
 end
 initial begin#3000000;$fatal(1,"timeout state=%d peer=%d released=%d",tx.state,peer_count,released);end
endmodule
