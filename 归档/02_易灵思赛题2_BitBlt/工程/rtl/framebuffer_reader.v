// Functional framebuffer scan-out reader.  The board wrapper replaces this
// narrow port with the AXI burst master + line FIFO, without changing timing.
module framebuffer_reader (
 input wire clk,input wire resetn,input wire de,input wire [9:0] x,input wire [9:0] y,input wire [31:0] frame_base,
 output reg mem_valid,output wire mem_write,output reg [31:0] mem_addr,input wire [15:0] mem_rdata,input wire mem_ready,
 output reg [15:0] rgb565
);
 assign mem_write=1'b0;
 always @(posedge clk or negedge resetn) begin
  if(!resetn)begin mem_valid<=0;mem_addr<=0;rgb565<=0;end
  else if(!de)begin mem_valid<=0;rgb565<=0;end
  else if(!mem_valid)begin mem_valid<=1;mem_addr<=frame_base+((y*640+x)<<1);end
  else if(mem_ready)begin rgb565<=mem_rdata;mem_valid<=0;end
 end
endmodule
