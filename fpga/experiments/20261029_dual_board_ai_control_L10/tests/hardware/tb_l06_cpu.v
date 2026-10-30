`timescale 1ns/1ps
module tb_l06_cpu;
reg clk=0;always #10 clk=~clk;reg resetn=0;wire ev,ew;wire[8:0]ea;wire[31:0]ed,er,lr,sr;wire[31:0]progress;wire trap,fault,started;wire cs,sck,mosi;integer spi_writes=0,link_writes=0;
bface_soc #(.FIRMWARE("C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261028_dual_board_model_L07/tests/hardware/cpu_mmio.hex"),.CNN_MAX_K(16)) soc(.clk(clk),.resetn(resetn),.uart_rx(1'b1),.uart_tx(),.ddr_ready(1'b1),.ddr_error(1'b0),.line_req(),.line_write(),.line_addr(),.line_wdata(),.line_done(1'b0),.line_rdata(128'b0),.line_error(1'b0),.ext_valid(ev),.ext_write(ew),.ext_addr(ea),.ext_wdata(ed),.ext_rdata(er),.trap(trap),.progress(progress),.fault(fault),.firmware_started(started));
assign er=ea[8]?sr:lr;
l06_link link(.clk(clk),.resetn(resetn),.link_data(8'b0),.link_req(1'b0),.link_ack(),.link_return(),.select(ev&&!ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(lr),.pending(),.link_error());
l06_spi spi(.clk(clk),.resetn(resetn),.select(ev&&ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(sr),.csn(cs),.sclk(sck),.mosi(mosi),.miso(mosi));
always@(posedge clk)if(resetn)begin
 if(ev&&ew&&ea==9'h104)spi_writes<=spi_writes+1;
 if(ev&&ew&&ea==9'h018)link_writes<=link_writes+1;
 if(trap||fault)$fatal(1,"CPU fault/trap progress%h",progress);
 if(progress==32'hffffffff)$fatal(1,"CPU MMIO check failed");
 if(progress==32'h12345678)begin if(spi_writes!=1||link_writes!=1||!started)$fatal(1,"MMIO writes duplicated");$display("tb_l06_cpu PASS actual RV32 executes SPI polling/read and link control/status, no duplicate side effects");$finish;end
end
initial begin repeat(6)@(negedge clk);resetn=1;end
initial begin #2000000;$fatal(1,"CPU timeout progress%h",progress);end
endmodule
