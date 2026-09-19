if {[file exists work]} {vdel -lib work -all}
vlib work
vlog -sv ../rtl/video_timing_640x480.v ../tb/tb_video_timing.sv
vsim -c tb_video_timing -do "run -all; quit -f"
