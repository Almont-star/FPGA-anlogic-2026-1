source {C:/Users/35087/Desktop/FPGA-local-tools/scripts/DefaultFlow.tcl}
set cdc_report [open cdc_objects.txt w]
set cdc_name {u_image_tx/u_byte_tx/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_tx/u_byte_tx/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_tx/u_uart_rx/rx_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_tx/u_uart_rx/rx_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_snapshot/done_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_snapshot/done_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_snapshot/release_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_image_snapshot/release_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {S_image_reset_sync[0]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {S_image_reset_sync[1]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_result_rx/u_uart_rx/rx_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_result_rx/u_uart_rx/rx_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_roi_overlay/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_roi_overlay/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_roi_overlay/request_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_cnn_roi_overlay/request_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_stats/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_stats/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_stats/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_stats/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_status/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_status/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_status/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_status/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_hud_control/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_hud_control/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_hud_control/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_hud_control/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_meta/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_meta/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_meta/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_meta/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_display_epoch/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_display_epoch/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_display_epoch/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_display_epoch/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_read_meta/req_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_read_meta/req_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_read_meta/ack_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_read_meta/ack_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_ae/enable_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_ae/enable_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/cap_fault_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/cap_fault_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/fault_meta}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/fault_sync}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[0]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[1]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[2]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[3]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[4]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[5]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[6]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[7]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[8]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[9]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[10]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[11]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[12]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[13]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[14]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[15]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[16]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[17]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[18]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[19]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[20]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[21]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[22]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[23]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[24]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[25]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[26]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[27]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[28]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[29]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[30]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_meta[31]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[0]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[1]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[2]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[3]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[4]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[5]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[6]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[7]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[8]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[9]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[10]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[11]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[12]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[13]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[14]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[15]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[16]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[17]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[18]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[19]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[20]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[21]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[22]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[23]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[24]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[25]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[26]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[27]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[28]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[29]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[30]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_capture_time/gray_sync[31]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[0]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[1]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[2]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[3]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[4]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[5]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[6]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[7]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[8]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[9]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[10]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[11]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[12]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[13]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[14]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[15]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[16]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[17]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[18]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[19]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[20]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[21]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[22]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[23]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[24]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[25]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[26]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[27]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[28]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[29]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[30]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_meta[31]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[0]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[1]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[2]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[3]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[4]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[5]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[6]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[7]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[8]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[9]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[10]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[11]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[12]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[13]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[14]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[15]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[16]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[17]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[18]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[19]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[20]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[21]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[22]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[23]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[24]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[25]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[26]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[27]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[28]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[29]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[30]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
set cdc_name {u_ext_latency/u_output_time/gray_sync[31]}
set cdc_objects [get_regs $cdc_name]
puts $cdc_report "$cdc_name|$cdc_objects"
if {[llength $cdc_objects] != 1} { error [format {ERROR: exact CDC register missing: %s} $cdc_name] }
report_nets $cdc_name -connection
close $cdc_report
puts CDC_OBJECTS_PASS
