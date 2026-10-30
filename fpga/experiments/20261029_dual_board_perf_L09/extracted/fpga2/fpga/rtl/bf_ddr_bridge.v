// Stable-payload toggle mailbox; one outstanding 16-byte transaction.
// pAXI addresses count 16-bit DRAM words, NOT bytes; low three bits zero.
// pAXI wstrb is an active-HIGH MASK, hence 0 for full-line write.
module bf_ddr_bridge #(parameter TIMEOUT=5000000)(
 input cclk,input dclk,input resetn,
 input req,input wr,input [25:0] addr,input [127:0] wdata,
 output reg done,output reg [127:0] rdata,output reg error,
 input calib,
 output reg [24:0] awaddr,output reg awvalid,input awready,
 output reg [127:0] dwdata,output [15:0] wmask,output reg wvalid,input wready,output wlast,
 output reg [24:0] araddr,output reg arvalid,input arready,
 input [127:0] drdata,input drvalid,output rready
);
 reg toggle,ack;reg held_wr;reg [25:0] held_addr;reg [127:0] held_data,return_data;reg return_error;
 (* async_reg="true" *) reg req_sync1,req_sync2,ack_sync1,ack_sync2;
 reg busy;reg [2:0] state;reg [31:0] timer;
 (* async_reg="true" *) reg [1:0] crst,drst;
 always @(posedge cclk or negedge resetn)if(!resetn)crst<=0;else crst<={crst[0],1'b1};
 always @(posedge dclk or negedge resetn)if(!resetn)drst<=0;else drst<={drst[0],1'b1};
 assign wmask=16'b0;assign wlast=1'b1;assign rready=1'b1;
 always @(posedge cclk)begin
  done<=0;
  if(!crst[1])begin toggle<=0;ack_sync1<=0;ack_sync2<=0;busy<=0;held_wr<=0;held_addr<=0;held_data<=0;rdata<=0;error<=0;done<=0;end
  else begin
   ack_sync1<=ack;ack_sync2<=ack_sync1;
   if(req&&!busy)begin held_wr<=wr;held_addr<=addr;held_data<=wdata;toggle<=~toggle;busy<=1;end
   if(busy&&ack_sync2==toggle)begin rdata<=return_data;error<=return_error;done<=1;busy<=0;end
  end
 end
 always @(posedge dclk)begin
  if(!drst[1])begin req_sync1<=0;req_sync2<=0;ack<=0;state<=0;awaddr<=0;awvalid<=0;dwdata<=0;wvalid<=0;araddr<=0;arvalid<=0;return_data<=0;return_error<=0;timer<=0;end
  else begin
   req_sync1<=toggle;req_sync2<=req_sync1;
   if(state!=0)timer<=timer+1'b1;
   case(state)
    0:if(req_sync2!=ack)begin
      timer<=0;return_error<=0;
      if(!calib)begin return_error<=1;return_data<=0;ack<=req_sync2;end
      else if(held_wr)begin awaddr<=held_addr[25:1];dwdata<=held_data;awvalid<=1;state<=1;end
      else begin araddr<=held_addr[25:1];arvalid<=1;state<=3;end
    end
    1:if(awvalid&&awready)begin awvalid<=0;wvalid<=1;state<=2;end
    2:if(wvalid&&wready)begin wvalid<=0;return_data<=0;ack<=req_sync2;state<=0;end
    3:if(arvalid&&arready)begin arvalid<=0;state<=4;end
    4:if(drvalid)begin return_data<=drdata;ack<=req_sync2;state<=0;end
    default:state<=0;
   endcase
   if(state!=0&&timer==TIMEOUT)begin awvalid<=0;wvalid<=0;arvalid<=0;return_error<=1;return_data<=0;ack<=req_sync2;state<=0;end
  end
 end
endmodule
