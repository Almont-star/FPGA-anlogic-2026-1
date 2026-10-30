module link_uart_tx #(parameter integer BIT_CYCLES=434)(
    input wire I_clk, I_rst_n,
    input wire [7:0] I_data, input wire I_valid,
    output wire O_ready, output reg O_tx
);
    reg busy;
    reg [3:0] bit_index;
    reg [31:0] timer;
    reg [9:0] shift;
    assign O_ready=!busy;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin busy<=0; bit_index<=0; timer<=0; shift<=10'h3ff; O_tx<=1; end
        else if(!busy) begin
            O_tx<=1;
            if(I_valid) begin
                shift<={1'b1,I_data,1'b0}; O_tx<=0;
                busy<=1; bit_index<=0; timer<=0;
            end
        end else if(timer>=BIT_CYCLES-1) begin
            timer<=0;
            if(bit_index==9) begin busy<=0; O_tx<=1; end
            else begin
                shift<={1'b1,shift[9:1]}; O_tx<=shift[1]; bit_index<=bit_index+1'b1;
            end
        end else timer<=timer+1'b1;
    end
endmodule

module link_uart_rx #(parameter integer BIT_CYCLES=434)(
    input wire I_clk, I_rst_n, I_rx,
    output reg [7:0] O_data, output reg O_valid, O_framing_error
);
    localparam IDLE=0, START=1, DATA=2, STOP=3;
    (* ASYNC_REG="TRUE" *) reg rx_meta, rx_sync;
    reg [1:0] state;
    reg [31:0] timer;
    reg [2:0] bit_index;
    reg [7:0] shift;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin rx_meta<=1; rx_sync<=1; end
        else begin rx_meta<=I_rx; rx_sync<=rx_meta; end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            state<=IDLE; timer<=0; bit_index<=0; shift<=0;
            O_data<=0; O_valid<=0; O_framing_error<=0;
        end else begin
            O_valid<=0; O_framing_error<=0;
            case(state)
                IDLE: if(!rx_sync) begin timer<=0; state<=START; end
                START: if(timer>=BIT_CYCLES/2-1) begin
                    timer<=0;
                    if(!rx_sync) begin state<=DATA; bit_index<=0; end
                    else state<=IDLE;
                end else timer<=timer+1'b1;
                DATA: if(timer>=BIT_CYCLES-1) begin
                    shift[bit_index]<=rx_sync; timer<=0;
                    if(bit_index==7) state<=STOP;
                    else bit_index<=bit_index+1'b1;
                end else timer<=timer+1'b1;
                STOP: if(timer>=BIT_CYCLES-1) begin
                    timer<=0; state<=IDLE;
                    if(rx_sync) begin O_data<=shift; O_valid<=1; end
                    else O_framing_error<=1;
                end else timer<=timer+1'b1;
                default: state<=IDLE;
            endcase
        end
    end
endmodule
