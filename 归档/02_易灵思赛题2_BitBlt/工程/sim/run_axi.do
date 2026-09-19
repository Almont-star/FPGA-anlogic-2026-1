if {[file exists work]} {vdel -lib work -all}
vlib work
vlog -sv ../rtl/axi_burst_master.v ../tb/tb_axi_burst.sv
vsim -c tb_axi_burst -do "run -all; quit -f"
