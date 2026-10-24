# L02 additions; the five frozen 20 constraint files remain byte-identical.
set_false_path -from [get_ports {I_link_ack}] -to [get_regs {u_image_tx/u_byte_tx/ack_meta}]
set_false_path -from [get_ports {I_link_return}] -to [get_regs {u_image_tx/u_uart_rx/rx_meta}]
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[0]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[1]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[2]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[3]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[4]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[5]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[6]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_data[7]}] -datapath_only 20.000
set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {O_link_req}] -datapath_only 20.000

# L03 independent result parser shares the physical return UART.
set_false_path -from [get_ports {I_link_return}] -to [get_regs {u_cnn_result_rx/u_uart_rx/rx_meta}]
set_false_path -from [get_regs {u_cnn_roi_overlay/request_toggle}] -to [get_regs {u_cnn_roi_overlay/request_meta}]
set_false_path -from [get_regs {u_cnn_roi_overlay/ack_toggle}] -to [get_regs {u_cnn_roi_overlay/ack_meta}]
set_false_path -from [get_regs {u_cnn_roi_overlay/mailbox[0]}] -to [get_regs {u_cnn_roi_overlay/displayed[0]}]
set_false_path -from [get_regs {u_cnn_roi_overlay/mailbox[1]}] -to [get_regs {u_cnn_roi_overlay/displayed[1]}]
set_false_path -from [get_regs {u_cnn_roi_overlay/mailbox[2]}] -to [get_regs {u_cnn_roi_overlay/displayed[2]}]
