module l06_gpio_byte_rx #(
    parameter integer TIMEOUT_CYCLES = 50000
)(
    input wire I_clk, I_rst_n,
    input wire [7:0] I_link_data,
    input wire I_link_req,
    output reg O_link_ack,
    output reg [7:0] O_data,
    output reg O_valid,
    input wire I_ready,
    output reg O_fault
);
    localparam BOOT=0, QUALIFY_LOW=1, ARMED=2, WAIT_LOW=3;
    reg [1:0] state;
    (* ASYNC_REG="TRUE" *) reg req_meta, req_sync;
    (* ASYNC_REG="TRUE" *) reg [7:0] data_meta, data_sync;
    reg [31:0] timer;
    reg [4:0] qualifier;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin req_meta<=0; req_sync<=0; data_meta<=0; data_sync<=0; end
        else begin
            req_meta<=I_link_req; req_sync<=req_meta;
            data_meta<=I_link_data; data_sync<=data_meta;
        end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=BOOT; qualifier<=0; timer<=0;
            O_link_ack<=0; O_data<=0; O_valid<=0; O_fault<=0;
        end else begin
            O_fault<=0;
            if(O_valid && I_ready) O_valid<=0;
            case(state)
                BOOT: begin
                    O_link_ack<=0;
                    if(qualifier==15) begin qualifier<=0; state<=QUALIFY_LOW; end
                    else qualifier<=qualifier+1'b1;
                end
                QUALIFY_LOW: begin
                    O_link_ack<=0;
                    if(req_sync) qualifier<=0;
                    else if(qualifier==3) begin qualifier<=0; state<=ARMED; timer<=0; end
                    else qualifier<=qualifier+1'b1;
                end
                ARMED: begin
                    if(!req_sync) timer<=0;
                    else if(I_ready && !O_valid) begin
                        O_data<=data_sync; O_valid<=1; O_link_ack<=1;
                        state<=WAIT_LOW; timer<=0;
                    end else if(timer>=TIMEOUT_CYCLES-1) begin
                        O_fault<=1; O_valid<=0; state<=QUALIFY_LOW; qualifier<=0; timer<=0;
                    end else timer<=timer+1'b1;
                end
                WAIT_LOW: begin
                    if(!req_sync) begin
                        O_link_ack<=0; state<=QUALIFY_LOW; qualifier<=0; timer<=0;
                    end else if(timer>=TIMEOUT_CYCLES-1) begin
                        O_link_ack<=0; O_fault<=1; O_valid<=0;
                        state<=QUALIFY_LOW; qualifier<=0; timer<=0;
                    end else timer<=timer+1'b1;
                end
                default: begin state<=BOOT; qualifier<=0; O_link_ack<=0; O_valid<=0; end
            endcase
        end
    end
endmodule
