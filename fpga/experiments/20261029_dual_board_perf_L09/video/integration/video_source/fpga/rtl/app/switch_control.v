// Two-flop synchronization and stable-time filters; [0]=SW1, [1]=SW4.
module switch_control #(parameter integer DEBOUNCE_CYCLES=1_000_000,COUNT_WIDTH=20)(
    input wire I_clk,I_rst_n,input wire[1:0] I_switch,output reg[1:0] O_switch);
    (* async_reg="true" *) reg[1:0] S_sync0,S_sync1;
    reg[COUNT_WIDTH-1:0] S_count[0:1]; integer i;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            S_sync0<=2'b11;S_sync1<=2'b11;O_switch<=2'b11;
            for(i=0;i<2;i=i+1) S_count[i]<=0;
        end else begin
            S_sync0<=I_switch;S_sync1<=S_sync0;
            for(i=0;i<2;i=i+1) begin
                if(S_sync1[i]==O_switch[i]) S_count[i]<=0;
                else if(S_count[i]>=DEBOUNCE_CYCLES-1) begin O_switch[i]<=S_sync1[i];S_count[i]<=0;end
                else S_count[i]<=S_count[i]+1'b1;
            end
        end
    end
endmodule
