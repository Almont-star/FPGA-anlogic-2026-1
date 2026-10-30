// Full-frame luma before AWB and display effects. One beat contains four pixels.
module xt_luma_meter_96 #(parameter WIDTH=1280,HEIGHT=720)(
 input wire I_clk,I_rst_n,I_sof,I_valid,I_error,input wire[95:0] I_rgb,
 output reg O_publish,O_valid,output reg[7:0] O_mean);
 localparam integer PIXELS=WIDTH*HEIGHT;
 reg active,bad;
 reg[31:0] sum,count,remainder;
 reg[7:0] quotient;
 reg[3:0] bit_index;
 reg dividing;
 wire[9:0] y0={2'b0,I_rgb[23:16]}+{1'b0,I_rgb[15:8],1'b0}+{2'b0,I_rgb[7:0]};
 wire[9:0] y1={2'b0,I_rgb[47:40]}+{1'b0,I_rgb[39:32],1'b0}+{2'b0,I_rgb[31:24]};
 wire[9:0] y2={2'b0,I_rgb[71:64]}+{1'b0,I_rgb[63:56],1'b0}+{2'b0,I_rgb[55:48]};
 wire[9:0] y3={2'b0,I_rgb[95:88]}+{1'b0,I_rgb[87:80],1'b0}+{2'b0,I_rgb[79:72]};
 wire[9:0] beat_sum={2'b0,y0[9:2]}+{2'b0,y1[9:2]}+{2'b0,y2[9:2]}+{2'b0,y3[9:2]};
 wire[31:0] divisor=PIXELS<<bit_index;
 wire take_bit=remainder>=divisor;
 wire[7:0] next_quotient=quotient|(take_bit?(8'b1<<bit_index):8'b0);
 always @(posedge I_clk)begin
  if(!I_rst_n)begin active<=0;bad<=0;sum<=0;count<=0;remainder<=0;quotient<=0;bit_index<=0;dividing<=0;O_publish<=0;O_valid<=0;O_mean<=0;end
  else begin
   O_publish<=0;
   if(I_error)bad<=1;
   if(I_sof)begin
    if(active)begin
     if(count==PIXELS&&!bad&&!I_error&&!dividing)begin remainder<=sum;quotient<=0;bit_index<=7;dividing<=1;end
     else begin O_publish<=1;O_valid<=0;end
    end
    active<=1;bad<=I_error;sum<=I_valid?beat_sum:0;count<=I_valid?4:0;
   end else if(active&&I_valid)begin
    if(count<PIXELS)begin sum<=sum+beat_sum;count<=count+4;end
    else bad<=1;
   end
   if(dividing)begin
    if(take_bit)remainder<=remainder-divisor;
    quotient<=next_quotient;
    if(bit_index==0)begin dividing<=0;O_publish<=1;O_valid<=1;O_mean<=next_quotient;end
    else bit_index<=bit_index-1'b1;
   end
  end
 end
endmodule
