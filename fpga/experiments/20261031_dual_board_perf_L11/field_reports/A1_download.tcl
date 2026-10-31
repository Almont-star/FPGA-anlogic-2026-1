set rc [catch {download -bit {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261031_dual_board_perf_L11/deliveries/L11_sram_test_candidate_20261031_r1/rollback/AI_L09.bit} -mode jtag -spd 7 -cable 0} result]
puts "SRAM_RESULT_RC=$rc RESULT=$result"
if {$rc != 0} {exit 1}
puts "SRAM_COMMAND_RETURNED"
exit
