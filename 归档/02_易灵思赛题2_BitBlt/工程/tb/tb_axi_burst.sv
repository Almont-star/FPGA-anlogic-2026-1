`timescale 1ns/1ps
module tb_axi_burst;
 reg clk=0,resetn=0,cmd_valid=0,cmd_write=0,wr_valid=1,rd_ready=1;
 reg [31:0] cmd_addr=0;reg [4:0]cmd_beats=0;reg [127:0]wr_data=128'h1234;
 wire cmd_ready,wr_ready,rd_valid;wire[127:0]rd_data;
 wire[3:0]awid,arid;wire[31:0]awaddr,araddr;wire[7:0]awlen,arlen;wire[2:0]awsize,arsize;wire[1:0]awburst,arburst;wire awvalid,wvalid,wlast,bready,arvalid,rready;wire[127:0]wdata;wire[15:0]wstrb;
 reg awready=0,wready=0,bvalid=0,arready=0,rvalid=0,rlast=0;reg[127:0]rdata=0;integer wbeats=0,rbeats=0,errors=0;reg[7:0]lfsr=8'ha5;reg read_active=0;integer read_index=0;
 always #5 clk=~clk;
 axi_burst_master dut(.clk(clk),.resetn(resetn),.cmd_valid(cmd_valid),.cmd_ready(cmd_ready),.cmd_write(cmd_write),.cmd_addr(cmd_addr),.cmd_beats(cmd_beats),.wr_data(wr_data),.wr_valid(wr_valid),.wr_ready(wr_ready),.rd_data(rd_data),.rd_valid(rd_valid),.rd_ready(rd_ready),.m_awid(awid),.m_awaddr(awaddr),.m_awlen(awlen),.m_awsize(awsize),.m_awburst(awburst),.m_awvalid(awvalid),.m_awready(awready),.m_wdata(wdata),.m_wstrb(wstrb),.m_wlast(wlast),.m_wvalid(wvalid),.m_wready(wready),.m_bvalid(bvalid),.m_bready(bready),.m_arid(arid),.m_araddr(araddr),.m_arlen(arlen),.m_arsize(arsize),.m_arburst(arburst),.m_arvalid(arvalid),.m_arready(arready),.m_rdata(rdata),.m_rvalid(rvalid),.m_rlast(rlast),.m_rready(rready));
 always @(negedge clk or negedge resetn) if(!resetn)begin awready<=0;wready<=0;arready<=0;lfsr<=8'ha5;end else begin lfsr<={lfsr[6:0],lfsr[7]^lfsr[5]^lfsr[4]^lfsr[3]};awready<=lfsr[0];wready<=lfsr[1];arready<=lfsr[2];end
 always @(posedge clk) begin
  if(wvalid&&wready)begin wbeats=wbeats+1;if(wlast!==(wbeats==4))begin $display("FAIL WLAST beat %0d",wbeats);errors=errors+1;end end
  if(wvalid&&wready&&wlast)bvalid<=1; if(bvalid&&bready)bvalid<=0;
  if(arvalid&&arready)begin read_active<=1;read_index<=0;end
  if(read_active&&!rvalid)begin rvalid<=1;rdata<=read_index;rlast<=(read_index==3);end
  if(rvalid&&rready)begin rbeats=rbeats+1;rvalid<=0;if(rlast)read_active<=0;else read_index<=read_index+1;end
 end
 task issue(input bit write);begin
  @(negedge clk);while(!cmd_ready)@(negedge clk);cmd_valid=1;cmd_write=write;cmd_addr=32'h00100000;cmd_beats=4;
  @(negedge clk);cmd_valid=0;
 end endtask
 initial begin
  repeat(3)@(posedge clk);resetn=1;
  issue(1);while(!cmd_ready)@(posedge clk);
  if(wbeats!=4)begin $display("FAIL write beats=%0d",wbeats);errors=errors+1;end
  issue(0);while(!cmd_ready)@(posedge clk);
  if(rbeats!=4)begin $display("FAIL read beats=%0d",rbeats);errors=errors+1;end
  if(errors==0)$display("AXI BURST RANDOM-WAIT PASS: 4 write + 4 read beats");else $fatal(1,"AXI errors=%0d",errors);
  $finish;
 end
 always @(posedge clk)begin
  if(awvalid&&(awlen!=3||awsize!=4||awburst!=2'b01))begin $display("FAIL AW attributes");errors=errors+1;end
  if(arvalid&&(arlen!=3||arsize!=4||arburst!=2'b01))begin $display("FAIL AR attributes");errors=errors+1;end
 end
endmodule
