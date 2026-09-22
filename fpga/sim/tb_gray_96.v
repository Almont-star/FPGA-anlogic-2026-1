`timescale 1ns/1ps
module tb_gray_96;
 reg[95:0]in_data;wire[95:0]out_data;gray_96 dut(.I_tdata(in_data),.O_tdata(out_data));
 initial begin in_data={24'hff0000,24'h00ff00,24'h0000ff,24'hffffff};#1;
  if(out_data[95:72][23:16]!==out_data[95:72][15:8]||out_data[71:48][23:16]!==out_data[71:48][7:0])$fatal(1,"gray lane mismatch");
  $display("tb_gray_96 PASS");$finish;end
endmodule
