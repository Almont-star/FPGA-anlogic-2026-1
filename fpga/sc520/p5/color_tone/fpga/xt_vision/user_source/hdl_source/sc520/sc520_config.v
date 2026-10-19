`timescale 1ns/1ps
// Fixed 720p profile. Stream first, settle 100ms, then commit exposure/gain
// and wait another 100ms (manual: N+2 frames) before strict readback. A failed transaction requires a board reset; partial
// sensor configurations are never reported as successfully initialized.
module sc520_config #(
    parameter integer TEST_PATTERN = 0,
    parameter integer CLK_DIV = 239,
    parameter integer RESET_WAIT_CYCLES = 119048,
    parameter integer TIMEOUT_CYCLES = 238096,
    parameter integer STREAM_WAIT_CYCLES = 2380953,
    parameter integer GAIN_WAIT_CYCLES = 2380953
)(
    input wire I_clk, I_rst_n,
    output wire O_cam_scl,
    inout wire IO_cam_sda,
    output reg O_cfg_done, O_readback_ok,
    output reg [15:0] O_sensor_id,
    output reg O_sensor_id_ok,
    output reg [3:0] O_error,
    output reg [3:0] O_phase,
    output reg [15:0] O_address,
    output reg [7:0] O_read_value, O_expected
);
    localparam PREP=0, REQUEST=1, BUSY=2, COMPLETE=3, ADVANCE=4,
               DELAY=5, FAILED=6, FINISHED=7;
    localparam IDENTIFY=0, TABLE=1, GAIN=2, STREAM=3, VERIFY=4, DONE=5;
    reg [2:0] state;
    reg [3:0] operation;
    reg [8:0] index;
    reg [23:0] timer;
    reg [23:0] delay_limit;
    reg request, read_mode;
    reg [31:0] write_data;
    reg [7:0] write_count, read_count;
    wire busy, bus_error;
    wire [7:0] read_data;
    wire [23:0] table_data;
    wire [8:0] table_size;
    reg [15:0] address;
    reg [7:0] value, mask;
    reg is_read;

    uics520reg_720p60 u_table(.REG_INDEX(index), .REG_DATA(table_data), .REG_SIZE(table_size));
    uii2c #(.WMEN_LEN(4), .RMEN_LEN(1), .CLK_DIV(CLK_DIV)) u_bus(
        .I_clk(I_clk), .I_rstn(I_rst_n && state != FAILED),
        .O_iic_scl(O_cam_scl), .IO_iic_sda(IO_cam_sda),
        .I_wr_data(write_data), .I_wr_cnt(write_count),
        .O_rd_data(read_data), .I_rd_cnt(read_count),
        .I_iic_req(request), .I_iic_mode(read_mode),
        .O_iic_busy(busy), .O_iic_bus_error(bus_error), .IO_iic_sda_dg()
    );

    always @* begin
        address=table_data[23:8]; value=table_data[7:0]; mask=8'hff; is_read=0;
        case(operation)
            IDENTIFY: begin address=index==0 ? 16'h3107 : 16'h3108; value=0; is_read=1; end
            GAIN: case(index)
                0: begin address=16'h3812; value=8'h00; end
                1: begin address=16'h3e00; value=8'h00; end
                2: begin address=16'h3e01; value=8'h7c; end
                3: begin address=16'h3e02; value=8'h70; end
                4: begin address=16'h3e09; value=8'h09; end // 4x analog
                5: begin address=16'h3e06; value=8'h00; end
                6: begin address=16'h3e07; value=TEST_PATTERN ? 8'h40:8'h80; end
                7: begin address=TEST_PATTERN ? 16'h4501:16'h3812; value=TEST_PATTERN ? 8'hcc:8'h30; end
                8: begin address=16'h3902; value=8'h80; end
                default: begin address=16'h3812; value=8'h30; end
            endcase
            VERIFY: begin
                is_read=1;
                case(index)
                    0: begin address=16'h3018; value=8'h20; mask=8'he0; end
                    1: begin address=16'h3031; value=8'h0a; mask=8'h1f; end
                    2: begin address=16'h3208; value=8'h05; end
                    3: begin address=16'h3209; value=8'h00; end
                    4: begin address=16'h320a; value=8'h02; end
                    5: begin address=16'h320b; value=8'hd0; end
                    6: begin address=16'h320e; value=8'h03; mask=8'h7f; end
                    7: begin address=16'h320f; value=8'he8; end
                    8: begin address=16'h3222; value=8'h00; mask=8'h01; end
                    9: begin address=16'h3e00; value=8'h00; mask=8'h0f; end
                    10: begin address=16'h3e01; value=8'h7c; end
                    11: begin address=16'h3e02; value=8'h70; mask=8'hf0; end
                    12: begin address=16'h3e09; value=8'h09; end
                    13: begin address=16'h3e06; value=8'h00; end
                    14: begin address=16'h3e07; value=TEST_PATTERN ? 8'h40:8'h80; end
                    15: begin address=16'h0100; value=8'h01; mask=8'h01; end
                    16: begin address=16'h550f; value=8'h8a; end
                    17: begin address=16'h301f; value=8'h89; end
                    18: begin address=16'h3221; value=8'h00; mask=8'h66; end
                    19: begin address=16'h4501; value=8'hcc; end
                    default: begin address=16'h3902; value=8'h80; end
                endcase
            end
            default: begin end
        endcase
    end

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            state<=PREP; operation<=IDENTIFY; index<=0; timer<=0; delay_limit<=0;
            request<=0; read_mode<=0; write_data<=0; write_count<=0; read_count<=0;
            O_cfg_done<=0; O_readback_ok<=0; O_sensor_id<=0; O_sensor_id_ok<=0;
            O_error<=0; O_phase<=0; O_address<=0; O_read_value<=0; O_expected<=0;
        end else begin
            case(state)
                PREP: begin
                    O_phase<=operation; O_address<=address; O_expected<=value;
                    write_data<={value,address[7:0],address[15:8],8'h6c};
                    write_count<=is_read ? 8'd3 : 8'd4;
                    read_count<=is_read ? 8'd1 : 8'd0; read_mode<=is_read;
                    timer<=0; state<=REQUEST;
                end
                REQUEST: begin request<=1; state<=BUSY; end
                BUSY, COMPLETE: begin
                    timer<=timer+1'b1;
                    if(bus_error) begin
                        O_error<=1; request<=0; state<=FAILED;
                    end else if(timer>=TIMEOUT_CYCLES-1) begin
                        O_error<=2; request<=0; state<=FAILED;
                    end else if(state==BUSY && busy) begin
                        request<=0; state<=COMPLETE;
                    end else if(state==COMPLETE && !busy) begin
                        O_read_value<=read_data;
                        if(operation==VERIFY && ((read_data & mask)!=(value & mask))) begin
                            O_error<=4; state<=FAILED;
                        end else if(operation==IDENTIFY) begin
                            if(index==0) begin
                                O_sensor_id[15:8]<=read_data; index<=1; state<=PREP;
                            end else begin
                                O_sensor_id[7:0]<=read_data;
                                if((O_sensor_id[15:8]==8'hee || O_sensor_id[15:8]==8'h9e) && read_data==8'h4b) begin
                                    O_sensor_id_ok<=1; operation<=TABLE; index<=0; state<=PREP;
                                end else begin O_error<=3; state<=FAILED; end
                            end
                        end else state<=ADVANCE;
                    end
                end
                ADVANCE: begin
                    timer<=0;
                    if(operation==TABLE) begin
                        if(index==0) begin index<=1; delay_limit<=RESET_WAIT_CYCLES; state<=DELAY; end
                        else if(index==table_size-2) begin operation<=STREAM; index<=table_size-1; state<=PREP; end
                        else begin index<=index+1'b1; state<=PREP; end
                    end else if(operation==GAIN) begin
                        if(index==(TEST_PATTERN ? 9:7)) begin
                            operation<=VERIFY; index<=0; delay_limit<=GAIN_WAIT_CYCLES; state<=DELAY;
                        end else begin index<=index+1'b1; state<=PREP; end
                    end else if(operation==STREAM) begin
                        operation<=GAIN; index<=0; delay_limit<=STREAM_WAIT_CYCLES; state<=DELAY;
                    end else if(operation==VERIFY) begin
                        if(index==(TEST_PATTERN ? 20:18)) begin
                            O_cfg_done<=1; O_readback_ok<=1; O_phase<=DONE; state<=FINISHED;
                        end else begin index<=index+1'b1; state<=PREP; end
                    end
                end
                DELAY: begin
                    if(timer>=delay_limit-1) begin timer<=0; state<=PREP; end
                    else timer<=timer+1'b1;
                end
                FAILED: begin request<=0; O_cfg_done<=0; O_readback_ok<=0; end
                FINISHED: request<=0;
                default: begin O_error<=5; state<=FAILED; end
            endcase
        end
    end
endmodule
