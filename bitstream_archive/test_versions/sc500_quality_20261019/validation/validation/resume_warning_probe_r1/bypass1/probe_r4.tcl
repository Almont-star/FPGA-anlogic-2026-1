cd {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261019_sc500_quality/validation/resume_warning_probe_r1/bypass1}
import_device ph1_35p.db -package PH1P35MDG324 -speed 3
open_project {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261019_sc500_quality/validation/resume_warning_probe_r1/bypass1/probe_r4.prj}
elaborate -top raw_warning_probe
write_verilog {C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261019_sc500_quality/validation/resume_warning_probe_r1/bypass1/elaborated_r4.v}
puts {RAW_WARNING_PROBE_PASS BYPASS=1}
close_project
