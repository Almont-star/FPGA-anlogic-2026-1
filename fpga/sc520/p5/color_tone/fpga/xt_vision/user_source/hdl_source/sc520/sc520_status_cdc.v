module sc520_status_cdc #(parameter integer CLOCK_HZ=23809524)(
    input wire I_clk, I_rst_n, I_frame_toggle,
    input wire [63:0] I_config,
    output reg O_publish,
    output wire [79:0] O_payload
);
    reg [24:0] tick;
    reg [2:0] frame_sync;
    reg [15:0] frame_count, hz;
    reg [9:0] refresh;
    assign O_payload={I_config,hz};
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin tick<=0;frame_sync<=0;frame_count<=0;hz<=0;refresh<=0;O_publish<=0;end
        else begin
            frame_sync<={frame_sync[1:0],I_frame_toggle};
            refresh<=refresh+1'b1; O_publish<=(&refresh);
            if(tick==CLOCK_HZ-1) begin
                tick<=0; hz<=frame_count+{15'd0,(frame_sync[2]^frame_sync[1])}; frame_count<=0;
            end else begin
                tick<=tick+1'b1;
                if(frame_sync[2]^frame_sync[1]) frame_count<=frame_count+1'b1;
            end
        end
    end
endmodule
