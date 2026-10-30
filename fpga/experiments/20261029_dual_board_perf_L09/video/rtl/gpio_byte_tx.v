module gpio_byte_tx #(
    parameter integer SETUP_CYCLES = 4,
    parameter integer TIMEOUT_CYCLES = 50000
)(
    input wire I_clk, I_rst_n,
    input wire [7:0] I_data,
    input wire I_valid,
    output wire O_ready,
    output reg [7:0] O_link_data,
    output reg O_link_req,
    input wire I_link_ack,
    output reg O_fault
);
    localparam RECOVER=0, IDLE=1, SETUP=2, WAIT_HIGH=3, WAIT_LOW=4;
    reg [2:0] state;
    (* ASYNC_REG="TRUE" *) reg ack_meta, ack_sync;
    reg [31:0] timer;
    reg [4:0] low_count;
    assign O_ready = state==IDLE && !ack_sync;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin ack_meta<=0; ack_sync<=0; end
        else begin ack_meta<=I_link_ack; ack_sync<=ack_meta; end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=RECOVER; timer<=0; low_count<=0;
            O_link_data<=0; O_link_req<=0; O_fault<=0;
        end else begin
            O_fault<=0;
            case(state)
                RECOVER: begin
                    O_link_req<=0;
                    if(!ack_sync) begin
                        if(low_count==15) begin state<=IDLE; timer<=0; low_count<=0; end
                        else low_count<=low_count+1'b1;
                    end else begin
                        low_count<=0;
                        if(timer>=TIMEOUT_CYCLES-1) begin O_fault<=1; timer<=0; end
                        else timer<=timer+1'b1;
                    end
                end
                IDLE: begin
                    timer<=0;
                    if(ack_sync) begin state<=RECOVER; low_count<=0; end
                    else if(I_valid) begin O_link_data<=I_data; state<=SETUP; end
                end
                SETUP: begin
                    if(timer>=SETUP_CYCLES-1) begin O_link_req<=1; state<=WAIT_HIGH; timer<=0; end
                    else timer<=timer+1'b1;
                end
                WAIT_HIGH: begin
                    if(ack_sync) begin O_link_req<=0; state<=WAIT_LOW; timer<=0; end
                    else if(timer>=TIMEOUT_CYCLES-1) begin
                        O_link_req<=0; O_fault<=1; state<=RECOVER; low_count<=0; timer<=0;
                    end else timer<=timer+1'b1;
                end
                WAIT_LOW: begin
                    if(!ack_sync) begin state<=IDLE; timer<=0; end
                    else if(timer>=TIMEOUT_CYCLES-1) begin
                        O_fault<=1; state<=RECOVER; low_count<=0; timer<=0;
                    end else timer<=timer+1'b1;
                end
                default: begin state<=RECOVER; O_link_req<=0; low_count<=0; timer<=0; end
            endcase
        end
    end
endmodule
