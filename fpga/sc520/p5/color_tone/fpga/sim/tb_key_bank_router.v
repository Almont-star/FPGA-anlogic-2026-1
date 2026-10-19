`timescale 1ns/1ps
module tb_key_bank_router;
 reg clk=0,rst=0,bank=1;reg[3:0]press=0;wire[3:0]display_press,alternate;
 integer b,k;
 always#5 clk=~clk;
 key_bank_router dut(.I_clk(clk),.I_rst_n(rst),.I_display_bank(bank),.I_key_press(press),.O_display_press(display_press),.O_alternate_press(alternate));
 initial begin
  repeat(2)@(negedge clk);rst=1;
  for(b=0;b<2;b=b+1)for(k=0;k<16;k=k+1)begin
   @(negedge clk);bank=b;press=k;
   @(posedge clk);#1;
   if(display_press!==(b?k:0)||alternate!==(b?0:k)||(display_press&alternate))$fatal(1,"bank routing wrong");
  end
  @(negedge clk);press=0;bank=0;
  @(posedge clk);#1;if(display_press||alternate)$fatal(1,"switching bank generated a key event");
  $display("tb_key_bank_router PASS");$finish;
 end
endmodule
