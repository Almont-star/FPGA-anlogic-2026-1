module isp_top (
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
    input [2:0] I_probe,
    output [2:0] O_probe,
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
    output [4:0] O_noise_publish,
    output [799:0] O_noise_snapshot,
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
 
 
// The diagnostic source changes only at an input frame boundary.
wire [39:0] probe_raw;
wire probe_valid,probe_user,probe_last;
wire [9:0] probe_dest;
wire [2:0] probe_frame;
xt_sc520_probe_source u_probe_source (
    .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_select(I_probe),
    .I_tdata(I_tdata),.I_tvalid(I_tvalid),.I_tuser(I_tuser),.I_tlast(I_tlast),.I_tdest(I_tdest),
    .O_tdata(probe_raw),.O_tvalid(probe_valid),.O_tuser(probe_user),.O_tlast(probe_last),
    .O_tdest(probe_dest),.O_select(probe_frame)
);
assign O_probe=probe_frame;

// Filter same-phase RAW samples before black clipping and 4x prescale.
wire [39:0] S_denoise_tdata;
wire S_denoise_tvalid,S_denoise_tuser,S_denoise_tlast;
wire [9:0] S_denoise_tdest;
xt_raw_bayer_denoise_4 #(.WIDTH(1280)) u_raw_bayer_denoise (
    .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),
    .I_tdata(probe_raw),.I_tvalid(probe_valid),.I_tuser(probe_user),.I_tlast(probe_last),.I_tdest(probe_dest),
    .O_tdata(S_denoise_tdata),.O_tvalid(S_denoise_tvalid),.O_tuser(S_denoise_tuser),
    .O_tlast(S_denoise_tlast),.O_tdest(S_denoise_tdest)
);
wire [39:0] S_black_tdata;
wire S_black_tvalid, S_black_tuser, S_black_tlast;
wire [9:0] S_black_tdest;
xt_raw_blacklevel_tone #(.MODE(3), .BLACK_LEVEL(10'd64)) u_raw_blacklevel_tone (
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

// P5: suppress local RGB fluctuations before white balance and tone gain.
// T6/T7 keep this same pipeline but bypass its arithmetic for live A/B.
wire [95:0] pre_tone_data;
wire pre_tone_valid,pre_tone_user,pre_tone_last;
sc520_rgb_denoise_4 #(.WIDTH(1280),.HEIGHT(720),.RANGE(16)) u_pre_tone_denoise (
    .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),
    .I_bypass(probe_frame==3'd6 || probe_frame==3'd7),
    .I_tdata(m_aixs_tdata_96),.I_valid(m_aixs_tvalid),.I_user(m_aixs_tuser),.I_last(m_aixs_tlast),
    .O_tdata(pre_tone_data),.O_valid(pre_tone_valid),.O_user(pre_tone_user),.O_last(pre_tone_last)
);

