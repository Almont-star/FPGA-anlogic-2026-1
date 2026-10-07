`timescale 1ns/1ps
// Testbench: tb_xt_brightness_96; self-checking unit test for the display digital-gain block.
// Covers: 1.5x scaling, saturation at 255 (no wrap), per-channel independence, pixel packing order,
//         and the 1.00x identity case. Run with fpga/sim/run_questa.ps1 or any Verilog simulator.
module tb_xt_brightness_96;
 reg[95:0]d15=0,d10=0;
 wire[95:0]o15,o10;
 integer fails=0;

 xt_brightness_96 #(.GAIN_1E8(16'd384))u15(.I_tdata(d15),.O_tdata(o15)); // 1.50x
 xt_brightness_96 #(.GAIN_1E8(16'd256))u10(.I_tdata(d10),.O_tdata(o10)); // 1.00x identity

 function[7:0]exp15;input[7:0]v;reg[31:0]m;begin m=v*384;exp15=(m>65280)?8'd255:m[15:8];end endfunction
 function[95:0]w;input[23:0]p0,p1,p2,p3;begin w={p3,p2,p1,p0};end endfunction

 task chk;input[255:0]name;input[23:0]got;input[7:0]er,eg,eb;begin
  if((got[23:16]===er)&&(got[15:8]===eg)&&(got[7:0]===eb))$display("[PASS] %0s",name);
  else begin fails=fails+1;$display("[FAIL] %0s got R=%0d G=%0d B=%0d expect R=%0d G=%0d B=%0d",name,got[23:16],got[15:8],got[7:0],er,eg,eb);end
 end endtask

 initial begin
  #10;
  d15=w(24'h808080,24'h808080,24'h808080,24'h808080);#10;
  chk("neutral grey 128 scaled 1.5x",o15[23:0],8'd192,8'd192,8'd192);
  d15=w(24'hffffff,24'hffffff,24'hffffff,24'hffffff);#10;
  chk("white 255 saturates at 255",o15[23:0],8'd255,8'd255,8'd255);
  d15=w(24'hff0000,24'hff0000,24'hff0000,24'hff0000);#10;
  chk("pure red stays saturated red",o15[23:0],8'd255,8'd0,8'd0);
  d15=w(24'h000040,24'h000040,24'h000040,24'h000040);#10;
  chk("dark blue 0,0,64 scales to 96",o15[23:0],8'd0,8'd0,8'd96);
  d15=w(24'h000000,24'h404040,24'h808080,24'hffffff);#10;
  chk("packed pixel0 black",o15[23:0],exp15(8'd0),exp15(8'd0),exp15(8'd0));
  chk("packed pixel1 grey64",o15[47:24],exp15(8'd64),exp15(8'd64),exp15(8'd64));
  chk("packed pixel2 grey128",o15[71:48],exp15(8'd128),exp15(8'd128),exp15(8'd128));
  chk("packed pixel3 white",o15[95:72],exp15(8'd255),exp15(8'd255),exp15(8'd255));
  d10=w(24'h123456,24'h789abc,24'hdef012,24'h000000);#10;
  if(o10===d10)$display("[PASS] 1.00x gain is bit-exact identity");
  else begin fails=fails+1;$display("[FAIL] 1.00x not identity in=%h out=%h",d10,o10);end
  if(fails==0)$display("tb_xt_brightness_96 PASS");
  else $fatal(1,"tb_xt_brightness_96 FAIL: %0d checks",fails);
  $finish;
 end
endmodule
