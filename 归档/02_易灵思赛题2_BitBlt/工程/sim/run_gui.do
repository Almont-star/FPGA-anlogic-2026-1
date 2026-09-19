if {[file exists work]} {vdel -lib work -all}
vlib work
vlog -sv ../rtl/bitblt_full.v ../rtl/line_fifo_128.v ../rtl/axi_burst_master.v ../rtl/video_timing_640x480.v ../rtl/task2_preboard_top.v ../tb/tb_bitblt_full.sv
vsim -voptargs="+acc" tb_bitblt_full
add wave -divider {APB control}
add wave sim:/tb_bitblt_full/clk sim:/tb_bitblt_full/resetn sim:/tb_bitblt_full/apb_*
add wave -divider {BitBlt state}
add wave sim:/tb_bitblt_full/dut/busy_reg sim:/tb_bitblt_full/dut/done_reg sim:/tb_bitblt_full/dut/state sim:/tb_bitblt_full/dut/row_work sim:/tb_bitblt_full/dut/col_work
add wave -divider {Memory}
add wave sim:/tb_bitblt_full/mem_*
wave zoom full
