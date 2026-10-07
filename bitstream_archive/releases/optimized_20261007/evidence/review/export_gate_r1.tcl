set batch {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261007_all_modes_optimized}
foreach candidate {optimized17} {
    set gate_dir "$batch/$candidate/fpga/xt_vision/td_project/chroma_${candidate}_r1/syn_1"
    set output_file "$batch/review/mapped_${candidate}_r1.v"
    if {![file exists "$gate_dir/.opt_gate.end.f"]} {error "Synthesis has not completed: $candidate"}
    if {[file exists $output_file]} {error "Refusing mapped output overwrite"}
    cd $gate_dir
    import_device ph1_35p.db -package PH1P35MDG324 -speed 3
    open_project "$gate_dir/camera_to_dsi_display.prj" -noanalyze
    import_db "$gate_dir/camera_to_dsi_display_gate.db"
    write_verilog $output_file
    puts "CHROMA_GATE_EXPORT_PASS $candidate r1"
    close_project
}
puts {CHROMA_GATE_R1_EXPORT_COMPLETE}
