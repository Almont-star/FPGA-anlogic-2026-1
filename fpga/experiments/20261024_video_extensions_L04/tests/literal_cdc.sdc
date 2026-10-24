set_false_path -from [get_regs {u_ext_status/req}] -to [get_regs {u_ext_status/req_meta}]
set_max_delay -from [get_regs {u_ext_status/hold_data[23]}] -to [get_regs {u_ext_status/O_payload[23]}] -datapath_only 10.000
