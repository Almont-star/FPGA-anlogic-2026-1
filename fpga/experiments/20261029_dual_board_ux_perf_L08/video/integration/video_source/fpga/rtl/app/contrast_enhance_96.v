// One registered stage, always present even in bypass. Each RGB channel uses
// clip(x + floor(x/4) - 32, 0, 255): contrast 1.25 about midpoint 128.
// No multiplier/frame buffer. Enable is captured at SOF (valid may be zero).
module contrast_enhance_96(
    input wire I_clk,I_rst_n,I_enable,
    input wire[95:0]I_tdata,input wire I_tlast,I_tuser,I_tvalid,
    output reg[95:0]O_tdata,output reg O_tlast,O_tuser,O_tvalid,
    output reg O_enable_active
);
    function[7:0]F_contrast;
        input[7:0]x;reg[8:0]sum;
        begin
            sum={1'b0,x}+{3'b0,x[7:2]};
            if(sum<=9'd32)F_contrast=0;
            else if(sum>=9'd287)F_contrast=255;
            else F_contrast=sum-9'd32;
        end
    endfunction
    wire S_enable_now=I_tuser?I_enable:O_enable_active;
    wire[95:0]S_enhanced;
    genvar c;
    generate for(c=0;c<12;c=c+1)begin:g_channel
        assign S_enhanced[c*8+:8]=F_contrast(I_tdata[c*8+:8]);
    end endgenerate
    always@(posedge I_clk)begin
        if(!I_rst_n)begin O_tdata<=0;O_tlast<=0;O_tuser<=0;O_tvalid<=0;O_enable_active<=0;end
        else begin
            if(I_tuser)O_enable_active<=I_enable;
            O_tdata<=S_enable_now?S_enhanced:I_tdata;
            O_tlast<=I_tlast;O_tuser<=I_tuser;O_tvalid<=I_tvalid;
        end
    end
endmodule
