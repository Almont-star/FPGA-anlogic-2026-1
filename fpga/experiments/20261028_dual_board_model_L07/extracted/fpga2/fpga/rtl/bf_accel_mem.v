// Accelerator memory adapter: read-line cache plus write-allocate byte buffer.
// op 0=read aligned 16B line, 1=store one byte, 2=flush+invalidate.
// A transport error poisons this unit until reset; no stale response reuse.
module bf_accel_mem(
 input clk,input resetn,input req,input [1:0] op,input [25:0] addr,input [7:0] data,input [127:0] vector_data,input [15:0] vector_mask,
 output reg done,output reg [127:0] result,output reg fault,
 output reg line_req,output reg line_write,output reg [25:0] line_addr,output reg [127:0] line_data,
 input line_done,input [127:0] line_result,input line_error,
 output reg [31:0] read_lines,output reg [31:0] write_lines
);
 localparam IDLE=0,LOOK=1,WB=2,RD=3,UPDATE=4,RETURN=5;
 reg [2:0] state;reg [1:0] mode;reg [25:0] saved;reg [7:0] byte_data;
 reg [127:0] vd;reg [15:0] vm;
 reg rv,wv;reg [21:0] rt,wt;reg [127:0] rb,wb;
 integer b;
 always @(posedge clk)begin
  done<=0;line_req<=0;
  if(!resetn)begin state<=IDLE;vd<=0;vm<=0;mode<=0;saved<=0;byte_data<=0;rv<=0;wv<=0;rt<=0;wt<=0;rb<=0;wb<=0;result<=0;fault<=0;line_req<=0;line_write<=0;line_addr<=0;line_data<=0;done<=0;read_lines<=0;write_lines<=0;end
  else if(!fault)case(state)
   IDLE:if(req)begin mode<=op;saved<=addr;byte_data<=data;vd<=vector_data;vm<=vector_mask;state<=LOOK;end
   LOOK:begin
    if(mode==2)begin
     rv<=0;
     if(wv)begin line_req<=1;line_write<=1;line_addr<={wt,4'b0};line_data<=wb;state<=WB;write_lines<=write_lines+1'b1;end
     else state<=RETURN;
    end else if(mode==0)begin
     if(wv&&wt==saved[25:4])begin result<=wb;state<=RETURN;end
     else if(rv&&rt==saved[25:4])begin result<=rb;state<=RETURN;end
     else begin line_req<=1;line_write<=0;line_addr<={saved[25:4],4'b0};state<=RD;read_lines<=read_lines+1'b1;end
    end else if(wv&&wt==saved[25:4])state<=UPDATE;
    else if(wv)begin line_req<=1;line_write<=1;line_addr<={wt,4'b0};line_data<=wb;state<=WB;write_lines<=write_lines+1'b1;end
    else if(mode==3&&vm==16'hffff)begin wb<=vd;wt<=saved[25:4];wv<=1;state<=RETURN;end
    else if(rv&&rt==saved[25:4])begin wb<=rb;wt<=saved[25:4];wv<=1;state<=UPDATE;end
    else begin line_req<=1;line_write<=0;line_addr<={saved[25:4],4'b0};state<=RD;read_lines<=read_lines+1'b1;end
   end
   WB:if(line_done)begin
    if(line_error)begin fault<=1;done<=1;end
    else begin wv<=0;rv<=0;state<=mode==2?RETURN:LOOK;end
   end
   RD:if(line_done)begin
    if(line_error)begin fault<=1;done<=1;end
    else if(mode==0)begin rb<=line_result;rt<=saved[25:4];rv<=1;result<=line_result;state<=RETURN;end
    else begin wb<=line_result;wt<=saved[25:4];wv<=1;state<=UPDATE;end
   end
   UPDATE:begin
    if(mode==3)begin for(b=0;b<16;b=b+1)if(vm[b])wb[8*b+:8]<=vd[8*b+:8];end
    else wb[8*saved[3:0]+:8]<=byte_data;rv<=0;state<=RETURN;
   end
   RETURN:begin done<=1;state<=IDLE;end
   default:begin fault<=1;done<=1;end
  endcase
  else if(req)done<=1;
 end
endmodule
