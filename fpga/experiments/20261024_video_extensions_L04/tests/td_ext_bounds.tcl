set root {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261024_video_extensions_L04}
cd $root/builds/video_L04_r1/phy_1
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project camera_to_dsi_display.prj -noanalyze
import_db camera_to_dsi_display_pr.db
read_sdc $root/tests/flat_cdc.sdc
update_timing -mode final
export_sdc -file $root/tests/r1_flat_export.sdc
report_timing_exception -file $root/tests/r1_flat_exceptions.timing
report_path_skew
report_timing_path -from [get_regs {u_ext_status/req_meta}] -to [get_regs {u_ext_status/req_sync}] -file $root/tests/r1_status_sync.timing
report_timing_path -from [get_regs {u_ext_status/hold_data[23]}] -to [get_regs {u_ext_status/O_payload[23]}] -file $root/tests/r1_status_payload.timing
puts EXT_BOUND_AUDIT_DONE
