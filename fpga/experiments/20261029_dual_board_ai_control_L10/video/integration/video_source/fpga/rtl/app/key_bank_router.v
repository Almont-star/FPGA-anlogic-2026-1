// SW1=1: display events; SW1=0: future alternate events for all four keys.
module key_bank_router(input wire I_clk,I_rst_n,I_display_bank,input wire[3:0] I_key_press,
    output reg[3:0] O_display_press,O_alternate_press);
    always @(posedge I_clk) begin
        if(!I_rst_n) begin O_display_press<=0;O_alternate_press<=0;end
        else begin
            O_display_press<=I_display_bank?I_key_press:4'b0;
            O_alternate_press<=I_display_bank?4'b0:I_key_press;
        end
    end
endmodule
