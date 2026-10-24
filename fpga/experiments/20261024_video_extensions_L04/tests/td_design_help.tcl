set root {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261024_video_extensions_L04}
cd $root/builds/video_L04_r1/phy_1
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project camera_to_dsi_display.prj -noanalyze
import_db camera_to_dsi_display_pr.db
help
