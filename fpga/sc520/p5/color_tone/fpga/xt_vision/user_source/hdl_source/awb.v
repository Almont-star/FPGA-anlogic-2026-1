/*****************************************************************
Company : MiLianKe Electronic Technology Co., Ltd.
WebSite:https://www.milianke.com
TechWeb:https://www.uisrc.com
tmall-shop:https://milianke.tmall.com
jd-shop:https://milianke.jd.com
taobao-shop: https://milianke.taobao.com
Description: 
The reference demo provided by Milianke is only used for learning. 
We cannot ensure that the demo itself is free of bugs, so users 
should be responsible for the technical problems and consequences
caused by the use of their own products.
@Author      :   XiaoQingquan 
@Time        :   2024/10 
version:     :   
@Description :   在原基础上删去了一些赘余的代码，并且优化了时序，加入BRAM IP核，
                 让从除法器出来的每一个数据都可以对上相应的像素数据进行增益，使
                 得它的适用行更加广泛了。
*****************************************************************/
module awb  #(   
    parameter IMG_HEIGHT = 1080,
    parameter IMG_WIDTH  = 1920
) 
(
    input                   I_clk  ,
    input                   I_rst_n,
    input                   I_fixed_gain,


    input                   I_tlast  ,
    input                   I_tuser  ,
    input [95:0]            I_tdata  ,
    input                   I_tvalid , 
    output                  I_tready ,

    output                  O_tlast  ,
    output                  O_tuser  ,
    output [95:0]           O_tdata  ,
    output                  O_tvalid ,
    input                   O_tready
);

