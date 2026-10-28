create_clock -name sys_clk_50m -period 20.000 [get_ports I_sys_clk]
derive_clocks
# External asynchronous signals: cut only the first synchronizer stage.
# Later synchronizer stages still have ordinary single-clock timing checks.
set_false_path -from [get_ports I_uart_rx] -to [get_regs {soc/uart/rx1}]
# r16 production has no BREAK reporter/synchronizer; no constraint on a removed
# register. UART rx1 is still synchronized above. Diagnostic re-builds need
# their own matching hierarchy/CDC constraints and full re-validation.
set_false_path -from [get_regs {bridge/toggle}] -to [get_regs {bridge/req_sync1}]
set_false_path -from [get_regs {bridge/ack}] -to [get_regs {bridge/ack_sync1}]
set_false_path -to [get_regs {calib_pipe[0]}]
# Board reset is asynchronous; every user clock domain has a release synchronizer.
set_false_path -from [get_ports I_rst_n]
# Stable-payload mailbox. Request payload stays fixed until returned ack; return
# payload stays fixed through the two-stage ack. Bound routing to ONE receiver
# period, less than the guaranteed >=2-stage control flight. No blanket cut of
# all CPU/DDR paths, and no false path on these data buses.
# SOURCE-only bounds survive physical packing. In r16 v2, bridge-state flipflops
# were packed into cells named soc/cpu/reg_out_b1[*]; destination bridge/* then
# MISSED a held_wr CDC enable (spuriously checked at 2.5ns phase difference).
# Bound ALL fanout of precisely these stable mailbox payload registers instead:
# no global clock-domain cut and no increased 7.5ns/20ns data-delay allowance.
# Self-hold fanout is also constrained. req/ack synchronizer stage2 paths remain
# ordinary single-clock paths. Receiver observes payload only after stage2.
set_max_delay -datapath_only 7.500 -from [get_regs {bridge/held_addr[*] bridge/held_data[*] bridge/held_wr}]
set_max_delay -datapath_only 20.000 -from [get_regs {bridge/return_data[*] bridge/return_error}]
# Status LEDs and UART are asynchronous outputs, NOT a source-synchronous bus.
set_false_path -to [get_ports {O_led[*]}]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_uart_tx]

# L06 request/data are asynchronous but held for the four-phase handshake.
set_false_path -from [get_ports I_link_req] -to [get_regs {link/byte_rx/req_meta}]
set_false_path -from [get_ports {I_link_data[0]}] -to [get_regs {link/byte_rx/data_meta[0]}]
set_false_path -from [get_ports {I_link_data[1]}] -to [get_regs {link/byte_rx/data_meta[1]}]
set_false_path -from [get_ports {I_link_data[2]}] -to [get_regs {link/byte_rx/data_meta[2]}]
set_false_path -from [get_ports {I_link_data[3]}] -to [get_regs {link/byte_rx/data_meta[3]}]
set_false_path -from [get_ports {I_link_data[4]}] -to [get_regs {link/byte_rx/data_meta[4]}]
set_false_path -from [get_ports {I_link_data[5]}] -to [get_regs {link/byte_rx/data_meta[5]}]
set_false_path -from [get_ports {I_link_data[6]}] -to [get_regs {link/byte_rx/data_meta[6]}]
set_false_path -from [get_ports {I_link_data[7]}] -to [get_regs {link/byte_rx/data_meta[7]}]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_link_ack]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_link_return]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_flash_csn]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_flash_clk]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_flash_d0]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_flash_d2]
set_max_delay -datapath_only 20.000 -from [get_clocks {sys_clk_50m}] -to [get_ports O_flash_d3]
set_input_delay -clock [get_clocks {sys_clk_50m}] -max 12.000 [get_ports I_flash_d1]
set_input_delay -clock [get_clocks {sys_clk_50m}] -min 1.000 [get_ports I_flash_d1]
