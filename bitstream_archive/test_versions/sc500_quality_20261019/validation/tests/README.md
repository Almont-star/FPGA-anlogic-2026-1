# SC500 19/20 RAW verification

Authoritative completed run: `raw_r2/result.json`. Both candidate source directories passed separately against the same independently generated vectors. The row-array oracle indexes pixels by `(row, x)` and uses original `x-2` and `x-4` samples; it does not reproduce the DUT's lane-selection wiring.

Run from the repository root:

```
python fpga/experiments/20261019_sc500_quality/run_raw_tests.py --tag raw_r3
```

Choose a new tag for every run; the runner refuses to overwrite results. Icarus compilation in the restricted sandbox returned Windows `0xC0000005` in `raw_r1`. The successful `raw_r2` ran the same RTL and test source outside that sandbox. The `raw_r1/probe.vvp` file is an additional relative-path compiler diagnostic, not the authoritative test result.

Coverage includes all 1,024 RAW10 values on all four lanes, tone modes 0/1/2, RAW bypass and enabled arithmetic, the combined four-register pipeline, four distinct Bayer-phase DC levels, black/white extremes, range thresholds 8 and 9, word boundaries, SOF alone and with valid, random valid gaps, row ends without idle gaps, partial-frame SOF/reset, and two complete 1,280 x 720 frames. Every data word and qualifier is compared on every clock. The fixture has 1,855,932 valid input pixels outside reset. There are 1,855,924 valid output pixels because the deliberate midstream resets discard eight in-flight pixels; the reset-aware golden pipeline checks this behavior.

The fixed-seed synthetic flat-field RAW noise measurements exclude the bypassed first four pixels of each row:

| Uniform input perturbation | Input RMS | Filtered RMS | Filtered mean error |
|---|---:|---:|---:|
| +/-2 codes | 1.4140 | 0.9198 | +0.1271 |
| +/-4 codes | 2.5813 | 1.6100 | +0.1267 |

The `+2` before integer division rounds ties upward and introduces this small positive mean offset. It is recorded, not treated as zero bias. These are algorithm tests, not measurements from the camera. High-contrast single-pixel horizontal, vertical and diagonal lines, as well as all DC scenes, stayed exact. The low-contrast scene changed 240 of 768 pixels, demonstrating the expected smoothing tradeoff. Large isolated impulses remain outside the acceptance gate and are not forcibly replaced.

`result.json` records RTL/test-source/fixture SHA-256 values. Candidate-specific compile and simulation logs are retained beside it. Compiler messages are the two inherited-timescale warnings per candidate; simulations have no failures. Re-run when either production kernel changes.
