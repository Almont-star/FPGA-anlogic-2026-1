// Simulation-only assembly of unchanged production SoC, GPIO receiver and SPI.
module l06_joint_top(input clk,resetn,uart_rx,input[7:0] link_data,input link_req,input miso,
 output uart_tx,link_ack,link_return,flash_csn,flash_sclk,flash_mosi,
 output line_req,line_write,output[25:0]line_addr,output[127:0]line_wdata,
 input line_done,input[127:0]line_rdata,output trap,fault,output[31:0]progress,
 output[31:0]pc,a0,output cnn_start,output receive_enabled);
 wire ev,ew;wire[8:0]ea;wire[31:0]ed,er,lr,sr;
 bface_soc #(.FIRMWARE("C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261028_dual_board_model_L07/tests/production_joint_L07_timeout_r2/firmware.hex"),.BRAM_WORDS(8192)) soc(
 .clk(clk),.resetn(resetn),.uart_rx(uart_rx),.uart_tx(uart_tx),.ddr_ready(1'b1),.ddr_error(1'b0),
 .line_req(line_req),.line_write(line_write),.line_addr(line_addr),.line_wdata(line_wdata),.line_done(line_done),.line_rdata(line_rdata),.line_error(1'b0),
 .ext_valid(ev),.ext_write(ew),.ext_addr(ea),.ext_wdata(ed),.ext_rdata(er),.trap(trap),.fault(fault),.progress(progress),.firmware_started());
 assign er=ea[8]?sr:lr;
 l06_link link(.clk(clk),.resetn(resetn),.link_data(link_data),.link_req(link_req),.link_ack(link_ack),.link_return(link_return),
 .select(ev&&!ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(lr),.pending(),.link_error());
 l06_spi spi(.clk(clk),.resetn(resetn),.select(ev&&ea[8]),.write(ew),.addr(ea[7:0]),.wdata(ed),.rdata(sr),.csn(flash_csn),.sclk(flash_sclk),.mosi(flash_mosi),.miso(miso));
 assign pc=soc.cpu.reg_pc;
 assign a0=soc.cpu.cpuregs[10];
 assign cnn_start=soc.accel_we&&soc.addr[7:2]==1&&soc.wdata==1;
 assign receive_enabled=link.receive_enabled;
endmodule
