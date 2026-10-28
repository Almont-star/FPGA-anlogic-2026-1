module isp_top (
    output wire O_luma_publish, O_luma_valid,
    output wire [7:0] O_luma_mean,
    output wire [95:0] O_ai_rgb,
    output wire O_ai_valid, O_ai_sof, O_ai_eol,
    input 			axi4s_video_aclk,
    input 			I_rst_n			,
    input 			I_tlast			,
    input 			I_tuser			,
    input [39:0] 	I_tdata			,
    input 			I_tvalid		,
    input [9:0] 	I_tdest			,
    input 			O_tready		,
    input [1:0] 	I_mode			,
    input [1:0] 	I_preset		,
    input [2:0] I_style,
    input I_enhance,
    output [1:0] O_mode_displayed,
    output [2:0] O_style_displayed,
    output O_enhance_active,
    output [127:0] 	O_tdata			,
    output 			O_tlast			,
    output 			O_tuser			,
    output 			O_tvalid		,
    output 			I_tready,
    output 			O_frame_done,
    output 			O_target_valid,
    output [19:0]	O_pixel_count,
    output [19:0]	O_roi_pixel_count,
    output [11:0]	O_min_x,
    output [11:0]	O_max_x,
    output [11:0]	O_min_y,
    output [11:0]	O_max_y
);
 
wire         m_aixs_tvalid;  //synthesis keep 
  wire [127:0] m_aixs_tdata;  //synthesis keep 
  wire         m_aixs_tuser;  //synthesis keep 
  wire         m_aixs_tlast;  //synthesis keep 
  wire         m_aixs_tready;  //synthesis keep 
  
  wire [ 95:0] m_aixs_tdata_96;  //synthesis keep 


  wire         awb_O_tlast;  //synthesis keep 
  wire         awb_O_tuser;  //synthesis keep 
  wire [ 95:0] awb_O_tdata;  //synthesis keep 
  wire         awb_O_tvalid;  //synthesis keep 
  wire         awb_O_tready;  //synthesis keep 
  wire [95:0]  xt_O_tdata;
  wire         xt_O_tlast;
  wire         xt_O_tuser;
  wire         xt_O_tvalid;

  wire         awb_O_tuser_128;  //synthesis keep 
  wire         awb_O_tvalid_128;  //synthesis keep 
  wire [127:0] awb_O_tdata_128;  //synthesis keep 

  assign O_ai_rgb=awb_O_tdata;
  assign O_ai_valid=awb_O_tvalid;
  assign O_ai_sof=awb_O_tuser;
  assign O_ai_eol=awb_O_tlast;
  assign awb_O_tready = O_tready;
  assign O_tdata  = awb_O_tdata_128;
  assign O_tlast  = awb_O_tlast    ;
  assign O_tuser  = awb_O_tuser_128    ;
  assign O_tvalid = awb_O_tvalid_128   ;
  
  //assign m_aixs_tready = O_tready;
  //assign O_tdata  = m_aixs_tdata;
  //assign O_tlast  = m_aixs_tlast    ;
  //assign O_tuser  = m_aixs_tuser    ;
  //assign O_tvalid = m_aixs_tvalid   ;
 
 
// Candidates share the same two-clock front filter, then two-clock mild tone.
wire [39:0] S_denoise_tdata;
wire S_denoise_tvalid, S_denoise_tuser, S_denoise_tlast;
wire [9:0] S_denoise_tdest;
xt_raw_horizontal_denoise_4 #(.BYPASS(0), .RANGE(8)) u_raw_horizontal_denoise (
    .I_clk(axi4s_video_aclk), .I_rst_n(I_rst_n),
    .I_tdata(I_tdata), .I_tvalid(I_tvalid), .I_tuser(I_tuser),
    .I_tlast(I_tlast), .I_tdest(I_tdest),
    .O_tdata(S_denoise_tdata), .O_tvalid(S_denoise_tvalid), .O_tuser(S_denoise_tuser),
    .O_tlast(S_denoise_tlast), .O_tdest(S_denoise_tdest)
);

wire [39:0] S_black_tdata;
wire S_black_tvalid, S_black_tuser, S_black_tlast;
wire [9:0] S_black_tdest;
xt_raw_blacklevel_tone #(.MODE(2), .BLACK_LEVEL(10'd64)) u_raw_blacklevel_tone (
    .I_clk(axi4s_video_aclk), .I_rst_n(I_rst_n),
    .I_tdata(S_denoise_tdata), .I_tvalid(S_denoise_tvalid), .I_tuser(S_denoise_tuser),
    .I_tlast(S_denoise_tlast), .I_tdest(S_denoise_tdest),
    .O_tdata(S_black_tdata), .O_tvalid(S_black_tvalid), .O_tuser(S_black_tuser),
    .O_tlast(S_black_tlast), .O_tdest(S_black_tdest)
);

