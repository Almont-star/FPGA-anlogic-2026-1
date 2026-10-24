set root {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261024_video_extensions_L04}
cd $root/builds/video_L04_r1/phy_1
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project camera_to_dsi_display.prj -noanalyze
import_db camera_to_dsi_display_pr.db
read_sdc $root/integration/video_extensions.sdc
update_timing -mode final
report_timing_summary -file $root/tests/r1_cdc_recheck.timing
report_timing_status -file $root/tests/r1_cdc_recheck.ts
puts EXT_CONSTRAINT_TIMING_CHECK_DONE