awb #(
    .IMG_HEIGHT(720 ),
    .IMG_WIDTH (1280)
) u_awb (
    .I_clk   (axi4s_video_aclk),
    .I_rst_n (I_rst_n),
    .I_fixed_gain(probe_frame==3'd2 || probe_frame==3'd4 || probe_frame==3'd7),
    .I_tlast (pre_tone_last),
    .I_tuser (pre_tone_user),
    .I_tdata (pre_tone_data),
    .I_tvalid(pre_tone_valid),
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

wire [95:0] tone_O_tdata;
wire tone_O_tlast, tone_O_tuser, tone_O_tvalid;
xt_rgb_tone_96 #(.BYPASS(0)) u_rgb_tone (
    .I_clk(axi4s_video_aclk), .I_rst_n(I_rst_n),
    .I_tdata(awb_O_tdata), .I_tlast(awb_O_tlast), .I_tuser(awb_O_tuser), .I_tvalid(awb_O_tvalid),
    .O_tdata(tone_O_tdata), .O_tlast(tone_O_tlast), .O_tuser(tone_O_tuser), .O_tvalid(tone_O_tvalid)
);

// Mode 5 keeps the two tone registers but selects their unmodified RGB.
// It is a dark diagnostic reference, not an image-quality correction.
reg [95:0] untone_d0,untone_d1;
reg tone_bypass_frame,tone_bypass_d0,tone_bypass_d1;
wire tone_bypass_now=awb_O_tuser ? (probe_frame==3'd5):tone_bypass_frame;
always @(posedge axi4s_video_aclk) begin
    if(!I_rst_n) begin
        untone_d0<=0;untone_d1<=0;
        tone_bypass_frame<=0;tone_bypass_d0<=0;tone_bypass_d1<=0;
    end else begin
        if(awb_O_tuser) tone_bypass_frame<=probe_frame==3'd5;
        untone_d0<=awb_O_tvalid ? awb_O_tdata:96'd0;
        untone_d1<=untone_d0;
        tone_bypass_d0<=tone_bypass_now;tone_bypass_d1<=tone_bypass_d0;
    end
end
wire [95:0] probe_rgb;
wire probe_rgb_valid,probe_rgb_user,probe_rgb_last;
xt_sc520_probe_rgb u_probe_rgb (
    .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_select(probe_frame),
    .I_tdata(tone_bypass_d1 ? untone_d1:tone_O_tdata),
    .I_tvalid(tone_O_tvalid),.I_tuser(tone_O_tuser),.I_tlast(tone_O_tlast),
    .O_tdata(probe_rgb),.O_tvalid(probe_rgb_valid),.O_tuser(probe_rgb_user),.O_tlast(probe_rgb_last),.O_select()
);

xt_video_pipeline_96 #(.SC520_TIMING(1)) u_xt_video_pipeline_96(
    .I_clk(axi4s_video_aclk), .I_rst_n(I_rst_n), .I_mode(I_mode), .I_preset(I_preset), .I_style(I_style), .I_enhance(I_enhance),
    .I_tdata(probe_rgb), .I_tlast(probe_rgb_last), .I_tuser(probe_rgb_user), .I_tvalid(probe_rgb_valid),
    .O_tdata(xt_O_tdata), .O_tlast(xt_O_tlast), .O_tuser(xt_O_tuser), .O_tvalid(xt_O_tvalid),
    .O_mode_displayed(O_mode_displayed), .O_style_displayed(O_style_displayed), .O_enhance_active(O_enhance_active),
    .O_frame_done(O_frame_done), .O_target_valid(O_target_valid), .O_pixel_count(O_pixel_count), .O_roi_pixel_count(O_roi_pixel_count),
    .O_min_x(O_min_x), .O_max_x(O_max_x), .O_min_y(O_min_y), .O_max_y(O_max_y)
);



//data96_128 u_data96_128 (
//    .I_tdata(awb_O_tdata),
//    .O_tdata(awb_O_tdata_128)
//);
	
// Measurement taps do not alter the video stream.
sc520_temporal_roi #(.WIDTH(1280),.HEIGHT(720),.SAMPLE_BITS(10),
 .CHANNELS(1),.BAYER(1),.ROI_X(624),.ROI_Y(352)) u_noise_raw_center (
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_data(probe_raw),
 .I_valid(probe_valid),.I_user(probe_user),.I_last(probe_last),
 .O_publish(O_noise_publish[0]),.O_snapshot(O_noise_snapshot[0+:160])
);
sc520_temporal_roi #(.WIDTH(1280),.HEIGHT(720),.SAMPLE_BITS(10),
 .CHANNELS(1),.BAYER(1),.ROI_X(624),.ROI_Y(352)) u_noise_filtered_center (
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_data(S_denoise_tdata),
 .I_valid(S_denoise_tvalid),.I_user(S_denoise_tuser),.I_last(S_denoise_tlast),
 .O_publish(O_noise_publish[1]),.O_snapshot(O_noise_snapshot[160+:160])
);
sc520_temporal_roi #(.WIDTH(1280),.HEIGHT(720),.SAMPLE_BITS(10),
 .CHANNELS(1),.BAYER(1),.ROI_X(1216),.ROI_Y(352)) u_noise_raw_edge (
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_data(probe_raw),
 .I_valid(probe_valid),.I_user(probe_user),.I_last(probe_last),
 .O_publish(O_noise_publish[2]),.O_snapshot(O_noise_snapshot[320+:160])
);
sc520_temporal_roi #(.WIDTH(1280),.HEIGHT(720),.SAMPLE_BITS(8),
 .CHANNELS(3),.BAYER(0),.ROI_X(624),.ROI_Y(352)) u_noise_rgb_center (
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_data(probe_rgb),
 .I_valid(probe_rgb_valid),.I_user(probe_rgb_user),.I_last(probe_rgb_last),
 .O_publish(O_noise_publish[3]),.O_snapshot(O_noise_snapshot[480+:160])
);
sc520_temporal_roi #(.WIDTH(1280),.HEIGHT(720),.SAMPLE_BITS(8),
 .CHANNELS(3),.BAYER(0),.ROI_X(1216),.ROI_Y(352)) u_noise_rgb_edge (
 .I_clk(axi4s_video_aclk),.I_rst_n(I_rst_n),.I_data(probe_rgb),
 .I_valid(probe_rgb_valid),.I_user(probe_rgb_user),.I_last(probe_rgb_last),
 .O_publish(O_noise_publish[4]),.O_snapshot(O_noise_snapshot[640+:160])
);

endmodule
