// One outstanding transaction, two captured request slots. Pulse requests are
// never dropped when the other master owns DDR. This is NOT a burst DMA.
module bf_line_arbiter(
 input clk,input resetn,
 input c_req,input c_write,input [25:0] c_addr,input [127:0] c_data,
 output reg c_done,output [127:0] c_result,output c_error,
 input a_req,input a_write,input [25:0] a_addr,input [127:0] a_data,
 output reg a_done,output [127:0] a_result,output a_error,
 output reg req,output reg wr,output reg [25:0] addr,output reg [127:0] data,
 input done,input [127:0] result,input error,output reg fault
);
 reg [127:0] returned;reg returned_error;
 reg cp,ap,cw,aw,busy,owner,last_owner;reg [25:0] ca,aa;reg [127:0] cd,ad;
 assign c_result=returned;assign a_result=returned;assign c_error=returned_error;assign a_error=returned_error;
 always @(posedge clk)begin
  req<=0;c_done<=0;a_done<=0;
  if(!resetn)begin returned<=0;returned_error<=0;cp<=0;ap<=0;busy<=0;owner<=0;last_owner<=0;cw<=0;aw<=0;ca<=0;aa<=0;cd<=0;ad<=0;req<=0;wr<=0;addr<=0;data<=0;fault<=0;c_done<=0;a_done<=0;end
  else if(!fault)begin
   if(c_req)begin if(cp||(busy&&!owner))fault<=1;else begin cp<=1;cw<=c_write;ca<=c_addr;cd<=c_data;end end
   if(a_req)begin if(ap||(busy&&owner))fault<=1;else begin ap<=1;aw<=a_write;aa<=a_addr;ad<=a_data;end end
   if(!busy)begin
    if(ap&&(!cp||!last_owner))begin ap<=0;busy<=1;owner<=1;req<=1;wr<=aw;addr<=aa;data<=ad;end
    else if(cp)begin cp<=0;busy<=1;owner<=0;req<=1;wr<=cw;addr<=ca;data<=cd;end
   end else if(done)begin returned<=result;returned_error<=error;busy<=0;last_owner<=owner;if(owner)a_done<=1;else c_done<=1;end
  end
 end
endmodule
