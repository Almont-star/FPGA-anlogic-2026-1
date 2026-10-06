# RAW black-level / shadow-lift comparison core

This is an isolated, experimental RAW10 core for C6/C7/C8 comparison builds.
It does not edit P0, the formal project, camera registers, MIPI, DDR, PLL,
AWB, or HDMI conversion. No chip programming is performed by its test runner.

## Interface and latency

`xt_raw_blacklevel_tone.v` accepts four RAW10 lanes in `I_tdata[39:0]`.
Lane i remains at `[10*i +: 10]`; there is no lane or Bayer phase permutation.
Ports are `I_clk`, synchronous active-low `I_rst_n`, and
`I_tdata/I_tvalid/I_tuser/I_tlast/I_tdest[9:0]`, with matching `O_*` outputs.

All modes have exactly two register stages. An input sampled at rising edge n
enters stage 1; it reaches the output just after edge n+1. This is the same
two-stage latency as two consecutive nonblocking register assignments, not
an extra third stage. Integrators must delay the whole stream together.
`user`, `last`, and `dest` advance every cycle, even when `valid=0`.
In particular, SOF may be a standalone invalid cycle or share the first valid
cycle. Invalid-cycle data is zero. Reset clears both stages at a rising edge;
this core does not promise asynchronous reset while its clock is stopped.

The source stream cannot stall. There is no ready/backpressure interface.
Keep the existing downstream-ready wiring; do not use ready to pause this core.
It accepts a new four-pixel group every clock and does not change frame geometry.

## Three compile-time modes

Only `MODE=0`, `1`, and `2` are supported; these are not runtime controls.
`BLACK_LEVEL` is a 10-bit parameter, default 64, used equally for every lane.

| Mode | Operation | RAW 0 | RAW 64 | RAW 1023 |
| --- | --- | --- | --- | --- |
| 0 | Delayed original RAW | 0 | 64 | 1023 |
| 1 | z = max(RAW - 64, 0) | 0 | 0 | 959 |
| 2 | Same subtraction, then shadow-lift trial curve | 0 | 0 | 1023 |

The default 64 is an experimental value suggested by the observed dark-field
phase means (64/64/65/65), not a permanent sensor calibration. Saturated
subtraction intentionally loses any signal at or below that threshold. Mode 1
does not renormalize its reduced full-scale range. Mode 2 may amplify RAW noise
and Bayer-phase differences along with dark-scene signal; it does not add detail
lost through optical defocus, clipping, or low signal-to-noise ratio.

For z after subtraction, the exact integer curve is:

| z range | Mapping |
| --- | --- |
| 0..4 | 4 z |
| 5..32 | 16 + 12 (z - 4) |
| 33..64 | 352 + 5 (z - 32) |
| 65..128 | 512 + 3 (z - 64) |
| 129..256 | 704 + (z - 128) |
| 257..512 | 832 + floor((z - 256) / 2) |
| 513..958 | 960 + floor((z - 512) / 8) + floor((z - 512) / 64) |
| 959..1023 | 1023 |

The mapping is nondecreasing, not strictly increasing. For default black level,
RAW 80/96/128/192/320/576 map to 160/352/512/704/832/960 in mode 2.
Stage 1 registers original RAW and saturated subtraction. Stage 2 registers
the selected mode result. Curve intermediates are 14 bits, with final 1023
clamping. Production arithmetic uses only comparisons, subtraction, shifts
and addition (no multiply/divide operator or explicit DSP primitive). This
source structure is not a substitute for checking the eventual TD utilization.

## Reproducible simulation

Run from any working directory:

```powershell
& 'C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261006_blacklevel_tone/common/run_tests.ps1' -RunTag core_r2
```

Icarus is `C:/iverilog/bin`. To use Questa, append `-Questa`; the main agent
must schedule that run serially because only one simulator license is available.
The runner invokes only one vsim, preserves the previous process license
environment, refuses an existing RunTag directory, and writes compiler/runtime
logs plus SHA256 input manifests. It does not kill other applications.

`tb_raw_blacklevel_tone.v` uses an independent integer reference with ordinary
multiplication/division rather than the RTL shift/add implementation. Four DUT
configurations cover modes 0/1/2 at BLACK_LEVEL=64 and mode 2 at BLACK_LEVEL=0
(so every curve input 0..1023 is tested). Every configuration and each of its
four lanes exhausts all 1024 RAW values. A uniform sweep checks actual output
monotonicity, a lane-asymmetric sweep checks ordering, and deterministic random
traffic checks data and every metadata field through both stages, including
invalid garbage, standalone SOF, coincident SOF/data, EOL, destination values,
and reset with occupied pipelines. Endpoint/coverage assertions are mandatory.

Icarus `core_r1`: PASS, 303184 checks, 14144 cycles, 54 standalone-user cycles,
29 valid-user cycles, 3145 invalid cycles, 11 reset sampling edges.
Its compiler reports missing explicit timescale on the synthesizable core.
The core contains no timing delays; clock/delays are defined only in the TB.
This warning is retained in `compile.log`, not hidden.

Core SHA256 at that run:
`40928AE7D8BFEFEC6486463070A6F3BE939BE7545A24DE2ABDD84F300139B0F0`.

These are core-level simulation results only. TD compilation, timing, integrated
ISP behavior, camera initialization, screen range/contrast and actual image
quality require separate evidence. No automatic exposure, automatic black-level
tracking, permanent calibration, or phone-camera quality is claimed. Compare
C6/C7/C8 with the same scene and settings, including a covered lens, normal
scene and bright white paper; do not judge by display brightness alone.
