import_device ph1_35p.db -package PH1P35MDG324 -speed 3
import_db {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261031_dual_board_perf_L11/builds/ai_L11_rows_r1/phy_1/camera_to_dsi_display_pr.db}
update_timing -mode final
write_verilog {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261031_dual_board_perf_L11/builds/ai_L11_rows_r1/physical_cdc/routed_identity.v}
report_clock_summary -file {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261031_dual_board_perf_L11/builds/ai_L11_rows_r1/physical_cdc/clocks.rpt}
export_sdc -file {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261031_dual_board_perf_L11/builds/ai_L11_rows_r1/physical_cdc/effective.sdc}
puts L11_ROUTED_IDENTITY_EXPORTED
exit 0
