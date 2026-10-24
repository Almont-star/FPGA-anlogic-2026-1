set root {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261024_video_extensions_L04}
cd $root/builds/video_L04_r4_AE56/phy_1
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project camera_to_dsi_display.prj -noanalyze
import_db camera_to_dsi_display_pr.db
update_timing -mode final
export_sdc -file $root/tests/r4_AE56_final_export.sdc
report_timing_exception -file $root/tests/r4_AE56_final_exceptions.timing
report_path_skew
report_timing_path -from [get_regs {u_ext_status/req_meta}] -to [get_regs {u_ext_status/req_sync}] -file $root/tests/r4_AE56_status_sync.timing
report_timing_path -from [get_regs {u_ext_status/hold_data[23]}] -to [get_regs {u_ext_status/O_payload[23]}] -file $root/tests/r4_AE56_status_payload.timing
report_timing_path -from [get_regs {u_ext_stats/req_meta}] -to [get_regs {u_ext_stats/req_sync}] -file $root/tests/r4_AE56_u_ext_stats_req.timing
report_timing_path -from [get_regs {u_ext_stats/ack_meta}] -to [get_regs {u_ext_stats/ack_sync}] -file $root/tests/r4_AE56_u_ext_stats_ack.timing
report_timing_path -from [get_regs {u_ext_hud_control/req_meta}] -to [get_regs {u_ext_hud_control/req_sync}] -file $root/tests/r4_AE56_u_ext_hud_control_req.timing
report_timing_path -from [get_regs {u_ext_hud_control/ack_meta}] -to [get_regs {u_ext_hud_control/ack_sync}] -file $root/tests/r4_AE56_u_ext_hud_control_ack.timing
report_timing_path -from [get_regs {u_ext_latency/u_capture_meta/req_meta}] -to [get_regs {u_ext_latency/u_capture_meta/req_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_capture_meta_req.timing
report_timing_path -from [get_regs {u_ext_latency/u_capture_meta/ack_meta}] -to [get_regs {u_ext_latency/u_capture_meta/ack_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_capture_meta_ack.timing
report_timing_path -from [get_regs {u_ext_latency/u_display_epoch/req_meta}] -to [get_regs {u_ext_latency/u_display_epoch/req_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_display_epoch_req.timing
report_timing_path -from [get_regs {u_ext_latency/u_display_epoch/ack_meta}] -to [get_regs {u_ext_latency/u_display_epoch/ack_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_display_epoch_ack.timing
report_timing_path -from [get_regs {u_ext_latency/u_read_meta/req_meta}] -to [get_regs {u_ext_latency/u_read_meta/req_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_read_meta_req.timing
report_timing_path -from [get_regs {u_ext_latency/u_read_meta/ack_meta}] -to [get_regs {u_ext_latency/u_read_meta/ack_sync}] -file $root/tests/r4_AE56_u_ext_latency_u_read_meta_ack.timing
report_timing_path -from [get_regs {u_ext_status/ack_meta}] -to [get_regs {u_ext_status/ack_sync}] -file $root/tests/r4_AE56_status_ack.timing
puts EXT_BOUND_AUDIT_DONE
