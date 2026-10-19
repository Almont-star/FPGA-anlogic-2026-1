


module video_out #(
    parameter integer FRAME_WORDS = 172800,
    parameter integer BURST_WORDS = 240
) (
    input wire        I_rst_n,

    input wire        I_ddr_clk,
    output wire       O_video_out_rd_busy,  
    input wire        I_video_in_wr_busy,   
    input wire[1:0]   I_video_out_rp,
    output wire       O_ddr_user_rd_en,
    output reg[24:0]  O_ddr_user_addr,
    input wire        I_ddr_user_ready,
    input wire        I_ddr_user_rd_valid,
    input wire[127:0] I_ddr_user_rd_data,

    input wire        I_dsi_clk,
    input wire        I_video_vsync,
    input wire        I_video_rd_en,  
    output reg[23:0]  O_vdieo_data,
    output reg        O_ddr_fifo_overflow_sticky,
    output reg        O_display_fifo_underflow_sticky,
    output reg        O_ddr_unexpected_return_sticky
);

    wire        S_fifo_rst;
    wire[8:0]   S_fifo_wr_num;       
    wire        S_fifo_rd_en;        
    wire[127:0] S_fifo_rd_data;      
    reg         S_video_vsync_1d;
    reg         S_video_vsync_2d;
    reg         S_video_vsync_3d;
    wire        S_video_frame_start;   
    reg[3:0]    S_fifo_rd_cnt;       
    reg         S_video_rd_en_1d;
    reg[3:0]    S_fifo_rd_cnt_1d;     
    reg[127:0]  S_fifo_rd_data_1d;    
	wire        S_fifo_emtpy;     
    wire        S_fifo_full;
    reg [1:0]   S_ddr_probe_armed;
    reg [1:0]   S_display_probe_armed;
    wire        S_probe_reset = !I_rst_n || S_fifo_rst;
    localparam [2:0] WAIT_FRAME=0,DRAIN=1,RESET_FIFO=2,RELEASE_FIFO=3,RUN=4;
    localparam integer FRAME_COUNT_WIDTH=$clog2(FRAME_WORDS+1);
    reg [2:0] S_state;
    reg [1:0] S_reset_count;
    reg [9:0] S_pending;
    reg [8:0] S_burst_left;
    reg [FRAME_COUNT_WIDTH-1:0] S_frame_words_issued;
    reg S_discard_frame;
    reg S_fifo_clear;
    reg [2:0] S_ddr_reset_ready,S_display_reset_ready;
    (* async_reg="true" *) reg S_display_ready_sync1,S_display_ready_sync2;
    wire [10:0] S_reserved_words={2'b0,S_fifo_wr_num}+{1'b0,S_pending}+{2'b0,S_burst_left};
    wire [FRAME_COUNT_WIDTH-1:0] S_frame_words_left=FRAME_WORDS-S_frame_words_issued;
    wire [8:0] S_next_burst=S_frame_words_left>=BURST_WORDS ? BURST_WORDS:S_frame_words_left;
    wire S_start_burst=S_state==RUN && S_burst_left==0 && !I_video_in_wr_busy &&
        S_frame_words_left!=0 && S_reserved_words+{2'b0,S_next_burst}<=11'd503;
    wire S_return_expected=I_ddr_user_rd_valid && S_pending!=0;
    wire S_return_unexpected=I_ddr_user_rd_valid && S_pending==0;
    wire S_fifo_write_enable=S_state==RUN && !S_video_frame_start && S_return_expected;



    localparam IMAGE_BASE_ADDR_0 = 25'd0;
    localparam IMAGE_BASE_ADDR_1 = 25'd7000000;
    localparam IMAGE_BASE_ADDR_2 = 25'd14000000;
    localparam IMAGE_BASE_ADDR_3 = 25'd21000000;


    always @(posedge I_ddr_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            S_video_vsync_1d<=0;S_video_vsync_2d<=0;S_video_vsync_3d<=0;
        end else begin
            S_video_vsync_1d <= I_video_vsync;
            S_video_vsync_2d <=S_video_vsync_1d;
            S_video_vsync_3d <= S_video_vsync_2d;
        end
    end

    assign S_video_frame_start = ~S_video_vsync_3d & S_video_vsync_2d;


    // A user-interface acceptance includes commands still queued ahead of
    // the controller. Count them until return, and reserve the unsent burst.
    assign O_ddr_user_rd_en=I_rst_n && S_state==RUN && !S_video_frame_start &&
        !S_return_unexpected && S_burst_left!=0 && I_ddr_user_ready;
    assign S_fifo_rst=!I_rst_n || S_fifo_clear;

    always @(posedge I_ddr_clk or negedge I_rst_n) begin
        if(!I_rst_n)S_pending<=0;
        else case({O_ddr_user_rd_en,S_return_expected})
            2'b10:S_pending<=S_pending+1'b1;
            2'b01:if(S_pending!=0)S_pending<=S_pending-1'b1;
            default:S_pending<=S_pending;
        endcase
    end
    always @(posedge I_ddr_clk or negedge I_rst_n)begin
        if(!I_rst_n)O_ddr_unexpected_return_sticky<=0;
        else if(S_return_unexpected)O_ddr_unexpected_return_sticky<=1;
    end

    // Old responses are discarded while draining. Do not start a new epoch
    // until both FIFO clock domains have completed reset release.
    always @(posedge I_ddr_clk or posedge S_fifo_rst)begin
        if(S_fifo_rst)begin
            S_ddr_reset_ready<=0;S_display_ready_sync1<=0;S_display_ready_sync2<=0;
        end else begin
            S_ddr_reset_ready<={S_ddr_reset_ready[1:0],1'b1};
            S_display_ready_sync1<=S_display_reset_ready[2];
            S_display_ready_sync2<=S_display_ready_sync1;
        end
    end
    always @(posedge I_dsi_clk or posedge S_fifo_rst)begin
        if(S_fifo_rst)S_display_reset_ready<=0;
        else S_display_reset_ready<={S_display_reset_ready[1:0],1'b1};
    end

    always @(posedge I_ddr_clk or negedge I_rst_n)begin
        if(!I_rst_n)begin
            S_state<=WAIT_FRAME;S_reset_count<=0;S_burst_left<=0;
            S_frame_words_issued<=0;S_discard_frame<=0;S_fifo_clear<=1;
        end else if(S_video_frame_start)begin
            S_state<=DRAIN;S_reset_count<=0;S_burst_left<=0;
            S_frame_words_issued<=0;S_discard_frame<=0;S_fifo_clear<=1;
        end else begin
            case(S_state)
                WAIT_FRAME:S_burst_left<=0;
                DRAIN:if(S_pending==0)begin
                    S_state<=S_discard_frame ? WAIT_FRAME:RESET_FIFO;
                    S_reset_count<=0;
                end
                RESET_FIFO:begin
                    if(S_reset_count==3)begin S_state<=RELEASE_FIFO;S_fifo_clear<=0;end
                    else S_reset_count<=S_reset_count+1'b1;
                end
                RELEASE_FIFO:if(S_ddr_reset_ready[2] && S_display_ready_sync2)S_state<=RUN;
                RUN:begin
                    if((S_fifo_write_enable && S_fifo_full) || S_return_unexpected)begin
                        S_discard_frame<=1;S_state<=DRAIN;S_burst_left<=0;S_fifo_clear<=1;
                    end else if(O_ddr_user_rd_en)begin
                        S_burst_left<=S_burst_left-1'b1;
                        S_frame_words_issued<=S_frame_words_issued+1'b1;
                    end else if(S_start_burst)S_burst_left<=S_next_burst;
                end
                default:begin S_state<=WAIT_FRAME;S_burst_left<=0;S_fifo_clear<=1;end
            endcase
        end
    end


    always @(posedge I_ddr_clk or negedge I_rst_n) begin
        if(!I_rst_n)
            O_ddr_user_addr <= 'd0;
        else
            if(S_video_frame_start)
                begin
                    case(I_video_out_rp)
                        'd0: O_ddr_user_addr <= IMAGE_BASE_ADDR_0;
                        'd1: O_ddr_user_addr <= IMAGE_BASE_ADDR_1;
                        'd2: O_ddr_user_addr <= IMAGE_BASE_ADDR_2;
                        'd3: O_ddr_user_addr <= IMAGE_BASE_ADDR_3;
                    endcase
                end
            else if(O_ddr_user_rd_en)
                O_ddr_user_addr <= O_ddr_user_addr + 'd8;
            else    
                O_ddr_user_addr <= O_ddr_user_addr;
    end

    
    assign O_video_out_rd_busy = S_state==RUN && !S_video_frame_start &&
        (S_start_burst || S_burst_left!=0);


    w128_d512_fifo U_w128_d512_fifo(
        .rst        ( S_fifo_rst          ),   

        .clkw       ( I_ddr_clk           ),     
        .we         ( S_fifo_write_enable ),
        .di         ( I_ddr_user_rd_data  ),
        .wrusedw    ( S_fifo_wr_num       ),
        .afull      (),
        .full_flag  ( S_fifo_full         ),
 
        .clkr       ( I_dsi_clk           ),
        .re         ( S_fifo_rd_en        ), 
        .dout       ( S_fifo_rd_data      ),  
        .rdusedw    (), 
        .valid      (),  
        .empty_flag ( S_fifo_emtpy        ),
        .aempty     ()
    );

    // Do not sample intentional frame clearing or the first two local
    // clocks after release. Global reset alone clears the sticky history.
    always @(posedge I_ddr_clk or posedge S_probe_reset) begin
        if(S_probe_reset)
            S_ddr_probe_armed <= 2'b00;
        else
            S_ddr_probe_armed <= {S_ddr_probe_armed[0],1'b1};
    end

    always @(posedge I_dsi_clk or posedge S_probe_reset) begin
        if(S_probe_reset)
            S_display_probe_armed <= 2'b00;
        else
            S_display_probe_armed <= {S_display_probe_armed[0],1'b1};
    end

    always @(posedge I_ddr_clk or negedge I_rst_n) begin
        if(!I_rst_n)
            O_ddr_fifo_overflow_sticky <= 1'b0;
        else if(S_ddr_probe_armed[1] && !S_fifo_rst && S_fifo_write_enable && S_fifo_full)
            O_ddr_fifo_overflow_sticky <= 1'b1;
    end

    always @(posedge I_dsi_clk or negedge I_rst_n) begin
        if(!I_rst_n)
            O_display_fifo_underflow_sticky <= 1'b0;
        else if(S_display_probe_armed[1] && !S_fifo_rst && S_fifo_rd_en && S_fifo_emtpy)
            O_display_fifo_underflow_sticky <= 1'b1;
    end


   always @(posedge I_dsi_clk or negedge I_rst_n) begin
       if(!I_rst_n)S_fifo_rd_cnt<=0;
       else if(I_video_rd_en)
           S_fifo_rd_cnt <= S_fifo_rd_cnt + 'd1;
       else
           S_fifo_rd_cnt <= 'd0;
   end

   assign S_fifo_rd_en = I_video_rd_en && (S_fifo_rd_cnt == 'd0)  ? 1'b1 :
                         I_video_rd_en && (S_fifo_rd_cnt == 'd5)  ? 1'b1 :
                         I_video_rd_en && (S_fifo_rd_cnt == 'd10) ? 1'b1 : 1'b0;

   always @(posedge I_dsi_clk or negedge I_rst_n) begin
       if(!I_rst_n)begin
           S_video_rd_en_1d<=0;S_fifo_rd_cnt_1d<=0;S_fifo_rd_data_1d<=0;
       end else begin
           S_video_rd_en_1d  <= I_video_rd_en;
           S_fifo_rd_cnt_1d  <= S_fifo_rd_cnt;
           S_fifo_rd_data_1d <= S_fifo_rd_data;
       end
   end

   always @(posedge I_dsi_clk or negedge I_rst_n) begin
       if(!I_rst_n)O_vdieo_data<=0;
       else if(S_video_rd_en_1d)
           begin
               case(S_fifo_rd_cnt_1d)
                   'd0: O_vdieo_data  <= S_fifo_rd_data[127:104];
                   'd1: O_vdieo_data  <= S_fifo_rd_data[103:80];
                   'd2: O_vdieo_data  <= S_fifo_rd_data[79:56];
                   'd3: O_vdieo_data  <= S_fifo_rd_data[55:32];
                   'd4: O_vdieo_data  <= S_fifo_rd_data[31:8];
                   'd5: O_vdieo_data  <= {S_fifo_rd_data_1d[7:0],S_fifo_rd_data[127:112]};
                   'd6: O_vdieo_data  <= S_fifo_rd_data[111:88];
                   'd7: O_vdieo_data  <= S_fifo_rd_data[87:64];
                   'd8: O_vdieo_data  <= S_fifo_rd_data[63:40];
                   'd9: O_vdieo_data  <= S_fifo_rd_data[39:16];
                   'd10: O_vdieo_data <= {S_fifo_rd_data_1d[15:0],S_fifo_rd_data[127:120]};
                   'd11: O_vdieo_data <= S_fifo_rd_data[119:96];
                   'd12: O_vdieo_data <= S_fifo_rd_data[95:72];
                   'd13: O_vdieo_data <= S_fifo_rd_data[71:48];
                   'd14: O_vdieo_data <= S_fifo_rd_data[47:24];
                   'd15: O_vdieo_data <= S_fifo_rd_data[23:0];
               endcase
           end
       else
           O_vdieo_data <= 'd0;
   end

    
endmodule
