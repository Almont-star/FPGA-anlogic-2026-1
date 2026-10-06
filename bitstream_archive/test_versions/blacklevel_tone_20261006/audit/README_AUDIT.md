# Independent RAW black-level / curve audit

Scope: only this new `audit` directory is writable by this reviewer. C6/C7/C8
production RTL, P0, the formal project and older fixtures remain untouched.
The runner defaults to Icarus. Only the main agent may schedule licensed
Questa runs; this reviewer does not run TD, write SRAM/Flash or use Git.

## Mathematical findings

`curve_review.ps1` independently evaluates the specified curve using integer
arithmetic, not the production function. All 1024 RAW inputs are monotonic,
bounded 0..1023, and the endpoints 0/64 -> 0, 1023 -> 1023 hold. The curve has
583 equal adjacent output steps and only 192 distinct high-eight-bit codes.
Largest RAW10 increment is 12: this is a shadow-lift experiment, not uniformly
gentle denoising. A one-count sensor fluctuation at z=5..32 can become three
RGB8 levels before interpolation/AWB. At z=513..519, output stays 960; the
last two input values map to 1021 and 1023 (both high-eight-bit value 255).

| RAW10 | after subtract64 | curve RAW10 | high8 |
| --- | --- | --- | --- |
| 64 | 0 | 0 | 0 |
| 65 | 1 | 4 | 1 |
| 81 | 17 | 172 | 43 |
| 86 | 22 | 232 | 58 |
| 96 | 32 | 352 | 88 |
| 128 | 64 | 512 | 128 |
| 192 | 128 | 704 | 176 |
| 576 | 512 | 960 | 240 |
| 1023 | 959 | 1023 | 255 |

These code mappings are not estimates of the output mean: generally
`mean(curve(raw)) != curve(mean(raw))`. Subtract64 is a deliberately isolated
trial suggested by measured dark RAW, not a permanently calibrated sensor
black level. Values at/below64 are irreversibly clipped in modes1/2; shadows
cannot be recovered if the physical black level differs. The same nonlinear
mapping of all four lanes does not preserve RGB ratios, does not commute with
Bayer interpolation, and changes the inputs to the still-active adaptive AWB.
No Bayer lane is asserted to be a physical R/G/B channel by this audit.

## Actual flow contract

The candidate `isp_top` instantiates the real common core before demosaic.
All data/control/`tdest` are retimed together through two registers. Standalone
SOF on an invalid cycle must survive; no control shift may be valid-gated.
Empty payload cycles become zero, but the downstream RAW converter only
captures data on valid, so this does not change accepted pixels.

The actual `mipi_to_raw_converter` takes each lane's bits9:2, with lane0 in
the **highest** byte of the 32-bit result and lane3 in its lowest byte.
The new mapping must happen before this truncation. A curve after truncation
could not recover the two bits that help distinguish raw64/65/66/67.

The original ISP is not an elastic AXI-stream implementation: ready is wired
through rather than holding the whole pipeline. Native AWB emits contiguous
320-beat lines, and the DDR packer assumes uninterrupted groups of four
96-bit words, producing three 128-bit words. This audit uses ready=1 and
does not claim correctness under downstream stalls. Top-level `O_tlast`
remains the inherited AWB end indication, not a redesigned DDR byte marker.

## Simulation and evidence

`run_actual_isp.ps1 -Mode 0|1|2 -RunTag <new-name>` compiles each actual
candidate's `isp_top`, actual RAW converter/matrix/interpolation, AWB,
signal_delay, RGB conversion and 96->128 packer. In the golden branch, a
separate integer oracle maps the inputs and two-register delays every field,
then feeds a copy of the untouched control4x `isp_top`. The sole reference
copy edit is its module name. The golden branch does not invoke the new core.

Every accepted four-lane RAW beat and its real high8 conversion are checked.
All final control and DDR bytes are compared cycle-by-cycle. An independent
packer scoreboard checks the 96->128 word schedule and contents. Every AWB
line must contain 320 consecutive beats, divisible by4; all RAW/RGB/DDR/SOF
and line counts must agree. Test scenes include all-black RAW64, phase-coded
values64/128 (post-BLC zero-channel case), and a spatial full-code ramp. SOF
is separately pulsed while valid=0 and `tdest` varies. No production register
is forced or preloaded by the testbench.

