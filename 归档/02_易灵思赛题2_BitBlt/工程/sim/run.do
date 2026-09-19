if {[file exists work]} {vdel -lib work -all}
vlib work
vlog -sv ../rtl/bitblt_full.v ../rtl/line_fifo_128.v ../rtl/axi_burst_master.v ../rtl/video_timing_640x480.v ../rtl/framebuffer_reader.v ../rtl/task2_preboard_top.v ../tb/tb_bitblt_full.sv ../tb/tb_video_timing.sv
vsim -c tb_bitblt_full -do "run -all; quit -f"