/*****************************************************************
                          RGB565תRGB888                                        
*****************************************************************/

    // //RGB565??????888
    // wire [4:0]  rgb565_r   = I_st_data[11+:5];
    // wire [5:0]  rgb565_g   = I_st_data[5+:6];
    // wire [4:0]  rgb565_b   = I_st_data[0+:5];
    
    // wire [23:0] rgb888     = {{rgb565_r[4:0],rgb565_r[2:0]},{rgb565_g[5:0],rgb565_g[1:0]},{rgb565_b[4:0],rgb565_b[2:0]}};
    
    // wire [7:0]  rgb888_r   = rgb888[16+:8];
    // wire [7:0]  rgb888_g   = rgb888[8+:8] ;
    // wire [7:0]  rgb888_b   = rgb888[0+:8] ;
    
  /*****************************************************************
                          中间信号                                        
*****************************************************************/


  reg         I_tvalid_r0,I_tvalid_r1;
  reg  [95:0] I_tdata_d0,I_tdata_d1;


    reg [31:0] sum_r[0:3], sum_g[0:3], sum_b[0:3];
    wire [95:0] data_d0;
    wire valid_d0, I_tuser_r0;
    reg I_tuser_r1;
    reg [95:0] data_d1;
    reg valid_d1;

    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            I_tdata_d0 <= 0;
            I_tdata_d1 <= 0;
            I_tvalid_r0 <= 0;
            I_tvalid_r1 <= 0;
        end else begin
            I_tdata_d0 <= I_tdata;
            I_tdata_d1 <= I_tdata_d0;
            I_tvalid_r0 <= I_tvalid;
            I_tvalid_r1 <= I_tvalid_r0;
        end
    end

    localparam integer FRAME_BEATS = IMG_WIDTH * IMG_HEIGHT / 4;
    localparam integer MIN_SAMPLES = (IMG_WIDTH * IMG_HEIGHT / 64 > 0) ?
                                     IMG_WIDTH * IMG_HEIGHT / 64 : 1;
    wire [7:0] sample_r[0:3], sample_g[0:3], sample_b[0:3];
    wire [9:0] sample_total[0:3];
    wire eligible[0:3];
    wire [7:0] stat_r[0:3], stat_g[0:3], stat_b[0:3];
    genvar lane;
    generate for (lane=0; lane<4; lane=lane+1) begin: frame_sample
        assign sample_r[lane] = I_tdata[lane*24+16+:8];
        assign sample_g[lane] = I_tdata[lane*24+8+:8];
        assign sample_b[lane] = I_tdata[lane*24+:8];
        assign sample_total[lane] = {2'b0,sample_r[lane]} +
                                   {2'b0,sample_g[lane]} + {2'b0,sample_b[lane]};
        // Exclude near-black and clipped pixels from the gray-world estimate.
        assign eligible[lane] = sample_total[lane] >= 24 &&
            sample_r[lane] <= 240 && sample_g[lane] <= 240 && sample_b[lane] <= 240;
        assign stat_r[lane] = eligible[lane] ? sample_r[lane] : 8'd0;
        assign stat_g[lane] = eligible[lane] ? sample_g[lane] : 8'd0;
        assign stat_b[lane] = eligible[lane] ? sample_b[lane] : 8'd0;
    end endgenerate
    wire [9:0] beat_r = {2'b0,stat_r[0]} + {2'b0,stat_r[1]} +
                       {2'b0,stat_r[2]} + {2'b0,stat_r[3]};
    wire [9:0] beat_g = {2'b0,stat_g[0]} + {2'b0,stat_g[1]} +
                       {2'b0,stat_g[2]} + {2'b0,stat_g[3]};
    wire [9:0] beat_b = {2'b0,stat_b[0]} + {2'b0,stat_b[1]} +
                       {2'b0,stat_b[2]} + {2'b0,stat_b[3]};
    wire [2:0] beat_samples = {2'b0,eligible[0]} + {2'b0,eligible[1]} +
                              {2'b0,eligible[2]} + {2'b0,eligible[3]};
    reg frame_seen;
    reg [31:0] frame_beats, sample_count;
    reg [31:0] snapshot_r, snapshot_g, snapshot_b;
    reg request_valid;
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            frame_seen <= 0;
            frame_beats <= 0;
            sample_count <= 0;
            sum_r[0] <= 0; sum_g[0] <= 0; sum_b[0] <= 0;
            snapshot_r <= 0; snapshot_g <= 0; snapshot_b <= 0;
            request_valid <= 0;
        end else begin
            request_valid <= 0;
            if (I_tuser) begin
                // Finalize the previous complete frame, never a scan prefix.
                if (frame_seen && frame_beats == FRAME_BEATS &&
                    sample_count >= MIN_SAMPLES && sum_r[0] != 0 &&
                    sum_g[0] != 0 && sum_b[0] != 0) begin
                    snapshot_r <= sum_r[0];
                    snapshot_g <= sum_g[0];
                    snapshot_b <= sum_b[0];
                    request_valid <= 1;
                end
                frame_seen <= 1;
                frame_beats <= I_tvalid ? 1 : 0;
                sample_count <= I_tvalid ? beat_samples : 0;
                sum_r[0] <= I_tvalid ? beat_r : 0;
                sum_g[0] <= I_tvalid ? beat_g : 0;
                sum_b[0] <= I_tvalid ? beat_b : 0;
            end else if (frame_seen && I_tvalid) begin
                // Saturation makes extra/missing beats invalidate the estimate.
                if (frame_beats <= FRAME_BEATS)
                    frame_beats <= frame_beats + 1'b1;
                sample_count <= sample_count + beat_samples;
                sum_r[0] <= sum_r[0] + beat_r;
                sum_g[0] <= sum_g[0] + beat_g;
                sum_b[0] <= sum_b[0] + beat_b;
            end
        end
    end

    wire [19:0] result_r, result_b;
    wire result_valid_r, result_valid_b;
    awb_gain_pipe div_gen_G_R_r1 (
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_valid(request_valid),
        .I_sum_g(snapshot_g), .I_denominator(snapshot_r),
        .O_gain(result_r), .O_valid(result_valid_r)
    );
    awb_gain_pipe divide_G_B_r1 (
        .I_clk(I_clk), .I_rst_n(I_rst_n), .I_valid(request_valid),
        .I_sum_g(snapshot_g), .I_denominator(snapshot_b),
        .O_gain(result_b), .O_valid(result_valid_b)
    );
    // The shared divider retains internal requests across reset. This local
    // tag clears them, so no pre-reset result can update a new camera session.
    reg [49:0] request_valid_tag;
    function [19:0] bounded_gain;
        input [19:0] value;
        begin
            if (value < 20'h08000) bounded_gain = 20'h08000;
            else if (value > 20'h40000) bounded_gain = 20'h40000;
            else bounded_gain = value;
        end
    endfunction
    function [19:0] approach_gain;
        input [19:0] current_gain, target_gain;
        begin
            if (target_gain >= current_gain)
                approach_gain = current_gain + ((target_gain-current_gain) >> 2);
            else approach_gain = current_gain - ((current_gain-target_gain) >> 2);
        end
    endfunction
    reg [19:0] candidate_r, candidate_b, selected_r, selected_b;
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            request_valid_tag <= 0;
            candidate_r <= 20'h10000;
            candidate_b <= 20'h10000;
            selected_r <= 20'h10000;
            selected_b <= 20'h10000;
        end else begin
            request_valid_tag <= {request_valid_tag[48:0],request_valid};
            if (result_valid_r && result_valid_b && request_valid_tag[49]) begin
                candidate_r <= approach_gain(candidate_r,bounded_gain(result_r));
                candidate_b <= approach_gain(candidate_b,bounded_gain(result_b));
            end
            if (I_tuser) begin
                selected_r <= (I_fixed_gain === 1'b1) ? 20'h10000 : candidate_r;
                selected_b <= (I_fixed_gain === 1'b1) ? 20'h10000 : candidate_b;
            end
        end
    end

    signal_delay #(
        .IMG_HEIGHT   (IMG_HEIGHT),
        .IMG_WIDTH    (IMG_WIDTH ),
        .DATA_WIDTH   (96  ),
        .DELAY_CYCLE  (50)
    )signal_delay_d (
        /*input                       */ .I_clk  (I_clk  ),
        /*input                       */ .I_rst_n(I_rst_n),
        /*input                       */ .I_tuser(I_tuser),  //synthesis keep 
        /*input  wire                 */ .I_valid(I_tvalid_r1),  //synthesis keep 
        /*input  wire [DATA_WIDTH-1:0]*/ .I_data (I_tdata_d1 ),   //synthesis keep 
        /*output wire                 */ .O_valid(valid_d0   ),  //synthesis keep 
        /*output wire [DATA_WIDTH-1:0]*/ .O_data (data_d0    ),   //synthesis keep 
        /*output wire                 */ .O_tuser(I_tuser_r0 )
    );

    

/*****************************************************************
                            ��������                                      
*****************************************************************/

    reg  [19:0]   in_r_r1;
    reg  [19:0]   in_b_r1;
    // The BRAM's first output word and SOF are sampled together into
    // data_d1. Update here, one clock before that word reaches the multipliers.
    // Old-frame tail pixels therefore retain the old pair of gains.
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            in_r_r1 <= 20'h10000;
            in_b_r1 <= 20'h10000;
        end else if (I_tuser_r0) begin
            in_r_r1 <= selected_r;
            in_b_r1 <= selected_b;
        end
    end

    ////信号同步
    always @(posedge I_clk or negedge I_rst_n) begin
      if (!I_rst_n) begin
          valid_d1 <= 0;
          data_d1  <= 0;
          I_tuser_r1 <= 0;
      end else begin
          valid_d1 <= valid_d0;
          data_d1  <= data_d0 ;
          I_tuser_r1 <= I_tuser_r0;
      end
    end
/*****************************************************************
                           ��������                                       
*****************************************************************/

    reg [27:0] R_new_r1;
    reg [27:0] G_new_r1;
    reg [27:0] B_new_r1;

    reg [27:0] R_new_r2;
    reg [27:0] G_new_r2;
    reg [27:0] B_new_r2;

    reg [27:0] R_new_r3;
    reg [27:0] G_new_r3;
    reg [27:0] B_new_r3;

    reg [27:0] R_new_r4;
    reg [27:0] G_new_r4;
    reg [27:0] B_new_r4;


    wire   [7:0] rgb888_r_d1[0:3];
    wire   [7:0] rgb888_g_d1[0:3];
    wire   [7:0] rgb888_b_d1[0:3];

    assign  rgb888_r_d1[0] = data_d1[16+:8];
    assign  rgb888_g_d1[0] = data_d1[8+:8];
    assign  rgb888_b_d1[0] = data_d1[0+:8];

    assign  rgb888_r_d1[1] = data_d1[40+:8];
    assign  rgb888_g_d1[1] = data_d1[32+:8];
    assign  rgb888_b_d1[1] = data_d1[24+:8];

    assign  rgb888_r_d1[2] = data_d1[64+:8];
    assign  rgb888_g_d1[2] = data_d1[56+:8];
    assign  rgb888_b_d1[2] = data_d1[48+:8];

    assign  rgb888_r_d1[3] = data_d1[88+:8];
    assign  rgb888_g_d1[3] = data_d1[80+:8];
    assign  rgb888_b_d1[3] = data_d1[72+:8];
    always @(posedge I_clk or negedge I_rst_n)begin 
        if(!I_rst_n)begin
            R_new_r1 <= 0;
            G_new_r1 <= 0;
            B_new_r1 <= 0;

            R_new_r2 <= 0;
            G_new_r2 <= 0;
            B_new_r2 <= 0;

            R_new_r3 <= 0;
            G_new_r3 <= 0;
            B_new_r3 <= 0;

            R_new_r4 <= 0;
            G_new_r4 <= 0;
            B_new_r4 <= 0;
        end
        else if(valid_d1) begin
            R_new_r1 <= in_r_r1 * rgb888_r_d1[0];
            G_new_r1 <=           rgb888_g_d1[0];
            B_new_r1 <= in_b_r1 * rgb888_b_d1[0];

            R_new_r2 <= in_r_r1 * rgb888_r_d1[1];
            G_new_r2 <=           rgb888_g_d1[1];
            B_new_r2 <= in_b_r1 * rgb888_b_d1[1];

            R_new_r3 <= in_r_r1 * rgb888_r_d1[2];
            G_new_r3 <=           rgb888_g_d1[2];
            B_new_r3 <= in_b_r1 * rgb888_b_d1[2];

            R_new_r4 <= in_r_r1 * rgb888_r_d1[3];
            G_new_r4 <=           rgb888_g_d1[3];
            B_new_r4 <= in_b_r1 * rgb888_b_d1[3];
        end
    end

/*****************************************************************
                            �������???                                      
*****************************************************************/

    wire [7:0] R_new_x1;
    wire [7:0] G_new_x1;
    wire [7:0] B_new_x1;

    wire [7:0] R_new_x2;
    wire [7:0] G_new_x2;
    wire [7:0] B_new_x2;

    wire [7:0] R_new_x3;
    wire [7:0] G_new_x3;
    wire [7:0] B_new_x3;

    wire [7:0] R_new_x4;
    wire [7:0] G_new_x4;
    wire [7:0] B_new_x4;

    assign R_new_x1 = (R_new_r1[27:24])?255:R_new_r1[23:16];
    assign G_new_x1 =  G_new_r1;
    assign B_new_x1 = (B_new_r1[27:24])?255:B_new_r1[23:16];

    assign R_new_x2 = (R_new_r2[27:24])?255:R_new_r2[23:16];
    assign G_new_x2 =  G_new_r2;
    assign B_new_x2 = (B_new_r2[27:24])?255:B_new_r2[23:16];

    assign R_new_x3 = (R_new_r3[27:24])?255:R_new_r3[23:16];
    assign G_new_x3 =  G_new_r3;
    assign B_new_x3 = (B_new_r3[27:24])?255:B_new_r3[23:16];

    assign R_new_x4 = (R_new_r4[27:24])?255:R_new_r4[23:16];
    assign G_new_x4 =  G_new_r4;
    assign B_new_x4 = (B_new_r4[27:24])?255:B_new_r4[23:16];
/*****************************************************************
                           ͬ���ź�                                       
*****************************************************************/

    reg valid_d2,I_tuser_r2;
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            valid_d2 <= 0;
            I_tuser_r2 <= 0;
        end
        else begin
            valid_d2 <= valid_d1;
            I_tuser_r2 <= I_tuser_r1;
        end
    end


    assign  O_tlast  = (valid_d1 == 0) && (valid_d2 == 1);   
    assign  O_tuser  = I_tuser ;   
    assign  O_tvalid = valid_d2;

    assign  O_tdata = O_tvalid?{R_new_x4,G_new_x4,B_new_x4,
                       R_new_x3,G_new_x3,B_new_x3,
                       R_new_x2,G_new_x2,B_new_x2,
                       R_new_x1,G_new_x1,B_new_x1}:0;
    // assign O_t_data = {R_new[7-:5],G_new[7-:6],B_new[7-:5]};
    assign  I_tready = O_tready;
 
endmodule



