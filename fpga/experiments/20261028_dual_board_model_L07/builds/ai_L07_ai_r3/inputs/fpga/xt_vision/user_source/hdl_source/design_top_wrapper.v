// L06 AI board: autonomous hardware CNN, GPIO snapshot and persistent model SPI.
module design_top_wrapper #(
 parameter FIRMWARE="C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261028_dual_board_model_L07/builds/ai_L07_ai_r3/inputs/build/core/firmware.hex", parameter BRAM_WORDS=8192
)(
 input I_sys_clk,input I_rst_n,input I_uart_rx,output O_uart_tx,
 output [3:0] O_led,
 input [7:0] I_link_data,input I_link_req,output O_link_ack,output O_link_return,
 output O_flash_csn,output O_flash_clk,output O_flash_d0,input I_flash_d1,output O_flash_d2,output O_flash_d3,
 output [12:0] ddr_addr,output [1:0] ddr_ba,output ddr_cke,ddr_odt,ddr_cs_n,ddr_ras_n,ddr_cas_n,ddr_we_n,
 output ddr_ck_p,ddr_ck_n,inout [1:0] ddr_dm,inout [15:0] ddr_dq,inout [1:0] ddr_dqs_p,ddr_dqs_n
);
 // Hold user logic reset for about 10.5ms at configuration AND button release.
 // A button-only reset cannot guarantee deterministic initial soft-CPU boot.
 reg [19:0] startup=0;
 always @(posedge I_sys_clk or negedge I_rst_n)
  if(!I_rst_n)startup<=0;else if(!startup[19])startup<=startup+1'b1;
 wire board_resetn=I_rst_n&startup[19];
 (* async_reg="true" *) reg [1:0] reset_pipe;
 always @(posedge I_sys_clk or negedge board_resetn)if(!board_resetn)reset_pipe<=0;else reset_pipe<={reset_pipe[0],1'b1};
 wire resetn=reset_pipe[1];wire dclk,calib;
 // The copied DDR IP is generated for 100MHz ref_clk, NOT the board's 50MHz.
 // Use the vendor-generated 50->100MHz PLL unchanged; do not lie via FIN/SDC.
 wire ref100,ref_lock;wire ref_resetn=board_resetn&ref_lock;
 PLL u_ref_pll(.refclk(I_sys_clk),.reset(~board_resetn),.clk0_out(ref100),
  .clk1_out(),.clk4_out(),.clk5_out(),.lock(ref_lock));
 (* async_reg="true" *) reg [1:0] ref_reset_pipe;
 always @(posedge ref100 or negedge ref_resetn)if(!ref_resetn)ref_reset_pipe<=0;else ref_reset_pipe<={ref_reset_pipe[0],1'b1};
 (* async_reg="true" *) reg [1:0] calib_pipe;
 always @(posedge I_sys_clk)if(!resetn)calib_pipe<=0;else calib_pipe<={calib_pipe[0],calib};
 wire [24:0] awaddr,araddr;wire awvalid,awready,wvalid,wready,arvalid,arready,rvalid,rready,wlast;
 wire [127:0] wdata,rdata;wire [15:0] wmask;
 wire req,wr,done,line_error,trap,fault,firmware_started;wire [25:0] addr;wire [127:0] data,result;wire [31:0] progress;
 wire ext_valid,ext_write;wire [8:0] ext_addr;wire [31:0] ext_wdata,ext_rdata,link_rdata,spi_rdata;
 wire link_pending,link_error;
 assign ext_rdata=ext_addr[8]?spi_rdata:link_rdata;
 l06_link link(.clk(I_sys_clk),.resetn(resetn),.link_data(I_link_data),.link_req(I_link_req),
  .link_ack(O_link_ack),.link_return(O_link_return),.select(ext_valid&&!ext_addr[8]),
  .write(ext_write),.addr(ext_addr[7:0]),.wdata(ext_wdata),.rdata(link_rdata),.pending(link_pending),.link_error(link_error));
 l06_spi spi(.clk(I_sys_clk),.resetn(resetn),.select(ext_valid&&ext_addr[8]),.write(ext_write),
  .addr(ext_addr[7:0]),.wdata(ext_wdata),.rdata(spi_rdata),.csn(O_flash_csn),.sclk(O_flash_clk),.mosi(O_flash_d0),.miso(I_flash_d1));
 assign O_flash_d2=1'b1;assign O_flash_d3=1'b1;
 bface_soc #(.FIRMWARE(FIRMWARE),.UART_DIV(54),.BRAM_WORDS(BRAM_WORDS)) soc(
  .ext_valid(ext_valid),.ext_write(ext_write),.ext_addr(ext_addr),.ext_wdata(ext_wdata),.ext_rdata(ext_rdata),
  .clk(I_sys_clk),.resetn(resetn),.uart_rx(I_uart_rx),.uart_tx(O_uart_tx),.ddr_ready(calib_pipe[1]),.ddr_error(1'b0),
  .line_req(req),.line_write(wr),.line_addr(addr),.line_wdata(data),.line_done(done),.line_rdata(result),.line_error(line_error),.trap(trap),.progress(progress),.fault(fault),.firmware_started(firmware_started));
 // Bridge owns crst/drst asynchronous-assert, local synchronous-release chains.
 // Feed the raw button reset, NOT the CPU-domain release signal into DDR reset.
 bf_ddr_bridge bridge(.cclk(I_sys_clk),.dclk(dclk),.resetn(board_resetn),.req(req),.wr(wr),.addr(addr),.wdata(data),.done(done),.rdata(result),.error(line_error),.calib(calib),
  .awaddr(awaddr),.awvalid(awvalid),.awready(awready),.dwdata(wdata),.wmask(wmask),.wvalid(wvalid),.wready(wready),.wlast(wlast),
  .araddr(araddr),.arvalid(arvalid),.arready(arready),.drdata(rdata),.drvalid(rvalid),.rready(rready));
 ddr2 u_ddr(.ref_clk(ref100),.sys_rst_n(ref_reset_pipe[1]),.apb_pclk(I_sys_clk),.apb_prst_n(resetn),.apb_psel(1'b0),.apb_penable(1'b0),.apb_pwrite(1'b0),.apb_paddr(16'b0),.apb_pwdata(32'b0),.dhi_clk(dclk),.ddrphy_rdy(calib),
  .paxi_awaddr(awaddr),.paxi_awvalid(awvalid),.paxi_awready(awready),.paxi_wdata(wdata),.paxi_wstrb(wmask),.paxi_wvalid(wvalid),.paxi_wlast(wlast),.paxi_wready(wready),
  .paxi_araddr(araddr),.paxi_arvalid(arvalid),.paxi_arready(arready),.paxi_rdata(rdata),.paxi_rvalid(rvalid),.paxi_rready(rready),
  .ddr_addr(ddr_addr),.ddr_ba(ddr_ba),.ddr_cke(ddr_cke),.ddr_odt(ddr_odt),.ddr_cs_n(ddr_cs_n),.ddr_ras_n(ddr_ras_n),.ddr_cas_n(ddr_cas_n),.ddr_we_n(ddr_we_n),
  .ddr_ck_p(ddr_ck_p),.ddr_ck_n(ddr_ck_n),.ddr_dm(ddr_dm),.ddr_dq(ddr_dq),.ddr_dqs_p(ddr_dqs_p),.ddr_dqs_n(ddr_dqs_n));
 // HDL2604 manual printed page 20: these four LEDs are active-HIGH.
 // Diagnostic only; no alarm peripheral is driven. Confirm the B revision.
 reg [25:0] heartbeat;always @(posedge I_sys_clk)if(!resetn)heartbeat<=0;else heartbeat<=heartbeat+1'b1;
 // LED3 now latches main entry, rather than remaining dark until RUN.
 assign O_led={fault|link_error,firmware_started,calib_pipe[1],heartbeat[25]};
endmodule
