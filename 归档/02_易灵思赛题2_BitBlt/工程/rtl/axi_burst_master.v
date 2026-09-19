// One outstanding AXI4 INCR burst, 128-bit data.  Address/length are held
// stable until handshake; cmd_beats is clamped to the AXI4-safe 1..16 range.
module axi_burst_master (
 input wire clk, input wire resetn,
 input wire cmd_valid, output wire cmd_ready, input wire cmd_write,
 input wire [31:0] cmd_addr, input wire [4:0] cmd_beats,
 input wire [127:0] wr_data, input wire wr_valid, output wire wr_ready,
 output wire [127:0] rd_data, output wire rd_valid, input wire rd_ready,
 output reg [3:0] m_awid, output reg [31:0] m_awaddr, output reg [7:0] m_awlen,
 output reg [2:0] m_awsize, output reg [1:0] m_awburst, output reg m_awvalid, input wire m_awready,
 output reg [127:0] m_wdata, output reg [15:0] m_wstrb, output reg m_wlast, output reg m_wvalid, input wire m_wready,
 input wire m_bvalid, output reg m_bready,
 output reg [3:0] m_arid, output reg [31:0] m_araddr, output reg [7:0] m_arlen,
 output reg [2:0] m_arsize, output reg [1:0] m_arburst, output reg m_arvalid, input wire m_arready,
 input wire [127:0] m_rdata, input wire m_rvalid, input wire m_rlast, output reg m_rready
);
 localparam IDLE=3'd0, AW=3'd1, W=3'd2, B=3'd3, AR=3'd4, R=3'd5;
 reg [2:0] state; reg [4:0] left;
 wire [4:0] safe_beats=(cmd_beats==0)?5'd1:((cmd_beats>16)?5'd16:cmd_beats);
 assign cmd_ready=(state==IDLE);
 assign wr_ready=(state==W)&&m_wready;
 assign rd_valid=(state==R)&&m_rvalid;
 assign rd_data=m_rdata;
 always @(posedge clk or negedge resetn) begin
  if(!resetn) begin
   state<=IDLE;left<=0;m_awvalid<=0;m_wvalid<=0;m_bready<=0;m_arvalid<=0;m_rready<=0;
   m_awid<=0;m_arid<=0;m_awaddr<=0;m_araddr<=0;m_awlen<=0;m_arlen<=0;m_awsize<=3'd4;m_arsize<=3'd4;m_awburst<=2'b01;m_arburst<=2'b01;m_wdata<=0;m_wstrb<=16'hffff;m_wlast<=0;
  end else case(state)
   IDLE: if(cmd_valid) begin
     left<=safe_beats;
     if(cmd_write) begin m_awaddr<=cmd_addr;m_awlen<=safe_beats-1'b1;m_awvalid<=1;state<=AW;end
     else begin m_araddr<=cmd_addr;m_arlen<=safe_beats-1'b1;m_arvalid<=1;state<=AR;end
   end
   AW: if(m_awready) begin m_awvalid<=0;state<=W;end
   W: begin
     if(!m_wvalid && wr_valid) begin m_wdata<=wr_data; m_wlast<=(left==1); m_wvalid<=1; end
     else if(m_wvalid && m_wready) begin
       m_wvalid<=0;
       if(left==1) begin left<=0; state<=B; end else left<=left-1'b1;
     end
   end
   B: begin m_bready<=1;if(m_bvalid)begin m_bready<=0;state<=IDLE;end end
   AR: if(m_arready)begin m_arvalid<=0;state<=R;end
   R: begin
     m_rready<=rd_ready;
     if(m_rvalid&&m_rready&&m_rlast)begin m_rready<=0;state<=IDLE;end
   end
   default:state<=IDLE;
  endcase
 end
endmodule