demosaic #(
    .IMG_HEIGHT          (720 ), // 图像高度
    .IMG_WIDTH           (1280), // 图像宽度
    .data_complete_delay (50  ),
    .BAYER_MODE          ("BGGR")
)
u_demosaic
(
    .I_clk   			(axi4s_video_aclk)	,   // 时钟信号
    .I_rst_n 			(I_rst_n)	,   // 复位信号，低有效
    .axi4s_video_tdata 	(S_black_tdata)	,  // AXI4-Stream视频数据
    .axi4s_video_tdest 	(S_black_tdest)	,
    .axi4s_video_tlast 	(S_black_tlast)	,  // 行结束信号
    .axi4s_video_tvalid	(S_black_tvalid)	,  // 数据有效信号
    .axi4s_video_tuser 	(S_black_tuser)	,  // 帧开始信号
    .axi4s_video_tready	(I_tready)	,  // 从模块准备好接受数据
    .O_tlast  			(m_aixs_tlast)	,  // 输出行结束信号
    .O_tuser  			(m_aixs_tuser)	,  // 输出帧开始信号
    .O_tdata  			(m_aixs_tdata)	,  // 输出数据
    .O_tvalid 			(m_aixs_tvalid)	,  // 输出数据有效信号
    .O_tready   		(m_aixs_tready)	   // 输出数据准备好信号
);
 
data128_96 u_data128_96 (
    .I_tdata(m_aixs_tdata),
    .O_tdata(m_aixs_tdata_96)
);

xt_luma_meter_96 u_ext_luma(
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),
 .I_sof(m_aixs_tuser),.I_valid(m_aixs_tvalid),.I_error(1'b0),.I_rgb(m_aixs_tdata_96),
 .O_publish(O_luma_publish),.O_valid(O_luma_valid),.O_mean(O_luma_mean));

awb #(
    .IMG_HEIGHT(720 ),
    .IMG_WIDTH (1280)
) u_awb (
    .I_clk   (axi4s_video_aclk),
    .I_rst_n (I_rst_n),
    .I_tlast (m_aixs_tlast),
    .I_tuser (m_aixs_tuser),
    .I_tdata (m_aixs_tdata_96),
    .I_tvalid(m_aixs_tvalid),
    .I_tready(m_aixs_tready),
    .O_tlast (awb_O_tlast ),
    .O_tuser (awb_O_tuser ),
    .O_tdata (awb_O_tdata ),
    .O_tvalid(awb_O_tvalid),
    .O_tready(awb_O_tready)
);

    data_96bit_to_128bit u_data_96bit_to_128bit(
        .I_clk              ( axi4s_video_aclk  ),
        .I_rst_n            ( I_rst_n           ),
	
		.I_96b_frame_start  ( xt_O_tuser	    ),
		.I_96b_valid        ( xt_O_tvalid 		),
		.I_96b_data         ( xt_O_tdata		),
	
        .O_128b_frame_start ( awb_O_tuser_128  	),
        .O_128b_valid       ( awb_O_tvalid_128 	),
        .O_128b_data        ( awb_O_tdata_128  	)
    );

xt_video_pipeline_96 u_xt_video_pipeline_96(
    .I_clk(axi4s_video_aclk), .I_rst_n(I_rst_n), .I_mode(I_mode), .I_preset(I_preset), .I_style(I_style), .I_enhance(I_enhance),
    .I_tdata(awb_O_tdata), .I_tlast(awb_O_tlast), .I_tuser(awb_O_tuser), .I_tvalid(awb_O_tvalid),
    .O_tdata(xt_O_tdata), .O_tlast(xt_O_tlast), .O_tuser(xt_O_tuser), .O_tvalid(xt_O_tvalid),
    .O_mode_displayed(O_mode_displayed), .O_style_displayed(O_style_displayed), .O_enhance_active(O_enhance_active),
    .O_frame_done(O_frame_done), .O_target_valid(O_target_valid), .O_pixel_count(O_pixel_count), .O_roi_pixel_count(O_roi_pixel_count),
    .O_min_x(O_min_x), .O_max_x(O_max_x), .O_min_y(O_min_y), .O_max_y(O_max_y)
);



//data96_128 u_data96_128 (
//    .I_tdata(awb_O_tdata),
//    .O_tdata(awb_O_tdata_128)
//);
	
endmodule
