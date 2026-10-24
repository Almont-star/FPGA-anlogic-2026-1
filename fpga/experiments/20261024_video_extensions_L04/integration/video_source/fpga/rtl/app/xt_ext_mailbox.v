// One outstanding transfer; held bus is sampled only after the request crosses.
// Dropped publishes are explicit; callers must not label missing metadata valid.
module xt_ext_mailbox #(parameter WIDTH=32)(
 input wire I_src_clk,I_src_rst_n,I_publish,input wire[WIDTH-1:0] I_payload,
 output wire O_busy,output reg O_overrun,
 input wire I_dst_clk,I_dst_rst_n,output reg O_pulse,output reg[WIDTH-1:0] O_payload);
 reg[WIDTH-1:0] hold_data;
 reg req,ack,seen;
 (* ASYNC_REG="TRUE" *) reg ack_meta,ack_sync,req_meta,req_sync;
 assign O_busy=req!=ack_sync;
 always @(posedge I_src_clk) begin
  if(!I_src_rst_n)begin hold_data<=0;req<=0;ack_meta<=0;ack_sync<=0;O_overrun<=0;end
  else begin
   ack_meta<=ack;ack_sync<=ack_meta;O_overrun<=0;
   if(I_publish)begin
    if(!O_busy)begin hold_data<=I_payload;req<=!req;end
    else O_overrun<=1;
   end
  end
 end
 always @(posedge I_dst_clk)begin
  if(!I_dst_rst_n)begin req_meta<=0;req_sync<=0;seen<=0;ack<=0;O_payload<=0;O_pulse<=0;end
  else begin req_meta<=req;req_sync<=req_meta;O_pulse<=0;
   if(req_sync!=seen)begin O_payload<=hold_data;O_pulse<=1;seen<=req_sync;ack<=req_sync;end
  end
 end
endmodule
