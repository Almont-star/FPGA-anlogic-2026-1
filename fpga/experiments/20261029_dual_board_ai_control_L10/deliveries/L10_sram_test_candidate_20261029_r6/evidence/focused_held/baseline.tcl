if {[file exists baseline_complete.txt]} {error {Preserve baseline}}
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
import_db {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261029_dual_board_ai_control_L10/video/builds/video_L10_video_r5/phy_1/camera_to_dsi_display_pr.db}
update_timing -mode final
report_clock_summary -file original_clocks.rpt
report_timing_path -file baseline_sys_pix.rpt -from [get_regs {u_cnn_roi_overlay/mode_mailbox[1]}] -to [get_regs {u_cnn_roi_overlay/desired_mode[1]}] -ep_num 1 -path_num 1
report_timing_path -file baseline_cap.rpt -from [get_regs {u_ai_snapshot_control/cap_epoch[0]}] -to [get_regs {u_ai_snapshot_control/cap_epoch[0]}] -ep_num 1 -path_num 1
set f [open baseline_complete.txt w]; puts $f BASELINE_COMPLETE; close $f
exit 0
