module line_fifo_128 #(parameter DEPTH = 128, parameter ADDR_W = 7) (
    input wire clk, input wire resetn,
    input wire wr_en, input wire [127:0] wr_data, output wire full,
    input wire rd_en, output wire [127:0] rd_data, output wire empty,
    output wire [ADDR_W:0] level
);
    reg [127:0] mem [0:DEPTH-1];
    reg [ADDR_W-1:0] wr_ptr, rd_ptr;
    reg [ADDR_W:0] count;
    assign empty = (count == 0);
    assign full = (count == DEPTH);
    assign level = count;
    assign rd_data = mem[rd_ptr];
    always @(posedge clk or negedge resetn) begin
      if(!resetn) begin wr_ptr<=0; rd_ptr<=0; count<=0; end
      else begin
        case ({wr_en && !full, rd_en && !empty})
          2'b10: begin mem[wr_ptr]<=wr_data; wr_ptr<=wr_ptr+1'b1; count<=count+1'b1; end
          2'b01: begin rd_ptr<=rd_ptr+1'b1; count<=count-1'b1; end
          2'b11: begin mem[wr_ptr]<=wr_data; wr_ptr<=wr_ptr+1'b1; rd_ptr<=rd_ptr+1'b1; end
        endcase
      end
    end
endmodule
