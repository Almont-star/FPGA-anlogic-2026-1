

module design_top_wrapper (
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
    reg [2:0] S_probe_requested;
    wire [2:0] S_probe_active;
    wire [2:0] S_probe_hdmi;
    wire S_probe_camera_overflow,S_probe_write_underflow;
    wire S_probe_read_overflow,S_probe_display_underflow;
    wire S_probe_unexpected_return;
    (* async_reg = "true" *) reg [3:0] S_probe_fault_sync1,S_probe_fault_sync2;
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
	
	reg [17:0] S_cam_power_count;
    reg S_cam_pwdnb, S_cam_i2c_ready;
    assign O_cam_rst = S_cam_pwdnb;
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


	

  

    wire [15:0] S_sc520_id, S_sc520_address;
    wire S_sc520_id_ok, S_sc520_readback;
    wire [3:0] S_sc520_error, S_sc520_phase;
    wire [7:0] S_sc520_read, S_sc520_expected;
    always @(posedge S_24m_clk or negedge S_pll_lock) begin
        if(!S_pll_lock) begin S_cam_power_count<=0;S_cam_pwdnb<=0;S_cam_i2c_ready<=0;end
        else begin
            if(S_cam_power_count<142860) S_cam_power_count<=S_cam_power_count+1'b1;
            if(S_cam_power_count>=23810) S_cam_pwdnb<=1;
            if(S_cam_power_count>=142859) S_cam_i2c_ready<=1;
        end
    end
    sc520_config u_sc520_config(
        .I_clk(S_24m_clk), .I_rst_n(S_cam_i2c_ready),
        .O_cam_scl(O_cam_scl), .IO_cam_sda(IO_cam_sda),
        .O_cfg_done(S_cam_cfg_done), .O_readback_ok(S_sc520_readback),
        .O_sensor_id(S_sc520_id), .O_sensor_id_ok(S_sc520_id_ok),
        .O_error(S_sc520_error), .O_phase(S_sc520_phase), .O_address(S_sc520_address),
        .O_read_value(S_sc520_read), .O_expected(S_sc520_expected)
    );
    assign S_ae_cfg_done=S_cam_cfg_done;
    assign S_ae_req=1'b0;
    assign S_ae=16'd1991;
    assign S_ag=16'd80;

    mipi_dphy_rx_ph1p_mipiio_wrapper#(
        .DPHY_RX_LOCATION      ( "DPHY0" ),
        .HS_EQUALIZER          ( "3dB"   ),//"0dB","1.5dB","3dB","4.5dB","6dB","7.5dB","9dB","10.5dB"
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

switch_control u_switch_control(.I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),
    .I_switch({I_sw4,I_sw1}),.O_switch(S_switch_stable));
key_bank_router u_key_bank_router(.I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),
    .I_display_bank(S_switch_stable[0]),.I_key_press(S_key_press),
    .O_display_press(S_display_key_press),.O_alternate_press(S_alternate_key_press));
// SW1=0: K1 advances the diagnostic source; K2 returns to live F10.
always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
    if(!S_rst_n) S_probe_requested<=0;
    else if(S_alternate_key_press[1]) S_probe_requested<=0;
    else if(S_alternate_key_press[0])
        S_probe_requested<=S_probe_requested==3'd7 ? 3'd0:S_probe_requested+1'b1;
end
mode_control u_mode_control(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_key_press(S_display_key_press),
    .I_frame_start(S_axis_tuser), .O_mode_active(S_mode_active),
    .O_threshold_preset(S_threshold_preset), .O_style_active(S_style_active), .O_mode_requested(S_mode_requested), .O_style_requested(S_style_requested), .O_armed(S_armed), .O_clear_count(S_clear_count)
);


