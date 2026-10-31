# PicoRV32

Upstream project: YosysHQ/picorv32. License: ISC; retain `COPYING`.

Local integration change: the CPU register file uses `ram_style="none"` for TD synthesis. This is an integration attribute, not an instruction-set change. The B-board instantiation enables iterative multiply/divide and disables the fast multiplier; CNN computation belongs to the separate RTL engine.
