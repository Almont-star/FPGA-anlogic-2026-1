// Display-bank controls only. K1/K2 remain owned by mode_control.
module xt_ext_controls(input wire I_clk,I_rst_n,input wire[3:0] I_keys,
 output reg O_ae_enable,output reg[1:0] O_hud_mode);
 always @(posedge I_clk) begin
  if(!I_rst_n)begin O_ae_enable<=1;O_hud_mode<=0;end
  else if(!I_keys[0]&&!I_keys[1]) begin
   if(I_keys[2])O_ae_enable<=!O_ae_enable;
   else if(I_keys[3])O_hud_mode<=(O_hud_mode==2)?0:O_hud_mode+1'b1;
  end
 end
endmodule
