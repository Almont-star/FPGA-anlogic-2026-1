// Mode-0 byte engine. CS is independent of byte transfers for flash commands.
module l06_spi #(parameter integer HALF_PERIOD=5)(
 input clk,resetn,input select,input write,input [7:0] addr,input [31:0] wdata,
 output reg [31:0] rdata,output reg csn,output reg sclk,output mosi,input miso
);
 reg busy,done;reg [7:0] tx_shift,rx_shift,received;reg [2:0] bit_index;
 reg [15:0] divider;
 assign mosi=tx_shift[7];
 always @*begin
  case(addr)
   0:rdata={31'b0,csn};4:rdata={24'b0,received};8:rdata={30'b0,done,busy};default:rdata=0;
  endcase
 end
 always @(posedge clk)begin
  if(!resetn)begin csn<=1;sclk<=0;busy<=0;done<=0;tx_shift<=0;rx_shift<=0;received<=0;bit_index<=0;divider<=0;end
  else begin
   if(select&&write&&addr==0&&!busy)csn<=wdata[0];
   if(select&&write&&addr==4&&!busy)begin
    tx_shift<=wdata[7:0];rx_shift<=0;bit_index<=7;divider<=HALF_PERIOD-1;
    sclk<=0;busy<=1;done<=0;
   end
   if(busy)begin
    if(divider!=0)divider<=divider-1'b1;
    else begin
     divider<=HALF_PERIOD-1;
     if(!sclk)begin sclk<=1;rx_shift<={rx_shift[6:0],miso};end
     else begin
      sclk<=0;
      if(bit_index==0)begin busy<=0;done<=1;received<=rx_shift;end
      else begin bit_index<=bit_index-1'b1;tx_shift<={tx_shift[6:0],1'b0};end
     end
    end
   end
  end
 end
endmodule
