module bface_soc #(parameter FIRMWARE="build/core/firmware.hex",parameter UART_DIV=54,
 parameter CNN_MAX_K=2048,parameter BRAM_WORDS=6144)(
 input clk,input resetn,input uart_rx,output uart_tx,
 input ddr_ready,input ddr_error,
 output line_req,output line_write,output [25:0] line_addr,output [127:0] line_wdata,
 input line_done,input [127:0] line_rdata,input line_error,
 output ext_valid,output ext_write,output [8:0] ext_addr,output [31:0] ext_wdata,input [31:0] ext_rdata,
 output trap,output reg [31:0] progress,output fault,output reg firmware_started
);
 reg local_ready,local_hold;reg address_fault;
 wire valid,instr;wire [31:0] addr,wdata;wire [3:0] wstrb;wire ready;wire [31:0] rdata;
 // The unpipelined 33x33 fast multiplier failed the real 20ns routed clock.
 // Use the upstream iterative RV32M multiplier for control/postprocessing.
 // CNN MACs remain in the independent 16-lane accelerator, not in this CPU.
 picorv32 #(.ENABLE_MUL(1),.ENABLE_FAST_MUL(0),.ENABLE_DIV(1),.BARREL_SHIFTER(1),.PROGADDR_RESET(0),.STACKADDR(BRAM_WORDS*4)) cpu(
  .clk(clk),.resetn(resetn),.trap(trap),.mem_valid(valid),.mem_instr(instr),.mem_ready(ready),.mem_addr(addr),.mem_wdata(wdata),.mem_wstrb(wstrb),.mem_rdata(rdata),
  .pcpi_wr(1'b0),.pcpi_rd(32'b0),.pcpi_wait(1'b0),.pcpi_ready(1'b0),.irq(32'b0)
 );
 // r16: 24KiB total, firmware/BSS below 16KiB, same 8KiB reserved stack.
 localparam BRAM_ADDR_WIDTH=$clog2(BRAM_WORDS);
 reg [31:0] bram[0:BRAM_WORDS-1];integer i;
 initial begin for(i=0;i<BRAM_WORDS;i=i+1)bram[i]=0;$readmemh(FIRMWARE,bram);end
 wire cache_valid=valid&&addr[31:26]==6'b000100;
 wire cache_ready,cache_fault;wire [31:0] cache_rdata;
 wire cache_req,cache_write,cache_done,cache_error;wire [25:0] cache_addr;wire [127:0] cache_data,cache_result;
 reg maint_req,maint_finished;wire maint_busy,maint_done;
 wire accel_busy,accel_fault,arbiter_fault;wire [31:0] accel_rdata;
 wire accel_req,accel_write,accel_done,accel_error;wire [25:0] accel_addr;wire [127:0] accel_data,accel_result;
 wire accel_select=addr[31:8]==24'h200001;
 wire ext_select=addr[31:9]==23'h100001;
 assign ext_valid=resetn&&valid&&!cache_valid&&!local_hold&&ext_select;
 assign ext_write=|wstrb;
 assign ext_addr=addr[8:0];
 assign ext_wdata=wdata;
 wire accel_we=resetn&&valid&&!local_hold&&accel_select&&(&wstrb);
 bf_cnn_accel #(.MAX_K(CNN_MAX_K)) accel(.clk(clk),.resetn(resetn),.csr_we(accel_we),.csr_word(addr[7:2]),.csr_wdata(wdata),
  .csr_rdata(accel_rdata),.busy(accel_busy),.fault(accel_fault),.line_req(accel_req),.line_write(accel_write),
  .line_addr(accel_addr),.line_data(accel_data),.line_done(accel_done),.line_result(accel_result),.line_error(accel_error));
 bf_line_arbiter arbiter(.clk(clk),.resetn(resetn),
  .c_req(cache_req),.c_write(cache_write),.c_addr(cache_addr),.c_data(cache_data),.c_done(cache_done),.c_result(cache_result),.c_error(cache_error),
  .a_req(accel_req),.a_write(accel_write),.a_addr(accel_addr),.a_data(accel_data),.a_done(accel_done),.a_result(accel_result),.a_error(accel_error),
  .req(line_req),.wr(line_write),.addr(line_addr),.data(line_wdata),.done(line_done),.result(line_rdata),.error(line_error),.fault(arbiter_fault));
 bf_cache cache(.clk(clk),.resetn(resetn),.maint_req(maint_req),.maint_busy(maint_busy),.maint_done(maint_done),.valid(cache_valid),.addr(addr[25:0]),.wdata(wdata),.wstrb(wstrb),.ready(cache_ready),.rdata(cache_rdata),.fault(cache_fault),
  .line_req(cache_req),.line_write(cache_write),.line_addr(cache_addr),.line_wdata(cache_data),.line_done(cache_done),.line_rdata(cache_result),.line_error(cache_error));

 // Keep synchronous ERAM output separate from live MMIO; do not infer one
 // enabled RAM read register which also conditionally captures UART flags.
 reg [31:0] bram_q,mmio_rdata;
 wire bram_write=resetn&&valid&&!cache_valid&&!local_hold&&addr<BRAM_WORDS*4;
 always @(posedge clk)begin
  bram_q<=bram[addr[BRAM_ADDR_WIDTH+1:2]];
  if(bram_write)begin
   if(wstrb[0])bram[addr[BRAM_ADDR_WIDTH+1:2]][7:0]<=wdata[7:0];
   if(wstrb[1])bram[addr[BRAM_ADDR_WIDTH+1:2]][15:8]<=wdata[15:8];
   if(wstrb[2])bram[addr[BRAM_ADDR_WIDTH+1:2]][23:16]<=wdata[23:16];
   if(wstrb[3])bram[addr[BRAM_ADDR_WIDTH+1:2]][31:24]<=wdata[31:24];
  end
 end
 wire rx_valid,tx_ready,framing,overrun;wire [7:0] rx_data;
 reg pop,push,clear_uart;reg [7:0] tx_data;
 bf_uart #(.DIVISOR(UART_DIV)) uart(.clk(clk),.resetn(resetn),.rx(uart_rx),.tx(uart_tx),.pop(pop),.rx_data(rx_data),.rx_valid(rx_valid),.push(push),.tx_data(tx_data),.tx_ready(tx_ready),.clear_errors(clear_uart),.framing(framing),.overrun(overrun));
 assign fault=cache_fault|ddr_error|address_fault|trap|accel_fault|arbiter_fault;
 always @*begin
  case(addr)
   32'h20000000:mmio_rdata={24'b0,rx_data};
   32'h20000004:mmio_rdata={28'b0,overrun,framing,tx_ready,rx_valid};
   32'h20000008:mmio_rdata={30'b0,fault,ddr_ready};
   32'h2000000c:mmio_rdata=progress;
   32'h20000010:mmio_rdata={29'b0,cache_fault,maint_finished,maint_busy};
   default:mmio_rdata=ext_select?ext_rdata:(accel_select?accel_rdata:0);
  endcase
 end
 assign ready=cache_ready|local_ready;
 assign rdata=cache_ready?cache_rdata:(addr<BRAM_WORDS*4?bram_q:mmio_rdata);
 always @(posedge clk)begin
  local_ready<=0;pop<=0;push<=0;clear_uart<=0;maint_req<=0;
  if(maint_done)maint_finished<=1;
  if(!resetn)begin local_ready<=0;local_hold<=0;progress<=0;address_fault<=0;tx_data<=0;firmware_started<=0;maint_req<=0;maint_finished<=0;end
  else if(local_hold)local_hold<=0;
  else if(valid&&!cache_valid)begin
   local_hold<=1;local_ready<=1;
   if(addr>=BRAM_WORDS*4)case(addr)
    32'h20000000:begin if(wstrb[0])begin push<=1;tx_data<=wdata[7:0];end else pop<=1;end
    32'h20000004:if(|wstrb)clear_uart<=1;
    32'h20000008:begin end
    32'h20000010:if(|wstrb)begin
     if(wdata==1&&!maint_busy&&!accel_busy)begin maint_req<=1;maint_finished<=0;end
     else address_fault<=1;
    end
    32'h2000000c:if(|wstrb)begin progress<=wdata;firmware_started<=1;end
    default:if((!accel_select&&!ext_select)||((|wstrb)&&!(&wstrb)))address_fault<=1;
   endcase
  end
 end
endmodule
