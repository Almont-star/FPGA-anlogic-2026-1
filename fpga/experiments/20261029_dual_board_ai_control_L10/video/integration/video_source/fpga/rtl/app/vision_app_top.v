`include "xt_params.vh"
// Module: vision_app_top; custom-logic integration boundary for the formal TD design.
// Clock/reset: ISP and HDMI domains, each synchronous active-low reset. It contains no pixel algorithm.
// Interfaces: RGB96 stream in/out on ISP side; RGB24 HDMI mixer stream in/out on display side.
// Resources/timing: sum of instantiated app modules; CDC isolates all multi-bit metadata.
// TODO(阶段3): move the existing wrapper's individual app instances to this boundary after TD compile check.
module vision_app_top #(
 parameter[11:0] IMG_WIDTH=`XT_IMG_WIDTH,IMG_HEIGHT=`XT_IMG_HEIGHT,MIN_BOX_SIZE=`XT_MIN_BOX_SIZE,
 ROI_X0=`XT_ROI_X0,ROI_X1=`XT_ROI_X1,ROI_Y0=`XT_ROI_Y0,ROI_Y1=`XT_ROI_Y1,
 parameter[19:0] MIN_RED_PIXELS=`XT_MIN_RED_PIXELS,MIN_ROI_RED_PIXELS=`XT_MIN_ROI_RED_PIXELS,
 parameter integer CONFIRM_FRAMES=`XT_INTRUSION_CONFIRM_FRAMES,KEY_DEBOUNCE_CYCLES=1_000_000,KEY_COUNT_WIDTH=20
)(
 input wire I_isp_clk,I_isp_rst_n,input wire[3:0]I_key_n,input wire I_sw1,I_sw4,
 input wire[95:0]I_isp_tdata,input wire I_isp_tlast,I_isp_tuser,I_isp_tvalid,
 output wire[95:0]O_isp_tdata,output wire O_isp_tlast,O_isp_tuser,O_isp_tvalid,
 input wire I_hdmi_clk,I_hdmi_rst_n,input wire I_hdmi_vsync,I_hdmi_hsync,I_hdmi_de,input wire[23:0]I_hdmi_data,
 output wire O_hdmi_vsync,O_hdmi_hsync,O_hdmi_de,output wire[23:0]O_hdmi_data,
 output wire[3:0]O_led,output wire O_buzzer_n);
 wire[3:0]S_key,S_display_key,S_alternate_key;wire[1:0]S_switch;wire[2:0]S_style,S_style_requested,S_style_displayed;wire[1:0]S_mode_requested,S_mode_displayed;wire S_enhance_active;wire[1:0]S_mode,S_preset;wire S_armed,S_clear,S_done,S_target,S_detected,S_motion,S_intrusion,S_alarm;
 wire[19:0]S_pixels,S_roi_pixels;wire[11:0]S_x0,S_x1,S_y0,S_y1;wire[15:0]S_count;wire[76:0]S_meta;wire S_meta_valid;
 reg S_publish_d1,S_publish_d2;
 always@(posedge I_isp_clk)begin
  if(!I_isp_rst_n)begin S_publish_d1<=0;S_publish_d2<=0;end
  else begin S_publish_d1<=S_done;S_publish_d2<=S_publish_d1;end
 end
 key_control #(.DEBOUNCE_CYCLES(KEY_DEBOUNCE_CYCLES),.COUNT_WIDTH(KEY_COUNT_WIDTH))u_key(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_key_n(I_key_n),.O_press(S_key));
 switch_control #(.DEBOUNCE_CYCLES(KEY_DEBOUNCE_CYCLES),.COUNT_WIDTH(KEY_COUNT_WIDTH))u_switch(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_switch({I_sw4,I_sw1}),.O_switch(S_switch));
 key_bank_router u_router(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_display_bank(S_switch[0]),.I_key_press(S_key),.O_display_press(S_display_key),.O_alternate_press(S_alternate_key));
 mode_control u_mode(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_key_press(S_display_key),.I_frame_start(I_isp_tuser),.O_mode_active(S_mode),.O_threshold_preset(S_preset),.O_style_active(S_style),.O_mode_requested(S_mode_requested),.O_style_requested(S_style_requested),.O_armed(S_armed),.O_clear_count(S_clear));
 xt_video_pipeline_96 #(.IMG_WIDTH(IMG_WIDTH),.IMG_HEIGHT(IMG_HEIGHT),.MIN_BOX_SIZE(MIN_BOX_SIZE),.MIN_RED_PIXELS(MIN_RED_PIXELS),.ROI_X0(ROI_X0),.ROI_X1(ROI_X1),.ROI_Y0(ROI_Y0),.ROI_Y1(ROI_Y1))u_pipeline(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_mode(S_mode_requested),.I_preset(S_preset),.I_style(S_style_requested),.I_enhance(~S_switch[1]),.O_mode_displayed(S_mode_displayed),.O_style_displayed(S_style_displayed),.O_enhance_active(S_enhance_active),.I_tdata(I_isp_tdata),.I_tlast(I_isp_tlast),.I_tuser(I_isp_tuser),.I_tvalid(I_isp_tvalid),.O_tdata(O_isp_tdata),.O_tlast(O_isp_tlast),.O_tuser(O_isp_tuser),.O_tvalid(O_isp_tvalid),.O_frame_done(S_done),.O_target_valid(S_target),.O_pixel_count(S_pixels),.O_roi_pixel_count(S_roi_pixels),.O_min_x(S_x0),.O_max_x(S_x1),.O_min_y(S_y0),.O_max_y(S_y1));
 motion_intrusion #(.MIN_ROI_RED_PIXELS(MIN_ROI_RED_PIXELS),.CONFIRM_FRAMES(CONFIRM_FRAMES))u_motion(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_frame_done(S_done),.I_armed(S_armed),.I_target_valid(S_target),.I_roi_pixel_count(S_roi_pixels),.I_min_x(S_x0),.I_max_x(S_x1),.I_min_y(S_y0),.I_max_y(S_y1),.O_detected(S_detected),.O_motion(S_motion),.O_intrusion(S_intrusion));
 alert_control u_alert(.I_clk(I_isp_clk),.I_rst_n(I_isp_rst_n),.I_armed(S_armed),.I_intrusion(S_intrusion),.I_clear_count(S_clear),.I_detected(S_detected),.I_motion(S_motion),.O_alarm_active(S_alarm),.O_alarm_count(S_count),.O_buzzer_n(O_buzzer_n),.O_led(O_led));
 frame_metadata_cdc #(.WIDTH(77))u_cdc(.I_src_clk(I_isp_clk),.I_src_rst_n(I_isp_rst_n),.I_publish(S_publish_d2),.I_src_payload({S_style_displayed,S_enhance_active,S_switch[0],S_armed,S_detected,S_motion,S_alarm,S_mode_displayed,S_preset,S_count,S_x0,S_x1,S_y0,S_y1}),.I_dst_clk(I_hdmi_clk),.I_dst_rst_n(I_hdmi_rst_n),.O_dst_valid(S_meta_valid),.O_dst_payload(S_meta));
 xt_osd_overlay #(.ROI_X0(ROI_X0),.ROI_X1(ROI_X1),.ROI_Y0(ROI_Y0),.ROI_Y1(ROI_Y1))u_osd(.I_clk(I_hdmi_clk),.I_rst_n(I_hdmi_rst_n),.I_video_vsync(I_hdmi_vsync),.I_video_hsync(I_hdmi_hsync),.I_video_de(I_hdmi_de),.I_video_data(I_hdmi_data),.I_style(S_meta[76:74]),.I_enhance(S_meta[73]),.I_key_bank(S_meta[72]),.I_mode(S_meta[67:66]),.I_preset(S_meta[65:64]),.I_armed(S_meta[71]),.I_detected(S_meta[70]),.I_motion(S_meta[69]),.I_alarm(S_meta[68]),.I_alarm_count(S_meta[63:48]),.I_min_x(S_meta[47:36]),.I_max_x(S_meta[35:24]),.I_min_y(S_meta[23:12]),.I_max_y(S_meta[11:0]),.O_video_vsync(O_hdmi_vsync),.O_video_hsync(O_hdmi_hsync),.O_video_de(O_hdmi_de),.O_video_data(O_hdmi_data));
endmodule
