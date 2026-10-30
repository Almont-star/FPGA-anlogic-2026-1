

module design_top_wrapper (
    output wire [7:0] O_link_data,
    output wire O_link_req,
    input wire I_link_ack, I_link_return,
    input wire        I_sys_clk,
    input wire        I_rst_n,
      
    output wire       O_cam_scl,
    inout  wire       IO_cam_sda,
    output wire       O_cam_24m,
    output wire       O_cam_rst,
      
    inout wire [1:0]  I_button,
    input wire [3:0]  I_key_n,
    input wire I_sw1,I_sw4,
    output wire [3:0] O_led,
    output wire       O_buzzer_n,

    output wire       O_screen_pwm,
    output wire       O_tmds_ch0_p,
    output wire       O_tmds_ch1_p,
    output wire       O_tmds_ch2_p,
    output wire       O_tmds_clk_p,

    inout wire        IO_rx_clk_pad_n, 
    inout wire        IO_rx_clk_pad_p, 
    inout wire[3:0]   IO_rx_data_pad_n,
    inout wire[3:0]   IO_rx_data_pad_p,

    output wire[12:0] ddr_addr,
    output wire[ 1:0] ddr_ba,
    output wire[ 0:0] ddr_cke,
    output wire[ 0:0] ddr_odt,
    output wire[ 0:0] ddr_cs_n,
    output wire       ddr_ras_n,
    output wire       ddr_cas_n,
    output wire       ddr_we_n,
    output wire[ 0:0] ddr_ck_p,
    output wire[ 0:0] ddr_ck_n,
    inout wire[1:0]   ddr_dm,
    inout wire[15:0]  ddr_dq,
    inout wire[1:0]   ddr_dqs_p,
    inout wire[1:0]   ddr_dqs_n   
);


    wire        	S_100m_clk;
    wire        	S_24m_clk;
    wire        	S_aux_50m_clk;
	wire        	S_10m_clk;
		
	wire        	S_pll_lock;
    wire        	S_rst_n;
	
	wire [15:0] 	S_ae;
    wire [15:0] 	S_ag;
    wire 			S_cam_cfg_done;
    wire S_cam_cfg_error;
    wire 			S_ae_cfg_done;
    wire 			S_ae_req; 
	
	wire        	S_csi_rx_clk;  
    wire        	S_hs_rx_valid;  
    wire[15:0]  	S_hs_rx_data;   
	wire[1:0]   	S_lane_error;
	
	wire        	S_csi_frame_start;       
	wire        	S_csi_frame_end;         
	wire        	S_csi_valid;             
	wire[31:0]  	S_csi_data;  
		
	wire        	S_raw10_frame_start; 
	wire        	S_raw10_frame_end;   
	wire        	S_raw10_valid;       
	wire [39:0] 	S_raw10_data;
		
	wire 			S_axis_tlast;  
	wire 			S_axis_tuser;  
	wire [39:0]		S_axis_tdata;  
	wire 			S_axis_tvalid; 
	
	wire [39:0]		S_raw_tdata ;
	wire			S_raw_tlast ;
	wire 			S_raw_tvalid;
	wire 			S_raw_tuser ;
	
	wire			S_ISP_O_tready;
	wire [127:0]	S_ISP_O_tdata ;
	wire 			S_ISP_O_tlast ;
	wire 			S_ISP_O_tuser ;
	wire 			S_ISP_O_tvalid; 
	wire        S_frame_done;
	wire        S_target_valid;
	wire [19:0] S_pixel_count, S_roi_pixel_count;
	wire [11:0] S_target_min_x, S_target_max_x, S_target_min_y, S_target_max_y;
	wire [3:0]  S_key_press;
    wire [3:0] S_display_key_press,S_alternate_key_press;
    wire [1:0] S_switch_stable;
    wire [2:0] S_style_active,S_style_requested,S_style_displayed;
    wire [1:0] S_mode_requested,S_mode_displayed;
    wire S_enhance_active;
	wire [1:0]  S_mode_active, S_threshold_preset;
	wire        S_armed, S_clear_count, S_detected, S_motion, S_intrusion;
	wire        S_alarm_active;
	wire [15:0] S_alarm_count;
	// Frame-level ISP-to-HDMI metadata mailbox.  HDMI consumes only this stable snapshot.
	wire        S_meta_valid;
	wire [76:0] S_meta_hdmi;
	reg S_meta_publish_d1, S_meta_publish_d2;
	

    wire        S_ddr_clk;
    wire        S_hdmi_pixel_clk;
    wire        S_hdmi_serial_clk;
    wire        S_hdmi_rst_n;
    wire        S_video_out_rst_n;


    wire        S_vi_128b_frame_start;
    wire        S_vi_128b_valid;      
    wire[127:0] S_vi_128b_data;    
    
    wire        S_video_out_rd_busy;
    wire        S_video_in_wr_busy; 
    wire[1:0]   S_video_out_rp;     

    wire        S_ddr_user_wr_en;       
    wire        S_ddr_user_rd_en;       
    wire[24:0]  S_ddr_user_addr;        
    wire[127:0] S_ddr_user_wr_data;     
    wire        S_ddr_user_ready;       
    wire        S_ddr_user_rd_valid;    
    wire[127:0] S_ddr_user_rd_data;     

    wire        S_vi_ddr_wr_en;   
    wire[24:0]  S_vi_ddr_wr_addr; 
    wire[127:0] S_vi_ddr_wr_data;
    wire        S_vi_ddr_wr_ready;

    wire        S_vo_ddr_rd_en;   
    wire[24:0]  S_vo_ddr_rd_addr; 
    wire        S_vo_ddr_rd_ready;
    wire        S_vo_dbg_fifo_rst;
    wire        S_vo_dbg_ddr_rd_valid;
    wire        S_vo_dbg_fifo_rd_en;
    wire        S_vo_dbg_fifo_empty;

    wire        S_init_calib_complete; 
    wire[24:0]  S_mc_app_addr;          
    wire[2:0]   S_mc_app_cmd;           
    wire        S_mc_app_en;            
    wire[127:0] S_mc_app_wdf_data;      
    wire        S_mc_app_wdf_end;       
    wire[15:0]  S_mc_app_wdf_mask;      
    wire        S_mc_app_wdf_wren;      
    wire[127:0] S_mc_app_rd_data;       
    wire        S_mc_app_rd_data_end;   
    wire        S_mc_app_rd_data_valid; 
    wire        S_mc_app_rdy;           
    wire        S_mc_app_wdf_rdy;       
    wire        S_mc_dbg_fifo_afull;
    wire        S_mc_dbg_app_rdy;
    wire        S_mc_dbg_wdf_rdy;
    wire        S_mc_dbg_cmd_pop;

    wire        S_hdmi_vsync;
    wire        S_hdmi_hsync;
    wire        S_hdmi_de;
    wire        S_hdmi_user;
    wire        S_hdmi_last;
    wire        S_video_out_vsync;
    wire        S_hdmi_window_rd_en;
    wire        S_hdmi_out_vsync;
    wire        S_hdmi_out_hsync;
    wire        S_hdmi_out_de;
    wire[23:0]  S_hdmi_out_data;
    wire S_detail_vsync,S_detail_hsync,S_detail_de;
    wire [23:0] S_detail_data;
    wire S_diag_vsync,S_diag_hsync,S_diag_de;
    wire [23:0] S_diag_data;
    reg [76:0] S_detail_meta;
    reg S_detail_vs_d;
	wire        S_xt_hdmi_vsync, S_xt_hdmi_hsync, S_xt_hdmi_de;
	wire[23:0]  S_xt_hdmi_data;

    wire[23:0]  S_video_rd_data;
    reg         S_dbg_raw_seen;
    reg         S_dbg_isp_seen;
    reg         S_dbg_ddr_wr_seen;
    reg         S_dbg_ddr_rd_seen;
    reg         S_dbg_cam_cfg_seen;
    reg         S_dbg_hs_seen;
    reg         S_dbg_csi_seen;
    reg         S_dbg_raw10_seen;
    reg         S_dbg_isp_fs_seen;
    reg         S_dbg_isp_valid_seen;
    reg         S_dbg_ddr_req_seen;
    reg         S_dbg_ddr_ready_seen;
    reg [1:0]   S_dbg_raw_seen_sync;
    reg [1:0]   S_dbg_isp_seen_sync;
    reg [1:0]   S_dbg_ddr_wr_seen_sync;
    reg [1:0]   S_dbg_ddr_rd_seen_sync;
    reg [1:0]   S_dbg_cam_cfg_seen_sync;
    reg [1:0]   S_dbg_hs_seen_sync;
    reg [1:0]   S_dbg_csi_seen_sync;
    reg [1:0]   S_dbg_raw10_seen_sync;
    reg [1:0]   S_dbg_isp_fs_seen_sync;
    reg [1:0]   S_dbg_isp_valid_seen_sync;
    reg [1:0]   S_dbg_ddr_req_seen_sync;
    reg [1:0]   S_dbg_ddr_ready_seen_sync;
    reg         S_dbg_video_nonzero_seen;
    reg         S_dbg_rd_req_seen;
    reg         S_dbg_rd_valid_seen;
    reg         S_dbg_rd_nonzero_seen;
    reg [1:0]   S_dbg_rd_req_seen_sync;
    reg [1:0]   S_dbg_rd_valid_seen_sync;
    reg [1:0]   S_dbg_rd_nonzero_seen_sync;
    reg         S_dbg_mc_init_seen;
    reg         S_dbg_mc_app_rdy_seen;
    reg         S_dbg_mc_wdf_rdy_seen;
    reg         S_dbg_mc_cmd_pop_seen;
    reg [1:0]   S_dbg_mc_init_seen_sync;
    reg [1:0]   S_dbg_mc_app_rdy_seen_sync;
    reg [1:0]   S_dbg_mc_wdf_rdy_seen_sync;
    reg [1:0]   S_dbg_mc_cmd_pop_seen_sync;
    wire[3:0]   S_hdmi_debug_status;
    wire        S_lane_error_any;


    assign O_screen_pwm = 1'b1;
    assign S_video_out_vsync = ~S_hdmi_vsync;
	
	
    assign S_rst_n 		= S_pll_lock;
    assign S_hdmi_rst_n = S_pll_lock;

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_raw_seen <= 1'b0;
        else if(S_raw10_frame_start | S_axis_tvalid)
            S_dbg_raw_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_isp_seen <= 1'b0;
        else if(S_ISP_O_tuser | S_ISP_O_tvalid)
            S_dbg_isp_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_ddr_wr_seen <= 1'b0;
        else if(S_vi_ddr_wr_en)
            S_dbg_ddr_wr_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_ddr_rd_seen <= 1'b0;
        else if(S_ddr_user_rd_valid)
            S_dbg_ddr_rd_seen <= 1'b1;
    end

    always @(posedge S_24m_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_cam_cfg_seen <= 1'b0;
        else if(S_cam_cfg_done)
            S_dbg_cam_cfg_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_hs_seen <= 1'b0;
        else if(S_hs_rx_valid)
            S_dbg_hs_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_csi_seen <= 1'b0;
        else if(S_csi_frame_start | S_csi_valid)
            S_dbg_csi_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_raw10_seen <= 1'b0;
        else if(S_raw10_frame_start | S_raw10_valid)
            S_dbg_raw10_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_isp_fs_seen <= 1'b0;
        else if(S_ISP_O_tuser)
            S_dbg_isp_fs_seen <= 1'b1;
    end

    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_isp_valid_seen <= 1'b0;
        else if(S_ISP_O_tvalid)
            S_dbg_isp_valid_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_ddr_req_seen <= 1'b0;
        else if(S_vi_ddr_wr_en)
            S_dbg_ddr_req_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_ddr_ready_seen <= 1'b0;
        else if(S_ddr_user_ready)
            S_dbg_ddr_ready_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_video_out_rst_n) begin
        if(!S_video_out_rst_n)
            S_dbg_rd_req_seen <= 1'b0;
        else if(S_video_out_vsync)
            S_dbg_rd_req_seen <= 1'b0;
        else if(S_vo_ddr_rd_en)
            S_dbg_rd_req_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_video_out_rst_n) begin
        if(!S_video_out_rst_n)
            S_dbg_rd_valid_seen <= 1'b0;
        else if(S_video_out_vsync)
            S_dbg_rd_valid_seen <= 1'b0;
        else if(S_ddr_user_rd_valid)
            S_dbg_rd_valid_seen <= 1'b1;
    end

    always @(posedge S_hdmi_pixel_clk or negedge S_video_out_rst_n) begin
        if(!S_video_out_rst_n)
            S_dbg_rd_nonzero_seen <= 1'b0;
        else if(S_video_out_vsync)
            S_dbg_rd_nonzero_seen <= 1'b0;
        else if(S_hdmi_window_rd_en && (S_video_rd_data != 24'd0))
            S_dbg_rd_nonzero_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_mc_init_seen <= 1'b0;
        else if(S_init_calib_complete)
            S_dbg_mc_init_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_mc_app_rdy_seen <= 1'b0;
        else if(S_mc_dbg_app_rdy)
            S_dbg_mc_app_rdy_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_mc_wdf_rdy_seen <= 1'b0;
        else if(S_mc_dbg_wdf_rdy)
            S_dbg_mc_wdf_rdy_seen <= 1'b1;
    end

    always @(posedge S_ddr_clk or negedge S_rst_n) begin
        if(!S_rst_n)
            S_dbg_mc_cmd_pop_seen <= 1'b0;
        else if(S_mc_dbg_cmd_pop)
            S_dbg_mc_cmd_pop_seen <= 1'b1;
    end

    always @(posedge S_hdmi_pixel_clk or negedge S_hdmi_rst_n) begin
        if(!S_hdmi_rst_n) begin
            S_dbg_cam_cfg_seen_sync <= 2'b00;
            S_dbg_hs_seen_sync      <= 2'b00;
            S_dbg_csi_seen_sync     <= 2'b00;
            S_dbg_raw10_seen_sync   <= 2'b00;
            S_dbg_raw_seen_sync    <= 2'b00;
            S_dbg_isp_seen_sync    <= 2'b00;
            S_dbg_ddr_wr_seen_sync <= 2'b00;
            S_dbg_ddr_rd_seen_sync <= 2'b00;
            S_dbg_isp_fs_seen_sync  <= 2'b00;
            S_dbg_isp_valid_seen_sync <= 2'b00;
            S_dbg_ddr_req_seen_sync <= 2'b00;
            S_dbg_ddr_ready_seen_sync <= 2'b00;
            S_dbg_video_nonzero_seen <= 1'b0;
            S_dbg_rd_req_seen_sync <= 2'b00;
            S_dbg_rd_valid_seen_sync <= 2'b00;
            S_dbg_rd_nonzero_seen_sync <= 2'b00;
            S_dbg_mc_init_seen_sync <= 2'b00;
            S_dbg_mc_app_rdy_seen_sync <= 2'b00;
            S_dbg_mc_wdf_rdy_seen_sync <= 2'b00;
            S_dbg_mc_cmd_pop_seen_sync <= 2'b00;
        end
        else begin
            S_dbg_cam_cfg_seen_sync <= {S_dbg_cam_cfg_seen_sync[0], S_dbg_cam_cfg_seen};
            S_dbg_hs_seen_sync      <= {S_dbg_hs_seen_sync[0],      S_dbg_hs_seen};
            S_dbg_csi_seen_sync     <= {S_dbg_csi_seen_sync[0],     S_dbg_csi_seen};
            S_dbg_raw10_seen_sync   <= {S_dbg_raw10_seen_sync[0],   S_dbg_raw10_seen};
            S_dbg_raw_seen_sync    <= {S_dbg_raw_seen_sync[0],    S_dbg_raw_seen};
            S_dbg_isp_seen_sync    <= {S_dbg_isp_seen_sync[0],    S_dbg_isp_seen};
            S_dbg_ddr_wr_seen_sync <= {S_dbg_ddr_wr_seen_sync[0], S_dbg_ddr_wr_seen};
            S_dbg_ddr_rd_seen_sync <= {S_dbg_ddr_rd_seen_sync[0], S_dbg_ddr_rd_seen};
            S_dbg_isp_fs_seen_sync  <= {S_dbg_isp_fs_seen_sync[0],  S_dbg_isp_fs_seen};
            S_dbg_isp_valid_seen_sync <= {S_dbg_isp_valid_seen_sync[0], S_dbg_isp_valid_seen};
            S_dbg_ddr_req_seen_sync <= {S_dbg_ddr_req_seen_sync[0], S_dbg_ddr_req_seen};
            S_dbg_ddr_ready_seen_sync <= {S_dbg_ddr_ready_seen_sync[0], S_dbg_ddr_ready_seen};
            S_dbg_rd_req_seen_sync <= {S_dbg_rd_req_seen_sync[0], S_dbg_rd_req_seen};
            S_dbg_rd_valid_seen_sync <= {S_dbg_rd_valid_seen_sync[0], S_dbg_rd_valid_seen};
            S_dbg_rd_nonzero_seen_sync <= {S_dbg_rd_nonzero_seen_sync[0], S_dbg_rd_nonzero_seen};
            S_dbg_mc_init_seen_sync <= {S_dbg_mc_init_seen_sync[0], S_dbg_mc_init_seen};
            S_dbg_mc_app_rdy_seen_sync <= {S_dbg_mc_app_rdy_seen_sync[0], S_dbg_mc_app_rdy_seen};
            S_dbg_mc_wdf_rdy_seen_sync <= {S_dbg_mc_wdf_rdy_seen_sync[0], S_dbg_mc_wdf_rdy_seen};
            S_dbg_mc_cmd_pop_seen_sync <= {S_dbg_mc_cmd_pop_seen_sync[0], S_dbg_mc_cmd_pop_seen};
            if(S_hdmi_window_rd_en && (S_video_rd_data != 24'd0))
                S_dbg_video_nonzero_seen <= 1'b1;
        end
    end

    assign S_lane_error_any = |S_lane_error;

    assign S_vo_dbg_fifo_rst = 1'b0;
    assign S_vo_dbg_ddr_rd_valid = 1'b0;
    assign S_vo_dbg_fifo_rd_en = 1'b0;
    assign S_vo_dbg_fifo_empty = 1'b0;
    assign S_mc_dbg_fifo_afull = 1'b0;
    assign S_mc_dbg_app_rdy = 1'b0;
    assign S_mc_dbg_wdf_rdy = 1'b0;
    assign S_mc_dbg_cmd_pop = 1'b0;

    assign S_hdmi_debug_status = {
        (|S_ddr_user_rd_data),
        S_ddr_user_rd_valid,
        S_vo_ddr_rd_en,
        S_vi_ddr_wr_en
    };
	
	assign O_cam_rst 	= 1'b1;
    assign O_cam_24m 	= S_24m_clk;
	
	
	
	
    PLL u_PLL(
        .refclk      ( I_sys_clk         ),
        .reset    	 ( ~I_rst_n          ),
        
        .clk0_out    ( S_100m_clk        ),
        .clk1_out    ( S_24m_clk         ),

        .clk4_out    ( S_hdmi_pixel_clk  ),
        .clk5_out    ( S_hdmi_serial_clk ),

        .lock        ( S_pll_lock        )

    );


	

  
  // L04: independent frame statistics cross to the existing sensor-write owner.
  wire S_ext_ae_enable;
  wire [1:0] S_ext_hud_mode;
  wire S_luma_publish,S_luma_valid;
  wire [7:0] S_luma_mean;
  wire S_stats_pulse,S_stats_busy,S_stats_overrun;
  wire [8:0] S_stats;
  wire [2:0] S_ae_status;
  wire [7:0] S_ae_mean;
  xt_ext_mailbox #(.WIDTH(9)) u_ext_stats(
    .I_src_clk(S_csi_rx_clk),.I_src_rst_n(S_rst_n),
    .I_publish(S_luma_publish),.I_payload({S_luma_valid,S_luma_mean}),
    .O_busy(S_stats_busy),.O_overrun(S_stats_overrun),
    .I_dst_clk(S_24m_clk),.I_dst_rst_n(S_rst_n),.O_pulse(S_stats_pulse),.O_payload(S_stats));
  xt_auto_exposure u_ext_ae(
    .I_clk(S_24m_clk),.I_rst_n(S_rst_n),.I_enable(S_ext_ae_enable),
    .I_cam_done(S_cam_cfg_done),.I_cfg_done(S_ae_cfg_done),.I_cfg_error(S_cam_cfg_error),
    .I_stats_pulse(S_stats_pulse),.I_stats_valid(S_stats[8]),.I_mean(S_stats[7:0]),
    .O_req(S_ae_req),.O_exp(S_ae),.O_gain(S_ag),.O_status(S_ae_status),.O_mean(S_ae_mean));
  
    uicfgcs500_720p #(
      .CLK_DIV(24000000 / 100000 - 1)
  ) u_uicfgcs500 (
      .I_clk(S_24m_clk),  //系统时钟输入
      .I_rst_n(S_rst_n),  //系统复位输入
      .I_ae_req(S_ae_req),
      .I_ae(S_ae),
      .I_ag(S_ag),
      .O_cam_scl(O_cam_scl),  //I2C总线，SCL时钟
      .IO_cam_sda(IO_cam_sda),  //I2C总线，SDA数据
      .O_cfg_error(S_cam_cfg_error),
      .O_cfg_done(S_cam_cfg_done),  //摄像头寄存器初始化完成
      .O_ae_cfg_done(S_ae_cfg_done)  //AE配置完成
  );
	
    mipi_dphy_rx_ph1p_mipiio_wrapper#(
        .DPHY_RX_LOCATION      ( "DPHY0" ),
        .HS_EQUALIZER          ( "0dB"   ),//"0dB","1.5dB","3dB","4.5dB","6dB","7.5dB","9dB","10.5dB"
        .HS_VGA_GAIN           ( "8dB" ),//"-3dB","-1.5dB","0dB","1.5dB","3dB","4.5dB","6dB","7.5dB"
        .LANE_NUM              ( 2       ),
        .BYTE_NUM              ( 1       )
    )u_mipi_dphy_rx_ph1p_mipiio_wrapper(
        .I_lp_clk              ( S_100m_clk       ),
        .I_rst                 ( ~S_rst_n         ),

        .I_clk_lane_in_delay   ( 6'd0             ),
        .I_data_lane0_in_delay ( 6'd0             ),
        .I_data_lane1_in_delay ( 6'd0             ),
        .I_data_lane2_in_delay ( 6'd0             ),
        .I_data_lane3_in_delay ( 6'd0             ),

        .I_lane_invert         ( 4'b0000          ),
     
        .O_hs_rx_clk           ( S_csi_rx_clk     ),
        .O_hs_rx_valid         ( S_hs_rx_valid    ),
        .O_hs_rx_data          ( S_hs_rx_data     ),
      
        .O_lp_rx_lane0_p       (  ),
        .O_lp_rx_lane0_n       (  ),
      
        .I_lp_tx_en            ( 1'b0             ),
        .I_lp_tx_lane0_p       ( 1'b1             ),
        .I_lp_tx_lane0_n       ( 1'b1             ),
      
        .O_lane_match_error    (                  ),
        .O_lane_error          ( S_lane_error     ),
      
        .IO_rx_clk_pad_n       ( IO_rx_clk_pad_n  ),
        .IO_rx_clk_pad_p       ( IO_rx_clk_pad_p  ),
        .IO_rx_data_pad_n      ( IO_rx_data_pad_n ),
        .IO_rx_data_pad_p      ( IO_rx_data_pad_p )
    );
	
	
 //  cwc cwc_inst
 //(
 //    .probe0(S_hs_rx_valid),
 //    .probe1(S_hs_rx_data),
 //    .probe2(S_lane_error),
 //    .clk(S_csi_rx_clk)
 //);

 //csi 解码为RAW数据
csi_unpacket_2lane u_csi_unpacket(
.I_clk                 ( S_csi_rx_clk       ),
.I_rst_n               ( S_rst_n        	),
.I_hs_valid            ( S_hs_rx_valid     ),
.I_hs_data             ( S_hs_rx_data      ),

.O_csi_frame_start     ( S_csi_frame_start ),
.O_csi_frame_end       ( S_csi_frame_end   ),
.O_csi_valid           ( S_csi_valid       ),
.O_csi_data            ( S_csi_data        )
);


//解码为RAW8
raw10_unpacket_2lane u_raw10_unpacket (
.I_clk  (S_csi_rx_clk),
.I_rst_n(S_rst_n),

.I_csi_frame_start(S_csi_frame_start),
.I_csi_frame_end  (S_csi_frame_end),
.I_csi_valid      (S_csi_valid),
.I_csi_data       (S_csi_data),

.O_raw10_frame_start(S_raw10_frame_start),
.O_raw10_frame_end  (S_raw10_frame_end),
.O_raw10_valid      (S_raw10_valid),
.O_raw10_data       (S_raw10_data)
  );


//将数据转为stream流
uial2axis #(
.IMG_WIDTH(1280),
.IMG_HEIGHT(720),
.INPUT_DATA_WIDTH(40)
) 
u_uial2axis (
.I_native_clk(S_csi_rx_clk),
.I_rst_n     (S_rst_n),
.I_data      (S_raw10_data       ),
.I_data_valid(S_raw10_valid      ),
.I_data_start(S_raw10_frame_start),
.I_data_end  (S_raw10_frame_end  ),
.axis_tvalid (S_axis_tvalid),
.axis_tdata  (S_axis_tdata ),
.axis_tuser  (S_axis_tuser ),
.axis_tlast  (S_axis_tlast )
);
	

// 原厂HD模式直接输出1280x720 RAW10，不再进行FPGA固定窗口裁剪。
assign S_raw_tdata  = S_axis_tdata;
assign S_raw_tlast  = S_axis_tlast;
assign S_raw_tvalid = S_axis_tvalid;
assign S_raw_tuser  = S_axis_tuser;


//cwc1 cwc1_Inst
//  (
//      .probe0(S_axis_tuser),
//      .probe1(S_axis_tvalid),
//      .probe2(S_axis_tlast),
//      .probe3(S_axis_tdata),
//      .probe4(S_ISP_O_tuser),
//      .probe5(S_ISP_O_tvalid),
//      .probe6(S_ISP_O_tlast),
//      .probe7(S_ISP_O_tdata),
//      .probe8 (S_raw_tdata ),
//      .probe9 (S_raw_tlast ),
//      .probe10(S_raw_tvalid),
//      .probe11(S_raw_tuser ),
//      .clk(S_csi_rx_clk)
//  );


//ISP算法顶层模块
key_control u_key_control(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_key_n(I_key_n), .O_press(S_key_press)
);

reg S_previous_key_bank;
wire S_bank_change=S_previous_key_bank!=S_switch_stable[0];
wire [3:0] S_video_key_press=(S_switch_stable[0] && !S_bank_change)?S_display_key_press:4'b0;
always @(posedge S_csi_rx_clk)
    if(!S_rst_n)S_previous_key_bank<=1'b1;
    else S_previous_key_bank<=S_switch_stable[0];
switch_control u_switch_control(.I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),
    .I_switch({I_sw4,I_sw1}),.O_switch(S_switch_stable));
key_bank_router u_key_bank_router(.I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),
    .I_display_bank(S_switch_stable[0]),.I_key_press(S_bank_change?4'b0:S_key_press),
    .O_display_press(S_display_key_press),.O_alternate_press(S_alternate_key_press));
// SW1=0 enables AI control; K2..K4 remain reserved in that bank.
mode_control u_mode_control(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_key_press(S_video_key_press),
    .I_frame_start(S_axis_tuser), .O_mode_active(S_mode_active),
    .O_threshold_preset(S_threshold_preset), .O_style_active(S_style_active), .O_mode_requested(S_mode_requested), .O_style_requested(S_style_requested), .O_armed(S_armed), .O_clear_count(S_clear_count)
);

xt_ext_controls u_ext_controls(
 .I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),.I_keys(S_video_key_press),
 .O_ae_enable(S_ext_ae_enable),.O_hud_mode(S_ext_hud_mode));
wire [95:0] S_ai_rgb;
wire S_ai_valid,S_ai_sof,S_ai_eol;
isp_top u_isp_top (
.O_luma_publish(S_luma_publish),.O_luma_valid(S_luma_valid),.O_luma_mean(S_luma_mean),
.O_ai_rgb(S_ai_rgb),.O_ai_valid(S_ai_valid),.O_ai_sof(S_ai_sof),.O_ai_eol(S_ai_eol),
.axi4s_video_aclk(S_csi_rx_clk),
.I_rst_n         (S_rst_n),
.I_tlast         (S_raw_tlast	),
.I_tuser         (S_raw_tuser	),
.I_tdata         (S_raw_tdata	),
.I_tvalid        (S_raw_tvalid	),
.I_tdest         (),
.O_tready        (S_ISP_O_tready),
.I_mode          (S_mode_requested),
.I_preset        (S_threshold_preset),
.I_style         (S_style_requested),
.I_enhance       (~S_switch_stable[1]),
.O_mode_displayed(S_mode_displayed),
.O_style_displayed(S_style_displayed),
.O_enhance_active(S_enhance_active),
.O_tdata         (S_ISP_O_tdata ),
.O_tlast         (S_ISP_O_tlast ),
.O_tuser         (S_ISP_O_tuser ),
.O_tvalid        (S_ISP_O_tvalid),
.I_tready        (),
.O_frame_done    (S_frame_done),
.O_target_valid  (S_target_valid),
.O_pixel_count   (S_pixel_count),
.O_roi_pixel_count (S_roi_pixel_count),
.O_min_x         (S_target_min_x),
.O_max_x         (S_target_max_x),
.O_min_y         (S_target_min_y),
.O_max_y         (S_target_max_y)
  );


// L02 diagnostic: image link LEDs replace the original alert LED indications.
wire [3:0] S_original_alert_led;
(* ASYNC_REG="TRUE" *) reg [1:0] S_image_reset_sync;
always @(posedge I_sys_clk or negedge S_rst_n)
    if(!S_rst_n) S_image_reset_sync<=0;
    else S_image_reset_sync<={S_image_reset_sync[0],1'b1};
wire S_image_rst_n=S_image_reset_sync[1];
wire S_image_ready,S_image_release,S_image_good,S_image_error;
wire S_image_busy,S_ai_mode_enabled,S_image_manual;
wire [31:0] S_ai_mode_epoch,S_image_epoch;
wire [2:0] S_ai_control_state;
wire [31:0] S_image_frame_id;
wire [31:0] S_perf_frame,S_capture_cycles,S_tx_cycles,S_wait_cycles,S_interval_cycles;
wire [2:0] S_perf_flags;
wire [31:0] S_cnn_expected_id;
wire S_cnn_accept,S_cnn_cancel,S_cnn_fresh,S_cnn_packet_valid,S_cnn_update;
wire [2:0] S_cnn_state;
wire [1:0] S_cnn_identity;
wire S_cnn_warning;
wire [10:0] S_cnn_x,S_cnn_width;
wire [9:0] S_cnn_y,S_cnn_height;
wire [15:0] S_cnn_age;
wire [31:0] S_cnn_inference_ms,S_cnn_pixel_crc,S_cnn_frame_id;
wire [15:0] S_image_read_addr;
wire [7:0] S_image_read_data;
ai_snapshot_control u_ai_snapshot_control(
    .I_cap_clk(S_csi_rx_clk),.I_cap_rst_n(S_rst_n),
    .I_cap_enable(~S_switch_stable[0]),.I_manual_press(S_key_press[0] && !S_bank_change),
    .I_rgb(S_ai_rgb),.I_valid(S_ai_valid),.I_sof(S_ai_sof),.I_eol(S_ai_eol),
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_release(S_image_release),
    .I_tx_busy(S_image_busy),
    .O_frame_ready(S_image_ready),.O_frame_id(S_image_frame_id),
    .O_frame_manual(S_image_manual),.O_frame_epoch(S_image_epoch),
    .O_mode_enabled(S_ai_mode_enabled),.O_mode_epoch(S_ai_mode_epoch),.O_control_state(S_ai_control_state),
    .I_read_addr(S_image_read_addr),.O_read_data(S_image_read_data));
image_frame_tx #(.CONTROLLED(1)) u_image_tx(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),
    .I_submit_enable(S_ai_mode_enabled && S_image_epoch==S_ai_mode_epoch),
    .I_frame_ready(S_image_ready),.I_frame_id(S_image_frame_id),
    .O_release(S_image_release),.O_read_addr(S_image_read_addr),.I_read_data(S_image_read_data),
    .O_link_data(O_link_data),.O_link_req(O_link_req),.I_link_ack(I_link_ack),.I_link_return(I_link_return),
    .O_good_pulse(S_image_good),.O_error_pulse(S_image_error),
    .O_busy(S_image_busy),.O_good_count(),.O_retry_count(),
    .O_result_frame_id(S_cnn_expected_id),.O_result_accept(S_cnn_accept),
    .O_result_cancel(S_cnn_cancel),.O_result_pixel_crc(S_cnn_pixel_crc),
    .I_result_valid(S_cnn_packet_valid),.I_result_frame_id(S_cnn_frame_id),
    .O_perf_frame_id(S_perf_frame),.O_capture_cycles(S_capture_cycles),.O_tx_cycles(S_tx_cycles),
    .O_wait_cycles(S_wait_cycles),.O_interval_cycles(S_interval_cycles),.O_perf_flags(S_perf_flags));
wire S_cnn_fresh_display,S_cnn_fresh_stale;
    cnn_result_rx u_cnn_result_rx(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_uart(I_link_return),
    .I_result_accept(S_cnn_accept),.I_result_cancel(S_cnn_cancel),.I_link_error(S_image_error),
    .I_result_frame_id(S_cnn_expected_id),.I_result_pixel_crc(S_cnn_pixel_crc),
    .O_update(S_cnn_update),.O_fresh(S_cnn_fresh),.O_display_valid(S_cnn_fresh_display),.O_stale(S_cnn_fresh_stale),.O_packet_valid(S_cnn_packet_valid),
    .O_state(S_cnn_state),.O_identity(S_cnn_identity),.O_warning(S_cnn_warning),
    .O_x(S_cnn_x),.O_y(S_cnn_y),.O_width(S_cnn_width),.O_height(S_cnn_height),
    .O_detect(),.O_score(),.O_margin(),.O_age_ms(S_cnn_age),
    .O_frame_id(S_cnn_frame_id),.O_inference_ms(S_cnn_inference_ms));

wire S_ai_view_valid,S_ai_result_manual,S_ai_alarm_active;
wire S_ai_status_fault=S_cnn_update && !S_cnn_packet_valid &&
    ((S_cnn_fresh && (S_cnn_state==4 || S_cnn_state==6)) ||
     (S_cnn_state==5 && S_image_epoch==S_ai_mode_epoch));
ai_session_control u_ai_session_control(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_mode_enabled(S_ai_mode_enabled),
    .I_mode_epoch(S_ai_mode_epoch),.I_transaction_epoch(S_image_epoch),
    .I_packet_valid(S_cnn_packet_valid),.I_transaction_manual(S_image_manual),
    .I_status_fault(S_ai_status_fault),.I_state(S_cnn_state),
    .O_view_valid(S_ai_view_valid),.O_result_manual(S_ai_result_manual),
    .O_result_current(),.O_alarm_active(S_ai_alarm_active),.O_buzzer_n());
wire S_ai_show,S_visible_manual,S_visible_fresh,S_visible_display,S_visible_stale,S_visible_warning;
wire [2:0] S_visible_state,S_visible_perf_flags;
wire [1:0] S_visible_identity;
wire [10:0] S_visible_x,S_visible_width;
wire [9:0] S_visible_y,S_visible_height;
wire [15:0] S_visible_age;
wire [31:0] S_visible_frame,S_visible_ms,S_visible_perf_frame;
wire [31:0] S_visible_cap,S_visible_tx,S_visible_wait,S_visible_interval;
ai_visible_result u_ai_visible_result(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_mode_enabled(S_ai_mode_enabled),
    .I_mode_epoch(S_ai_mode_epoch),.I_transaction_epoch(S_image_epoch),.I_transaction_manual(S_image_manual),
    .I_packet_valid(S_cnn_packet_valid),.I_status_fault(S_ai_status_fault),
    .I_state(S_cnn_state),.I_identity(S_cnn_identity),.I_warning(S_cnn_warning),
    .I_x(S_cnn_x),.I_y(S_cnn_y),.I_width(S_cnn_width),.I_height(S_cnn_height),
    .I_frame_id(S_cnn_frame_id),.I_inference_ms(S_cnn_inference_ms),
    .I_perf_frame_id(S_perf_frame),.I_perf_flags(S_perf_flags),
    .I_capture_cycles(S_capture_cycles),.I_tx_cycles(S_tx_cycles),
    .I_wait_cycles(S_wait_cycles),.I_interval_cycles(S_interval_cycles),
    .O_visible(S_ai_show),.O_result_epoch(),.O_result_manual(S_visible_manual),
    .O_fresh(S_visible_fresh),.O_display_valid(S_visible_display),.O_stale(S_visible_stale),
    .O_state(S_visible_state),.O_identity(S_visible_identity),.O_warning(S_visible_warning),
    .O_x(S_visible_x),.O_y(S_visible_y),.O_width(S_visible_width),.O_height(S_visible_height),
    .O_frame_id(S_visible_frame),.O_inference_ms(S_visible_ms),.O_age_ms(S_visible_age),
    .O_perf_frame_id(S_visible_perf_frame),.O_perf_flags(S_visible_perf_flags),
    .O_capture_cycles(S_visible_cap),.O_tx_cycles(S_visible_tx),
    .O_wait_cycles(S_visible_wait),.O_interval_cycles(S_visible_interval));

image_link_leds #(.ROLE_AI(0)) u_image_leds(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),
    .I_good(S_image_good),.I_error(S_image_error),.O_led(O_led));

motion_intrusion u_motion_intrusion(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_frame_done(S_frame_done), .I_armed(S_armed),
    .I_target_valid(S_target_valid), .I_roi_pixel_count(S_roi_pixel_count),
    .I_min_x(S_target_min_x), .I_max_x(S_target_max_x),
    .I_min_y(S_target_min_y), .I_max_y(S_target_max_y), .O_detected(S_detected),
    .O_motion(S_motion), .O_intrusion(S_intrusion)
);

wire S_legacy_buzzer_n;
alert_control u_alert_control(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_armed(S_armed), .I_intrusion(S_intrusion),
    .I_clear_count(S_clear_count), .I_detected(S_detected), .I_motion(S_motion),
    .O_alarm_active(S_alarm_active), .O_alarm_count(S_alarm_count),
    .O_buzzer_n(S_legacy_buzzer_n), .O_led(S_original_alert_led)
);
ai_buzzer_driver u_ai_buzzer_driver(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_alarm_active(S_ai_alarm_active),
    .I_legacy_buzzer_n(S_legacy_buzzer_n),.O_buzzer_n(O_buzzer_n));

always @(posedge S_csi_rx_clk) begin
    if (!S_rst_n) begin
        S_meta_publish_d1 <= 1'b0;
        S_meta_publish_d2 <= 1'b0;
    end else begin
        S_meta_publish_d1 <= S_frame_done;
        S_meta_publish_d2 <= S_meta_publish_d1;
    end
end


    wire S_ext_capture_overflow,S_ext_display_underflow;
    video_in u_video_in(
        .O_capture_overflow(S_ext_capture_overflow),
        .I_rst_n              (  S_rst_n             ),

        .I_camera_clk         ( S_csi_rx_clk          ),
        .I_camera_frame_start ( S_ISP_O_tuser  ),
        .I_camera_valid       ( S_ISP_O_tvalid ),
        .I_camera_data        ( S_ISP_O_tdata  ),
        .I_mipi_rx_error      ( 1'b0			      ),

        .I_ddr_clk            ( S_ddr_clk             ),
		.I_display_pause      ( 1'b0                  ),
        .I_video_out_rd_busy  ( S_video_out_rd_busy   ),
        .O_video_in_wr_busy   ( S_video_in_wr_busy    ),
        .O_video_out_rp       ( S_video_out_rp        ),

        .O_ddr_user_wr_en     ( S_vi_ddr_wr_en        ),
        .O_ddr_user_addr      ( S_vi_ddr_wr_addr      ),
        .O_ddr_user_wr_data   ( S_vi_ddr_wr_data      ),
        .I_ddr_user_ready     ( S_ddr_user_ready      )
    );



    assign S_ddr_user_wr_en    = S_vi_ddr_wr_en;

    assign S_ddr_user_rd_en    = S_vo_ddr_rd_en;

    assign S_ddr_user_addr     = S_vi_ddr_wr_en ? S_vi_ddr_wr_addr :
                                 S_vo_ddr_rd_en ? S_vo_ddr_rd_addr : 'd0;

    assign S_ddr_user_wr_data  = S_vi_ddr_wr_data;


    assign S_video_out_rst_n = S_hdmi_rst_n;

    video_out u_video_out(
        .O_display_underflow(S_ext_display_underflow),
        .I_rst_n             ( S_video_out_rst_n    ),
        .I_ddr_clk           ( S_ddr_clk            ),
 
        .O_video_out_rd_busy ( S_video_out_rd_busy  ),
        .I_video_in_wr_busy  ( S_video_in_wr_busy   ),
        .I_video_out_rp      ( S_video_out_rp       ),
 
        .O_ddr_user_rd_en    ( S_vo_ddr_rd_en       ),
        .O_ddr_user_addr     ( S_vo_ddr_rd_addr     ),
        .I_ddr_user_ready    ( S_ddr_user_ready     ),
        .I_ddr_user_rd_valid ( S_ddr_user_rd_valid  ),
        .I_ddr_user_rd_data  ( S_ddr_user_rd_data   ),

        .I_dsi_clk           ( S_hdmi_pixel_clk     ),
        .I_video_vsync       ( S_video_out_vsync    ),
        .I_video_rd_en       ( S_hdmi_window_rd_en  ),
        .O_vdieo_data        ( S_video_rd_data      )
    );



    mc_to_user_interface u_mc_to_user_interface(
        .I_clk                   ( S_ddr_clk               ),
        .I_rst_n                 ( S_rst_n                 ),

        .I_ddr_user_wr_en        ( S_ddr_user_wr_en        ),
        .I_ddr_user_rd_en        ( S_ddr_user_rd_en        ),
        .I_ddr_user_addr         ( S_ddr_user_addr         ),
        .I_ddr_user_wr_data      ( S_ddr_user_wr_data      ),
        .O_ddr_user_ready        ( S_ddr_user_ready        ),
        .O_ddr_user_rd_valid     ( S_ddr_user_rd_valid     ),
        .O_ddr_user_rd_data      ( S_ddr_user_rd_data      ),
            
        .O_mc_app_en             ( S_mc_app_en             ),
        .O_mc_app_addr           ( S_mc_app_addr           ),
        .O_mc_app_cmd            ( S_mc_app_cmd            ),
        .I_mc_app_rdy            ( S_mc_app_rdy            ),
        .O_mc_app_wdf_wren       ( S_mc_app_wdf_wren       ),
        .O_mc_app_wdf_data       ( S_mc_app_wdf_data       ),
        .O_mc_app_wdf_end        ( S_mc_app_wdf_end        ),
        .O_mc_app_wdf_mask       ( S_mc_app_wdf_mask       ),
        .I_mc_app_wdf_rdy        ( S_mc_app_wdf_rdy        ),
        .I_mc_app_rd_data        ( S_mc_app_rd_data        ),
        .I_mc_app_rd_data_end    ( S_mc_app_rd_data_end    ),
        .I_mc_app_rd_data_valid  ( S_mc_app_rd_data_valid  )
    );



    ph1p35_324_ddr_wrapper u_ph1p35_324_ddr_wrapper(
        .I_sys_clk              ( I_sys_clk              ),
        .I_sys_rst_n            ( S_rst_n                ),

        .O_ddr_clk              ( S_ddr_clk              ),
        .O_init_calib_complete  ( S_init_calib_complete  ),
        .I_mc_app_addr          ( S_mc_app_addr          ),
        .I_mc_app_cmd           ( S_mc_app_cmd           ),
        .I_mc_app_en            ( S_mc_app_en            ),
        .I_mc_app_wdf_data      ( S_mc_app_wdf_data      ),
        .I_mc_app_wdf_end       ( S_mc_app_wdf_end       ),
        .I_mc_app_wdf_mask      ( S_mc_app_wdf_mask      ),
        .I_mc_app_wdf_wren      ( S_mc_app_wdf_wren      ),
        .O_mc_app_rd_data       ( S_mc_app_rd_data       ),
        .O_mc_app_rd_data_end   ( S_mc_app_rd_data_end   ),
        .O_mc_app_rd_data_valid ( S_mc_app_rd_data_valid ),
        .O_mc_app_rdy           ( S_mc_app_rdy           ),
        .O_mc_app_wdf_rdy       ( S_mc_app_wdf_rdy       ),

        .ddr_addr               ( ddr_addr               ),
        .ddr_ba                 ( ddr_ba                 ),
        .ddr_cke                ( ddr_cke                ),
        .ddr_odt                ( ddr_odt                ),
        .ddr_cs_n               ( ddr_cs_n               ),
        .ddr_ras_n              ( ddr_ras_n              ),
        .ddr_cas_n              ( ddr_cas_n              ),
        .ddr_we_n               ( ddr_we_n               ),
        .ddr_ck_p               ( ddr_ck_p               ),
        .ddr_ck_n               ( ddr_ck_n               ),
        .ddr_dm                 ( ddr_dm                 ),
        .ddr_dq                 ( ddr_dq                 ),
        .ddr_dqs_p              ( ddr_dqs_p              ),
        .ddr_dqs_n              ( ddr_dqs_n              )
    );



    uivtc #(
        .H_ActiveSize ( 1280 ),
        .H_FrameSize  ( 1650 ),
        .H_SyncStart  ( 1390 ),
        .H_SyncEnd    ( 1430 ),
        .V_ActiveSize ( 720  ),
        .V_FrameSize  ( 750  ),
        .V_SyncStart  ( 725  ),
        .V_SyncEnd    ( 730  )
    )u_hdmi_vtc(
        .I_vtc_rstn    ( S_hdmi_rst_n    ),
        .I_vtc_clk     ( S_hdmi_pixel_clk ),
        .O_vtc_vs      ( S_hdmi_vsync     ),
        .O_vtc_hs      ( S_hdmi_hsync     ),
        .O_vtc_de_valid( S_hdmi_de        ),
        .O_vtc_user    ( S_hdmi_user      ),
        .O_vtc_last    ( S_hdmi_last      )
    );

    hdmi_mixer #(
        .H_OFFSET   ( 0    ),
        .V_OFFSET   ( 0    ),
        .IMG_WIDTH  ( 1280 ),
        .IMG_HEIGHT ( 720  ),
        .DEBUG_MODE ( 0    )
    )u_hdmi_mixer(
        .I_clk           ( S_hdmi_pixel_clk   ),
        .I_rst_n         ( S_hdmi_rst_n       ),
        .I_video_vsync   ( S_hdmi_vsync       ),
        .I_video_hsync   ( S_hdmi_hsync       ),
        .I_video_de      ( S_hdmi_de          ),
        .I_video_user    ( S_hdmi_user        ),
        .I_video_last    ( S_hdmi_last        ),
        .I_debug_status  ( S_hdmi_debug_status),
        .O_video_rd_en   ( S_hdmi_window_rd_en),
        .I_video_rd_data ( S_video_rd_data    ),
        .O_hdmi_vsync    ( S_hdmi_out_vsync   ),
        .O_hdmi_hsync    ( S_hdmi_out_hsync   ),
        .O_hdmi_de       ( S_hdmi_out_de      ),
        .O_hdmi_data     ( S_hdmi_out_data    )
    );

    frame_metadata_cdc #(.WIDTH(77)) u_frame_metadata_cdc(
        .I_src_clk(S_csi_rx_clk), .I_src_rst_n(S_rst_n), .I_publish(S_meta_publish_d2),
        .I_src_payload({S_style_displayed, S_enhance_active, S_switch_stable[0], S_armed, S_detected, S_motion, S_alarm_active, S_mode_displayed,
                        S_threshold_preset, S_alarm_count, S_target_min_x, S_target_max_x,
                        S_target_min_y, S_target_max_y}),
        .I_dst_clk(S_hdmi_pixel_clk), .I_dst_rst_n(S_hdmi_rst_n),
        .O_dst_valid(S_meta_valid), .O_dst_payload(S_meta_hdmi)
    );

    // Freeze one HDMI-frame snapshot for the filter and downstream OSD.
    always @(posedge S_hdmi_pixel_clk) begin
        if(!S_hdmi_rst_n) begin S_detail_meta<=0; S_detail_vs_d<=0; end
        else begin
            S_detail_vs_d<=S_hdmi_out_vsync;
            if(S_hdmi_out_vsync && !S_detail_vs_d) S_detail_meta<=S_meta_hdmi;
        end
    end

    // Assert immediately; release the color core after two HDMI clock edges.
    (* async_reg = "true" *) reg [1:0] S_chroma_reset_release;
    always @(posedge S_hdmi_pixel_clk or negedge S_hdmi_rst_n) begin
        if(!S_hdmi_rst_n) S_chroma_reset_release<=2'b00;
        else S_chroma_reset_release<={S_chroma_reset_release[0],1'b1};
    end

    wire [19:0] S_chroma_e,S_chroma_a,S_chroma_l,S_chroma_c,S_chroma_r,S_chroma_d;
    xt_chroma_denoise_hdmi #(.IMG_WIDTH(1280), .IMG_HEIGHT(720),
        .H_TOTAL(1650), .STRENGTH(1), .ROBUST_GATE(1), .ALL_MODES(1'b1)) u_xt_chroma_denoise(
        .I_clk(S_hdmi_pixel_clk), .I_rst_n(S_chroma_reset_release[1]),
        .I_mode(S_meta_hdmi[67:66]), .I_style(S_meta_hdmi[76:74]),
        .I_video_vsync(S_hdmi_out_vsync), .I_video_hsync(S_hdmi_out_hsync),
        .I_video_de(S_hdmi_out_de), .I_video_data(S_hdmi_out_data),
        .O_video_vsync(S_detail_vsync), .O_video_hsync(S_detail_hsync),
        .O_video_de(S_detail_de), .O_video_data(S_detail_data),
        .O_stat_eligible(S_chroma_e), .O_stat_accept(S_chroma_a),
        .O_stat_luma_reject(S_chroma_l), .O_stat_chroma_reject(S_chroma_c),
        .O_stat_range_reject(S_chroma_r), .O_stat_changed(S_chroma_d)
    );

    xt_rgb_diagnostic_hdmi u_xt_rgb_diagnostic(
        .I_clk(S_hdmi_pixel_clk), .I_rst_n(S_hdmi_rst_n),
        .I_video_vsync(S_detail_vsync), .I_video_hsync(S_detail_hsync),
        .I_video_de(S_detail_de), .I_video_data(S_detail_data),
        .O_video_vsync(S_diag_vsync), .O_video_hsync(S_diag_hsync),
        .O_video_de(S_diag_de), .O_video_data(S_diag_data),
        .O_valid(), .O_count(), .O_dark(), .O_high(), .O_mean(), .O_min(), .O_max()
    );

    // RAW-stage C8 correction is already applied; no second HDMI tone curve.
    xt_osd_overlay #(.EXT_HUD(1'b1), .BRIGHTNESS_COMPARE(1'b0), .BRIGHTNESS_FULL(1'b0),
                     .BRIGHTNESS_MILD_COMPARE(1'b0), .CHROMA_STATS(1'b1), .CHROMA_VERSION(8'h23)) u_xt_osd_overlay(
        .I_clk(S_hdmi_pixel_clk), .I_rst_n(S_hdmi_rst_n),
        .I_video_vsync(S_diag_vsync), .I_video_hsync(S_diag_hsync),
        .I_video_de(S_diag_de), .I_video_data(S_diag_data),
        .I_style(S_detail_meta[76:74]), .I_enhance(S_detail_meta[73]), .I_key_bank(S_detail_meta[72]),
        .I_mode(S_detail_meta[67:66]), .I_preset(S_detail_meta[65:64]), .I_armed(S_detail_meta[71]),
        .I_detected(S_detail_meta[70]), .I_motion(S_detail_meta[69]), .I_alarm(S_detail_meta[68]),
        .I_alarm_count(S_detail_meta[63:48]), .I_min_x(S_detail_meta[47:36]), .I_max_x(S_detail_meta[35:24]),
        .I_min_y(S_detail_meta[23:12]), .I_max_y(S_detail_meta[11:0]),
        .I_chroma_stats({S_chroma_e,S_chroma_a,S_chroma_d,S_chroma_l,S_chroma_c,S_chroma_r}),
        .O_video_vsync(S_xt_hdmi_vsync), .O_video_hsync(S_xt_hdmi_hsync),
        .O_video_de(S_xt_hdmi_de), .O_video_data(S_xt_hdmi_data)
    );

    wire S_cnn_hdmi_vsync,S_cnn_hdmi_hsync,S_cnn_hdmi_de;
    wire [23:0] S_cnn_hdmi_data;
    cnn_roi_overlay #(.CONTROLLED(1)) u_cnn_roi_overlay(
        .I_src_clk(I_sys_clk),.I_src_rst_n(S_image_rst_n),
        .I_ai_enable(S_ai_mode_enabled),.I_mode_epoch(S_ai_mode_epoch),
        .I_control_state(S_ai_control_state),.I_result_manual(S_visible_manual),
        .I_fresh(S_visible_fresh),.I_display_valid(S_visible_display),.I_stale(S_visible_stale),
        .I_state(S_visible_state),.I_identity(S_visible_identity),.I_warning(S_visible_warning),
        .I_x(S_visible_x),.I_y(S_visible_y),.I_width(S_visible_width),.I_height(S_visible_height),
        .I_inference_ms(S_visible_ms),.I_age_ms(S_visible_age),
        .I_frame_id(S_visible_frame),.I_perf_frame_id(S_visible_perf_frame),.I_perf_flags(S_visible_perf_flags),
        .I_capture_cycles(S_visible_cap),.I_tx_cycles(S_visible_tx),
        .I_wait_cycles(S_visible_wait),.I_interval_cycles(S_visible_interval),
        .I_clk(S_hdmi_pixel_clk),.I_rst_n(S_hdmi_rst_n),
        .I_vsync(S_xt_hdmi_vsync),.I_hsync(S_xt_hdmi_hsync),
        .I_de(S_xt_hdmi_de),.I_data(S_xt_hdmi_data),
        .O_vsync(S_cnn_hdmi_vsync),.O_hsync(S_cnn_hdmi_hsync),
        .O_de(S_cnn_hdmi_de),.O_data(S_cnn_hdmi_data));

    // Low-rate coherent status snapshots, separate from video/AI metadata.
    reg [21:0] S_ext_status_timer;
    reg S_ext_status_publish;
    always @(posedge S_24m_clk)begin
     if(!S_rst_n)begin S_ext_status_timer<=0;S_ext_status_publish<=0;end
     else begin
      S_ext_status_publish<=0;
      if(S_ext_status_timer==2400000-1)begin S_ext_status_timer<=0;S_ext_status_publish<=1;end
      else S_ext_status_timer<=S_ext_status_timer+1'b1;
     end
    end
    wire [42:0] S_ext_status_hdmi;
    wire S_ext_status_busy,S_ext_status_overrun;
    xt_ext_mailbox #(.WIDTH(43)) u_ext_status(
     .I_src_clk(S_24m_clk),.I_src_rst_n(S_rst_n),.I_publish(S_ext_status_publish),
     .I_payload({S_ae_status,S_ae_mean,S_ae,S_ag}),.O_busy(S_ext_status_busy),.O_overrun(S_ext_status_overrun),
     .I_dst_clk(S_hdmi_pixel_clk),.I_dst_rst_n(S_hdmi_rst_n),.O_pulse(),.O_payload(S_ext_status_hdmi));
    wire [1:0] S_ext_hud_hdmi;
    xt_ext_mailbox #(.WIDTH(2)) u_ext_hud_control(
     .I_src_clk(S_csi_rx_clk),.I_src_rst_n(S_rst_n),.I_publish(S_frame_done),.I_payload(S_ext_hud_mode),
     .O_busy(),.O_overrun(),.I_dst_clk(S_hdmi_pixel_clk),.I_dst_rst_n(S_hdmi_rst_n),
     .O_pulse(),.O_payload(S_ext_hud_hdmi));
    wire S_latency_update,S_latency_valid;
    wire [31:0] S_latency_us,S_latency_min,S_latency_max,S_latency_frame;
    wire S_ext_hdmi_vs,S_ext_hdmi_hs,S_ext_hdmi_de;
    wire [23:0] S_ext_hdmi_data;
    xt_video_latency u_ext_latency(
     .I_sys_clk(I_sys_clk),.I_sys_rst_n(S_image_rst_n),
     .I_cap_clk(S_csi_rx_clk),.I_cap_rst_n(S_rst_n),
     .I_raw_sof(S_raw_tuser),.I_raw_valid(S_raw_tvalid),.I_raw_error(S_ext_capture_overflow),
     .I_processed_sof(S_ISP_O_tuser),.I_processed_valid(S_ISP_O_tvalid),
     .I_ddr_clk(S_ddr_clk),.I_ddr_rst_n(S_rst_n),
     .I_wr_en(S_ddr_user_wr_en),.I_rd_en(S_ddr_user_rd_en),
     .I_wr_addr(S_ddr_user_addr),.I_rd_addr(S_ddr_user_addr),
     .I_hdmi_clk(S_hdmi_pixel_clk),.I_hdmi_rst_n(S_hdmi_rst_n),
     .I_source_vsync(S_hdmi_vsync),.I_output_de(S_ext_hdmi_de),.I_display_error(S_ext_display_underflow),
     .O_update(S_latency_update),.O_valid(S_latency_valid),.O_latency_us(S_latency_us),
     .O_min_us(S_latency_min),.O_max_us(S_latency_max),.O_frame_id(S_latency_frame));
    xt_ext_hud u_ext_hud(
     .I_clk(S_hdmi_pixel_clk),.I_rst_n(S_hdmi_rst_n),
     .I_vsync(S_cnn_hdmi_vsync),.I_hsync(S_cnn_hdmi_hsync),.I_de(S_cnn_hdmi_de),.I_data(S_cnn_hdmi_data),
     .I_hud_mode(S_ext_hud_hdmi),.I_mode(S_detail_meta[67:66]),.I_style(S_detail_meta[76:74]),
     .I_ae_status(S_ext_status_hdmi[42:40]),.I_mean(S_ext_status_hdmi[39:32]),
     .I_exp(S_ext_status_hdmi[31:16]),.I_gain(S_ext_status_hdmi[15:0]),
     .I_latency_valid(S_latency_valid),.I_latency_us(S_latency_us),.I_min_us(S_latency_min),.I_max_us(S_latency_max),
     .O_vsync(S_ext_hdmi_vs),.O_hsync(S_ext_hdmi_hs),.O_de(S_ext_hdmi_de),.O_data(S_ext_hdmi_data));

    hdmi_tx u_hdmi_tx(
        .I_pixel_clk        ( S_hdmi_pixel_clk  ),
        .I_serial_clk       ( S_hdmi_serial_clk ),
        .I_rst              ( ~S_hdmi_rst_n     ),
        .I_key_in           ( 1'b0              ),
        .I_edid_read_trig   ( 1'b0              ),
        .O_edid_read_valid  (                   ),
        .O_edid_read_data   (                   ),
        .I_video_rgb_enable ( 1'b1              ),
        .I_video_in_vs      ( S_ext_hdmi_vs  ),
        .I_video_in_de      ( S_ext_hdmi_de     ),
        .I_video_in_user    ( 1'b0              ),
        .I_video_in_valid   ( 1'b0              ),
        .I_video_in_last    ( 1'b0              ),
        .O_video_in_ready   (                   ),
        .I_video_in_data    ( S_ext_hdmi_data   ),
        .I_audio_valid      ( 1'b0              ),
        .I_audio_left_data  ( 24'd0             ),
        .I_audio_right_data ( 24'd0             ),
        .I_i2s_BCLK         ( 1'b0              ),
        .I_i2s_LRCK         ( 1'b0              ),
        .I_i2s_DOUT         ( 1'b0              ),
        .O_ddc_scl          (                   ),
        .O_hdmi_clk_p       (                   ),
        .O_hdmi_tx_p        (                   ),
        .O_tmds_ch0_p       ( O_tmds_ch0_p      ),
        .O_tmds_ch1_p       ( O_tmds_ch1_p      ),
        .O_tmds_ch2_p       ( O_tmds_ch2_p      ),
        .O_tmds_clk_p       ( O_tmds_clk_p      )
    );


    
endmodule
