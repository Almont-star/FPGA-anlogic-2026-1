# C6 isolated RAW black-level/tone experiment

Date: 2026-10-06. Base: the frozen pure-source control4x candidate in the 20261005_brightness_parallel batch. This is an isolated laboratory copy, not the formal development project and not a modification of P0 or earlier candidates.

## Integration delta

- `isp/isp_top.v`: add `xt_raw_blacklevel_tone` before demosaic, MODE=0, BLACK_LEVEL=64. Demosaic data/valid/user/last/dest use the core output. All candidates have the same two-cycle RAW pipeline latency, including MODE=0 bypass.
- `design_top_wrapper.v`: existing HDMI diagnostic CASE_ID=6; otherwise preserve the control4x wrapper, including the disabled legacy AE/gain buttons.
- `camera_to_dsi_display.al`: relocate Project Path to this candidate and add the new common core source with CompileOrder 51. The formal filename is preserved only as the isolated test entry.
- `fpga/rtl/app/xt_raw_blacklevel_tone.v`: exact copy of the independently tested common core, with its hash recorded in the source freeze.

Unchanged: ready/backpressure chain, all 116 sensor initialization entries, sensor exposure/gain requests, AWB and downstream ISP, the existing HDMI RGB statistics, official IP sources and all five original constraint files. No new CDC observer or added timing exception.

MODE=2 is experimental shaping in the RAW Bayer domain, not a verified color-preserving standard ISP gamma. BLACK_LEVEL=64 is a test hypothesis from the dark-scene observations, not a calibrated universal sensor offset. Only the parent report and new board tests may establish useful picture quality; this note does not claim a fix.

## Build and verification boundary

Build script is the unchanged copied `fpga/scripts/build_td.ps1`, with the parent's shared tag `blacklevel_20261006_r1`. After the common core passed Icarus and Questa and production inputs were frozen, the parent authorized offline TD builds in parallel with the full real-ISP integration regressions; maximum two concurrent TD jobs. Final delivery requires both simulation qualification and TD/provenance/protection audits to pass. New run directories must not overwrite older runs.

`source_freeze.json` records candidate inputs after the common core is copied and integration is complete. The parent verifies simulation/TD provenance, layout/routing, setup/hold/TNS/endpoints, IO/constraint identity, protection manifests and final bit hashes before any delivery.

No TD completion, qualified bit or board behavior is asserted merely from source integration. No automatic SRAM/JTAG/Flash and no Git commit/push.
