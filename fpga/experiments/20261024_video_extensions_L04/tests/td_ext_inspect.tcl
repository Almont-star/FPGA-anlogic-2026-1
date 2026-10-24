set root {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261024_video_extensions_L04}
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project $root/builds/video_L04_r1/syn_1/camera_to_dsi_display.prj -noanalyze
import_db $root/builds/video_L04_r1/syn_1/camera_to_dsi_display_gate.db
foreach pattern {u_ext_stats/* u_ext_ae/enable* u_ext_status/* u_ext_hud_control/* u_ext_latency/u_capture_meta/* u_ext_latency/u_display_epoch/* u_ext_latency/u_read_meta/* u_ext_latency/*fault* u_ext_latency/u_capture_time/* u_ext_latency/u_output_time/* u_ext_latency/sys_gray*} {
 puts "EXT_REGS $pattern|[get_regs $pattern]"
}
set_max_skew -help
report_path_skew -help
report_timing -help
