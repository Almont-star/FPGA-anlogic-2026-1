// Locked 160x90 snapshot plus the existing four-phase asynchronous GPIO link.
module l06_link #(parameter integer UART_DIVISOR=434)(
 input clk,resetn,input [7:0] link_data,input link_req,output link_ack,output link_return,
 input select,input write,input [7:0] addr,input [31:0] wdata,
 output reg [31:0] rdata,output reg pending,output reg link_error
);
 wire [7:0] byte_data,pixel_data;wire byte_valid,byte_fault,frame_valid,have_frame,good_pulse,bad_pulse;
 wire [31:0] frame_id,pixel_crc;wire [15:0] good_count,bad_count;
 reg [15:0] pixel_index;reg receive_enabled;
 wire accept=receive_enabled&&!pending;
 l06_gpio_byte_rx byte_rx(.I_clk(clk),.I_rst_n(resetn),.I_link_data(link_data),.I_link_req(link_req),
  .O_link_ack(link_ack),.O_data(byte_data),.O_valid(byte_valid),.I_ready(accept),.O_fault(byte_fault));
 image_frame_rx frame_rx(.I_clk(clk),.I_rst_n(resetn),.I_data(byte_data),.I_valid(byte_valid&&accept),
  .I_fault(byte_fault&&!pending),.I_read_addr(pixel_index),.O_read_data(pixel_data),.O_frame_valid(frame_valid),
  .O_have_frame(have_frame),.O_good_pulse(good_pulse),.O_error_pulse(bad_pulse),
  .O_frame_id(frame_id),.O_pixel_crc(pixel_crc),.O_good_count(good_count),.O_bad_count(bad_count));
 wire tx_ready,tx_overrun;
 wire tx_write=select&&write&&addr==28;
 bf_uart #(.DIVISOR(UART_DIVISOR)) return_uart(.clk(clk),.resetn(resetn),.rx(1'b1),.tx(link_return),
  .pop(1'b0),.rx_data(),.rx_valid(),.push(tx_write),.tx_data(wdata[7:0]),.tx_ready(tx_ready),
  .clear_errors(select&&write&&addr==24&&wdata[1]),.framing(),.overrun(tx_overrun));
 always @*begin
  case(addr)
   0:rdata={27'b0,receive_enabled,have_frame,tx_ready,link_error,pending};
   4:rdata=frame_id;8:rdata=pixel_crc;12:rdata={bad_count,good_count};
   16:rdata={16'b0,pixel_index};20:rdata={24'b0,pixel_data};default:rdata=0;
  endcase
 end
 always @(posedge clk)begin
  if(!resetn)begin pending<=0;link_error<=0;pixel_index<=0;receive_enabled<=0;end
  else begin
   if(select&&write&&addr==24)begin
    if(wdata[0])begin pending<=0;receive_enabled<=1;end
    if(wdata[1])link_error<=0;
    
    if(wdata[2])receive_enabled<=0;
   end
   if(select&&write&&addr==16)begin
    if(wdata<43200)pixel_index<=wdata[15:0];else link_error<=1;
   end
   if(frame_valid)pending<=1;
   if(bad_pulse||byte_fault||tx_overrun)link_error<=1;
  end
 end
endmodule
