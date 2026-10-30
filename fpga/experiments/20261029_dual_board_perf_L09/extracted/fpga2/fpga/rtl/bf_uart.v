// 8N1, separate RX/TX FIFO, sticky framing/overrun. No board/JTAG access.
module bf_uart #(parameter DIVISOR=54, parameter PTR=4)(
 input clk, input resetn, input rx, output reg tx,
 input pop, output [7:0] rx_data, output rx_valid,
 input push,input [7:0] tx_data,output tx_ready,
 input clear_errors,output reg framing,output reg overrun
);
 (* async_reg="true" *) reg rx1,rx2;
 reg [7:0] rfifo[0:(1<<PTR)-1],tfifo[0:(1<<PTR)-1];
 reg [PTR:0] rw,rr,tw,tr;
 localparam [PTR:0] DEPTH=(1<<PTR);
 // Explicit modulo pointer arithmetic. An unsized 1<<PTR widened subtraction
 // to 32 bits and missed FULL when the producer pointer wrapped below reader.
 wire [PTR:0] rx_count=rw-rr,tx_count=tw-tr;
 assign rx_valid=rw!=rr;assign rx_data=rfifo[rr[PTR-1:0]];
 assign tx_ready=tx_count!=DEPTH;
 reg [15:0] rc,tc;reg [3:0] rb,tb;reg [7:0] rshift;reg [9:0] tshift;reg rbusy,tbusy;
 always @(posedge clk)begin
  if(!resetn)begin rx1<=1;rx2<=1;tx<=1;rw<=0;rr<=0;tw<=0;tr<=0;rc<=0;tc<=0;rb<=0;tb<=0;rbusy<=0;tbusy<=0;framing<=0;overrun<=0;rshift<=0;tshift<=1023;end
  else begin
   rx1<=rx;rx2<=rx1;
   if(clear_errors)begin framing<=0;overrun<=0;end
   if(pop&&rx_valid)rr<=rr+1'b1;
   if(push)begin if(tx_ready)begin tfifo[tw[PTR-1:0]]<=tx_data;tw<=tw+1'b1;end else overrun<=1;end
   if(!rbusy)begin if(!rx2)begin rbusy<=1;rc<=DIVISOR/2;rb<=0;end end
   else if(rc!=0)rc<=rc-1'b1;
   else begin
    rc<=DIVISOR-1;
    if(rb==0)begin if(rx2)rbusy<=0;else rb<=1;end
    else if(rb<=8)begin rshift[rb-1]<=rx2;rb<=rb+1'b1;end
    else begin rbusy<=0;if(!rx2)framing<=1;else if(rx_count==DEPTH)overrun<=1;else begin rfifo[rw[PTR-1:0]]<=rshift;rw<=rw+1'b1;end end
   end
   if(!tbusy)begin tx<=1;if(tw!=tr)begin tshift<={1'b1,tfifo[tr[PTR-1:0]],1'b0};tr<=tr+1'b1;tbusy<=1;tb<=0;tc<=DIVISOR-1;tx<=0;end end
   else if(tc!=0)tc<=tc-1'b1;
   else if(tb==9)begin tbusy<=0;tx<=1;end
   else begin tshift<={1'b1,tshift[9:1]};tx<=tshift[1];tb<=tb+1'b1;tc<=DIVISOR-1;end
  end
 end
endmodule