isp_top u_isp_top (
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
.I_probe         (S_probe_requested),
.O_probe(S_probe_active), .O_noise_publish(), .O_noise_snapshot(),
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

motion_intrusion u_motion_intrusion(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_frame_done(S_frame_done), .I_armed(S_armed),
    .I_target_valid(S_target_valid), .I_roi_pixel_count(S_roi_pixel_count),
    .I_min_x(S_target_min_x), .I_max_x(S_target_max_x),
    .I_min_y(S_target_min_y), .I_max_y(S_target_max_y), .O_detected(S_detected),
    .O_motion(S_motion), .O_intrusion(S_intrusion)
);

alert_control u_alert_control(
    .I_clk(S_csi_rx_clk), .I_rst_n(S_rst_n), .I_armed(S_armed), .I_intrusion(S_intrusion),
    .I_clear_count(S_clear_count), .I_detected(S_detected), .I_motion(S_motion),
    .O_alarm_active(S_alarm_active), .O_alarm_count(S_alarm_count),
    .O_buzzer_n(O_buzzer_n), .O_led(O_led)
);

always @(posedge S_csi_rx_clk) begin
    if (!S_rst_n) begin
        S_meta_publish_d1 <= 1'b0;
        S_meta_publish_d2 <= 1'b0;
    end else begin
        S_meta_publish_d1 <= S_frame_done;
        S_meta_publish_d2 <= S_meta_publish_d1;
    end
end


    video_in u_video_in(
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
        .I_ddr_user_ready     ( S_ddr_user_ready      ),
        .O_camera_fifo_overflow_sticky(S_probe_camera_overflow),
        .O_ddr_fifo_underflow_sticky(S_probe_write_underflow)
    );



    assign S_ddr_user_wr_en    = S_vi_ddr_wr_en;

    assign S_ddr_user_rd_en    = S_vo_ddr_rd_en;

    assign S_ddr_user_addr     = S_vi_ddr_wr_en ? S_vi_ddr_wr_addr :
                                 S_vo_ddr_rd_en ? S_vo_ddr_rd_addr : 'd0;

    assign S_ddr_user_wr_data  = S_vi_ddr_wr_data;


    assign S_video_out_rst_n = S_hdmi_rst_n;

    video_out u_video_out(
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
        .O_vdieo_data        ( S_video_rd_data      ),
        .O_ddr_fifo_overflow_sticky(S_probe_read_overflow),
        .O_ddr_unexpected_return_sticky(S_probe_unexpected_return),
        .O_display_fifo_underflow_sticky(S_probe_display_underflow)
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
        .DEBUG_MODE ( 0    ),
        .SHOW_OVERLAY( 0   )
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
    // Dedicated measurement build: omit display denoise, preserve upstream ISP.
    assign {S_detail_vsync,S_detail_hsync,S_detail_de,S_detail_data} =
           {S_hdmi_out_vsync,S_hdmi_out_hsync,S_hdmi_out_de,S_hdmi_out_data};
    assign {S_chroma_e,S_chroma_a,S_chroma_l,S_chroma_c,S_chroma_r,S_chroma_d}=120'd0;

    xt_rgb_diagnostic_hdmi u_xt_rgb_diagnostic(
        .I_clk(S_hdmi_pixel_clk), .I_rst_n(S_hdmi_rst_n),
        .I_video_vsync(S_detail_vsync), .I_video_hsync(S_detail_hsync),
        .I_video_de(S_detail_de), .I_video_data(S_detail_data),
        .O_video_vsync(S_diag_vsync), .O_video_hsync(S_diag_hsync),
        .O_video_de(S_diag_de), .O_video_data(S_diag_data),
        .O_valid(), .O_count(), .O_dark(), .O_high(), .O_mean(), .O_min(), .O_max()
    );

    // SC520 RAW bypass; no inherited SC500 tone curve.
    xt_osd_overlay #(.BRIGHTNESS_COMPARE(1'b0), .BRIGHTNESS_FULL(1'b0),
                     .BRIGHTNESS_MILD_COMPARE(1'b0), .CHROMA_STATS(1'b1), .CHROMA_VERSION(8'h60)) u_xt_osd_overlay(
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


    wire S_sc520_camera_publish, S_sc520_camera_valid;
    wire [159:0] S_sc520_camera_local,S_sc520_camera_hdmi;
    wire S_sc520_frame_toggle;
    sc520_monitor u_sc520_monitor(
        .I_clk(S_csi_rx_clk),.I_rst_n(S_rst_n),
        .I_hs_valid(S_hs_rx_valid),.I_hs_data(S_hs_rx_data),
        .I_frame_start(S_csi_frame_start),.I_frame_end(S_csi_frame_end),.I_lane_error(S_lane_error),
        .I_valid(S_axis_tvalid),.I_user(S_axis_tuser),.I_last(S_axis_tlast),.I_data(S_axis_tdata),
        .O_publish(S_sc520_camera_publish),.O_snapshot(S_sc520_camera_local),.O_frame_toggle(S_sc520_frame_toggle)
    );
    sc520_mailbox #(.WIDTH(160)) u_sc520_video_mailbox(
        .I_src_clk(S_csi_rx_clk),.I_src_rst_n(S_rst_n),.I_publish(S_sc520_camera_publish),
        .I_src_payload(S_sc520_camera_local),.I_dst_clk(S_hdmi_pixel_clk),.I_dst_rst_n(S_hdmi_rst_n),
        .O_dst_valid(S_sc520_camera_valid),.O_dst_payload(S_sc520_camera_hdmi)
    );
    sc520_mailbox #(.WIDTH(3)) u_sc520_probe_mailbox(
        .I_src_clk(S_csi_rx_clk),.I_src_rst_n(S_rst_n),.I_publish(S_sc520_camera_publish),
        .I_src_payload(S_probe_active),.I_dst_clk(S_hdmi_pixel_clk),.I_dst_rst_n(S_hdmi_rst_n),
        .O_dst_valid(),.O_dst_payload(S_probe_hdmi)
    );
    // Each bit is independent sticky state. This is not an asynchronous count bus.
    always @(posedge S_hdmi_pixel_clk or negedge S_hdmi_rst_n) begin
        if(!S_hdmi_rst_n) begin S_probe_fault_sync1<=0;S_probe_fault_sync2<=0;end
        else begin
            S_probe_fault_sync1<={S_probe_camera_overflow,S_probe_write_underflow,
                (S_probe_read_overflow | S_probe_unexpected_return),S_probe_display_underflow};
            S_probe_fault_sync2<=S_probe_fault_sync1;
        end
    end

    reg S_sc520_hs_seen;
    reg [1:0] S_sc520_hs_sync;
    always @(posedge S_csi_rx_clk or negedge S_rst_n) begin
        if(!S_rst_n) S_sc520_hs_seen<=0;
        else if(S_hs_rx_valid) S_sc520_hs_seen<=1;
    end
    always @(posedge S_24m_clk or negedge S_rst_n) begin
        if(!S_rst_n) S_sc520_hs_sync<=0;
        else S_sc520_hs_sync<={S_sc520_hs_sync[0],S_sc520_hs_seen};
    end
    wire S_sc520_status_publish;
    wire [79:0] S_sc520_status_local,S_sc520_status_hdmi;
    sc520_status_cdc u_sc520_status(
        .I_clk(S_24m_clk),.I_rst_n(S_rst_n),.I_frame_toggle(S_sc520_frame_toggle),
        .I_config({S_sc520_id,S_cam_cfg_done,S_sc520_readback,S_sc520_id_ok,
            S_sc520_error,S_sc520_phase,S_sc520_address,S_sc520_read,S_sc520_expected,S_sc520_hs_sync[1],4'd0}),
        .O_publish(S_sc520_status_publish),.O_payload(S_sc520_status_local)
    );
    sc520_mailbox #(.WIDTH(80)) u_sc520_config_mailbox(
        .I_src_clk(S_24m_clk),.I_src_rst_n(S_rst_n),.I_publish(S_sc520_status_publish),
        .I_src_payload(S_sc520_status_local),.I_dst_clk(S_hdmi_pixel_clk),.I_dst_rst_n(S_hdmi_rst_n),
        .O_dst_valid(),.O_dst_payload(S_sc520_status_hdmi)
    );
    wire S_sc520_vs,S_sc520_hs,S_sc520_de;
    wire [23:0] S_sc520_rgb;
    sc520_hud #(.DIAGNOSTIC(0), .DETAILS(1), .PROFILE(5), .PROBE(1)) u_sc520_hud(
        .I_clk(S_hdmi_pixel_clk),.I_rst_n(S_hdmi_rst_n),
        .I_vs(S_xt_hdmi_vsync),.I_hs(S_xt_hdmi_hsync),.I_de(S_xt_hdmi_de),.I_rgb(S_xt_hdmi_data),
        .I_config(S_sc520_status_hdmi),.I_camera(S_sc520_camera_hdmi),.I_camera_valid(S_sc520_camera_valid),
        .I_probe(S_probe_hdmi),.I_fault(S_probe_fault_sync2),
        .O_vs(S_sc520_vs),.O_hs(S_sc520_hs),.O_de(S_sc520_de),.O_rgb(S_sc520_rgb)
    );

    hdmi_tx u_hdmi_tx(
        .I_pixel_clk        ( S_hdmi_pixel_clk  ),
        .I_serial_clk       ( S_hdmi_serial_clk ),
        .I_rst              ( ~S_hdmi_rst_n     ),
        .I_key_in           ( 1'b0              ),
        .I_edid_read_trig   ( 1'b0              ),
        .O_edid_read_valid  (                   ),
        .O_edid_read_data   (                   ),
        .I_video_rgb_enable ( 1'b1              ),
        .I_video_in_vs      ( S_sc520_vs        ),
        .I_video_in_de      ( S_sc520_de        ),
        .I_video_in_user    ( 1'b0              ),
        .I_video_in_valid   ( 1'b0              ),
        .I_video_in_last    ( 1'b0              ),
        .O_video_in_ready   (                   ),
        .I_video_in_data    ( S_sc520_rgb       ),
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