The original zhenghe estimates the first-line arrival width only at the NEXT
SOF. With four valid beats per five cycles, initial `valid_width=320` cannot
always delay reads until writes complete. The first simulation run observed
unwritten RAM/X output in the training frame in both candidate and reference;
that run intentionally failed and its log is preserved. Current fixture sends
one training frame plus **three complete native1280x720 measurement frames**.
Any unknown effective DDR pixel after training is a fatal error. Equality of
X-valued candidate/golden pixels is never accepted as measurement success.
Training unknowns are counted and separately printed. This is an inherited
behavioral-model startup finding, not a claim that silicon literally displays X.

PH1P_LOGIC_ERAM is a restricted equal-width clocked behavioral stand-in for
32-,33-,96-bit NOREG dual-port RAM. Actual generated wrappers are compiled,
but encrypted vendor ERAM behavior is not simulated. The divider uses a
50-stage arithmetic stand-in copied from the previous fixture, whose latency
and zero-divisor behavior had separately been checked against the official
readable vendor divider netlist. This run is not that vendor-netlist test.
Original AWB sums initialize to1, so an all-zero scene does not itself request
division by zero; channel means approaching0 can instead drive large gains
and the original 20-bit saturation. The audit does not modify this behavior.
PHY, camera, JTAG, DDR controller and board timing are outside this fixture.

Icarus rejects two inherited `/*//input`/`/*//output` nested-comment openers
in demosaic. The runner mechanically normalizes only those annotations in a
generated simulation copy; production source is not edited. Initial compiler
failure is preserved. Inherited implicit-wire, floating unused RAM write-side
inputs, and primitive port-width warnings remain visible in compile logs.

Each invocation writes a source SHA manifest before compilation and verifies
the same files after simulation. `-RunTag` refuses to overwrite existing
evidence. `-Simulator Questa` is available for the main agent's later serial
run using its existing process license configuration, without changing files
or persistent license/environment settings. Results belong under `results`;
consult the actual run log/summary rather than interpreting this README as PASS.

## Additional AWB zero-channel check

`run_awb_zero.ps1` separately exercises the unchanged candidate AWB with
three320x4-beat scenes: all channels0, R/B0 with G64, and G0 with R64/B32.
Icarus `results/zero_r1/run.log` reports15360 checked pixels,5120 all-black
pixels,1748 cycles at the original saturated gain, and0 requests with a zero
denominator. Every valid output is known, G is unchanged, and zero R/B remains
zero. This proves the seed1 and gain-clamp behavior under the stated model;
it does not remove the risk of noise/color amplification in nonzero shadows.
The actual ISP test supplies equivalent post-BLC scenes via RAW, so this
smaller AWB test supplements rather than replaces the complete pipeline test.

## Final reviewer Icarus results

All three actual candidate ISP runs passed. Each transmitted one training
frame plus three measured native1280x720 frames, checking3686400 RAW/high8/RGB
pixels and11059200 DDR bytes across2880 lines/four SOF pulses including
training. Each run counted exactly243 unknown DDR beats ONLY in the initial
training frame; all three subsequent measurement frames were strictly known.
MODE1 and MODE2 each checked921600 exactly-black RGB pixels in the first
measured frame. MODE0 was launched before the tagged-runner metadata change:
its legacy `NativeFrames=3` means measured frames, not total frames; the
summary is explicitly clarified to total4 without changing its source/log.

Evidence: `results/mode0`, `results/native_r2/Icarus/mode1`,
`results/native_r2/Icarus/mode2`. All22 inputs per run passed after-run SHA
verification. Native integration3/3 plus separate AWB zero-channel1/1 means
reviewer Icarus4/4, not a claim of board/vendor-primitive/timing acceptance.
The parent agent owns separately serialized Questa results and final reports.
