create_clock -name {sys_clk_50m} -period 20.000 -waveform {0.000 10.000} [get_ports {I_sys_clk}]
create_clock -name {mipi_rx_ck_pad} -period 2.415 -waveform {0.000 1.2075} [get_ports {IO_rx_clk_pad_p}]

derive_clocks

rename_clock -name {pll_clk_100m} [get_clocks {u_PLL/ph1p_phy_pll_wrapper_25a56e5ce2f9_Inst/u_PH1P_PHY_PLL.clkc[0]}]
rename_clock -name {pll_clk_24m} [get_clocks {u_PLL/ph1p_phy_pll_wrapper_25a56e5ce2f9_Inst/u_PH1P_PHY_PLL.clkc[1]}]
rename_clock -name {HDMI_PIXEL_CLK} [get_clocks {u_PLL/ph1p_phy_pll_wrapper_25a56e5ce2f9_Inst/u_PH1P_PHY_PLL.clkc[4]}]
rename_clock -name {HDMI_SERIAL_CLK} [get_clocks {u_PLL/ph1p_phy_pll_wrapper_25a56e5ce2f9_Inst/u_PH1P_PHY_PLL.clkc[5]}]

rename_clock -name {MIPI_RX_BYTE_CLK} [get_clocks {u_mipi_dphy_rx_ph1p_mipiio_wrapper/u_ph1p_mipiio_rx_wrapper/u_PH1P_LOGIC_DPHY_MIPI_RX.o_fabric_div4_8_clk}]


set_clock_groups -asynchronous \
    -group [get_clocks {mipi_rx_ck_pad MIPI_RX_BYTE_CLK}] \
    -group [get_clocks {sys_clk_50m pll_clk_100m pll_clk_24m HDMI_PIXEL_CLK HDMI_SERIAL_CLK}] \
    -group [get_clocks {u_ph1p35_324_ddr_wrapper/u_ddr2/ddr_clk u_ph1p35_324_ddr_wrapper/u_ddr2/usr_clk}]


# The status mailbox holds its bus until the return acknowledge. Request and
# acknowledge have two synchronizer stages. Bound bundled data to one HDMI
# cycle, below the three-cycle request-to-capture window; preserve internal STA.
set_max_delay -datapath_only 13.000 -from [get_regs {u_sc520_config_mailbox/S_hold*}] -to [get_regs {u_sc520_config_mailbox/O_dst_payload*}]
set_false_path -to [get_regs {u_sc520_config_mailbox/S_req_d1* u_sc520_config_mailbox/S_ack_s1*}]

# Stable RAW snapshot, held until HDMI returns its acknowledgement.
set_max_delay -datapath_only 13.000 -from [get_regs {u_sc520_video_mailbox/S_hold*}] -to [get_regs {u_sc520_video_mailbox/O_dst_payload*}]
set_false_path -to [get_regs {u_sc520_video_mailbox/S_req_d1* u_sc520_video_mailbox/S_ack_s1*}]

# Diagnostic selection uses the same held-bus handshake, not a sampled mode bus.
set_max_delay -datapath_only 13.000 -from [get_regs {u_sc520_probe_mailbox/S_hold*}] -to [get_regs {u_sc520_probe_mailbox/O_dst_payload*}]
set_false_path -to [get_regs {u_sc520_probe_mailbox/S_req_d1* u_sc520_probe_mailbox/S_ack_s1*}]

# Five ROI snapshots share one acknowledged, held payload across clock domains.
# Fault bits only rise until reset; each has its own two-stage synchronizer.
set_false_path -to [get_regs {S_probe_fault_sync1*}]
# FIFO reset release acknowledgement crosses from HDMI to DDR through two flops.
set_false_path -to [get_regs {u_video_out/S_display_ready_sync1}]
