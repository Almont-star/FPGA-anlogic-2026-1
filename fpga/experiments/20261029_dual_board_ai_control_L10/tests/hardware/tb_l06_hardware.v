`timescale 1ns/1ps
module tb_l06_hardware;
reg clk=0;always #10 clk=~clk;reg resetn=0;
reg [7:0] data=0;reg req=0,sel=0,wr=0;reg [7:0] addr=0;reg [31:0] wd=0;
wire ack,ret;wire [31:0] rd;wire pending,err;
l06_link #(.UART_DIVISOR(4)) dut(.clk(clk),.resetn(resetn),.link_data(data),.link_req(req),.link_ack(ack),.link_return(ret),.select(sel),.write(wr),.addr(addr),.wdata(wd),.rdata(rd),.pending(pending),.link_error(err));
reg ssel=0,swr=0;reg [7:0] sa=0;reg [31:0] swd=0;wire [31:0] srd;wire cs,sck,mosi;
l06_spi spi(.clk(clk),.resetn(resetn),.select(ssel),.write(swr),.addr(sa),.wdata(swd),.rdata(srd),.csn(cs),.sclk(sck),.mosi(mosi),.miso(mosi));
reg [7:0] bytes[0:43745];integer i,t,edges;reg [7:0] got;
task putreg;input[7:0]a;input[31:0]v;begin @(negedge clk);sel=1;wr=1;addr=a;wd=v;@(negedge clk);sel=0;wr=0;end endtask
task getreg;input[7:0]a;input[31:0]v;begin @(negedge clk);addr=a;repeat(3)@(negedge clk);if(rd!==v)$fatal(1,"MMIO addr%h wanted%h got%h",a,v,rd);end endtask
task putspi;input[7:0]a;input[31:0]v;begin @(negedge clk);ssel=1;swr=1;sa=a;swd=v;@(negedge clk);ssel=0;swr=0;end endtask
task sendbyte;input[7:0]b;begin
 @(negedge clk);data=b;repeat(4)@(negedge clk);req=1;t=0;
 while(!ack&&t<100)begin @(negedge clk);t=t+1;end
 if(!ack)$fatal(1,"GPIO ACK high timeout byte%d",i);req=0;t=0;
 while(ack&&t<100)begin @(negedge clk);t=t+1;end
 if(ack)$fatal(1,"GPIO ACK low timeout");repeat(5)@(negedge clk);
end endtask
always@(posedge sck)edges=edges+1;
initial begin
 edges=0;repeat(5)@(negedge clk);resetn=1;repeat(25)@(negedge clk);
 // No model ready: input request cannot get acknowledged.
 req=1;repeat(30)@(negedge clk);if(ack)$fatal(1,"disabled RX accepted byte");req=0;
 putreg(24,1);repeat(15)@(negedge clk);
 $readmemh("C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261028_dual_board_model_L07/tests/hardware/bad.hex",bytes);for(i=0;i<43746;i=i+1)sendbyte(bytes[i]);repeat(8)@(negedge clk);
 if(pending||!err)$fatal(1,"corrupt frame published or error missing");getreg(12,32'h10000);
 putreg(24,2);$readmemh("C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261028_dual_board_model_L07/tests/hardware/good.hex",bytes);for(i=0;i<43746;i=i+1)sendbyte(bytes[i]);repeat(8)@(negedge clk);
 if(!pending||err)$fatal(1,"good frame missing/sticky error");getreg(4,11);getreg(8,32'h73d3fd71);getreg(12,32'h10001);
 putreg(16,0);getreg(20,11);putreg(16,1);getreg(20,18);putreg(16,43199);getreg(20,68);
 // Freeze includes physical byte acceptance, not merely a firmware flag.
 req=1;data=8'hd9;repeat(40)@(negedge clk);if(ack)$fatal(1,"locked frame ACKed next byte");getreg(4,11);req=0;
 putreg(16,43200);if(!err)$fatal(1,"illegal buffer offset not flagged");putreg(24,3);
 // SPI byte mode0, full duplex, software-controlled CS.
 if(!cs||sck)$fatal(1,"SPI reset state");putspi(0,0);putspi(4,8'ha5);
 t=0;sa=8;#1;while(srd[0]&&t<100)begin @(negedge clk);t=t+1;end
 if(t!=79&&t!=80)$fatal(1,"SPI duration %d",t);sa=4;#1;if(srd!==32'ha5||edges!=8||cs||sck)$fatal(1,"SPI loopback/edges/CS");
 putspi(0,1);if(!cs)$fatal(1,"SPI CS release");
 @(negedge clk);resetn=0;repeat(4)@(negedge clk);resetn=1;repeat(5)@(negedge clk);if(pending||err||ack||!cs)$fatal(1,"cold reset");
 $display("tb_l06_hardware PASS full160x90 CRC bad+recovery locked MMIO SPI reset");$finish;
end
initial begin #100000000;$fatal(1,"global timeout");end
endmodule
