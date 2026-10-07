set batch {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261007_all_modes_optimized}
foreach candidate {optimized17} {
    set phy "$batch/$candidate/fpga/xt_vision/td_project/chroma_${candidate}_r1/phy_1"
    if {![file exists "$phy/.opt_route.end.f"]} {error "Route not complete: $candidate"}
    cd $phy
    import_device ph1_35p.db -package PH1P35MDG324 -speed 3
    open_project "$phy/camera_to_dsi_display.prj" -noanalyze
    import_db "$phy/camera_to_dsi_display_pr.db"
    update_timing -mode final
    foreach check {setup hold} {
        puts "SYNCHRONIZED_RESET_NET_BEGIN $candidate $check"
        if {$check eq "hold"} {
            report_nets {u_xt_chroma_denoise/I_rst_n} -connection -mode final -timing -hold -pin_display_limit 10000
        } else {
            report_nets {u_xt_chroma_denoise/I_rst_n} -connection -mode final -timing -pin_display_limit 10000
        }
        puts "SYNCHRONIZED_RESET_NET_END $candidate $check"
    }
    close_project
}
puts {RESET_TIMING_R1_EXPORT_COMPLETE}
