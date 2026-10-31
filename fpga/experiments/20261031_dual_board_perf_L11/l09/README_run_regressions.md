# L09 system regression run

`run_regressions.py` invokes the existing validators and simulation runners. It
does not rebuild either final native DLL or firmware, run TD, open a serial port,
or access a physical board. Output tags are fixed for this qualification:

- joint: `L09_fused_r1`
- timeout: `L09_timeout_r1`
- SPI boot: `L09_fused_r1`
- aggregate: `tests/l09/system_regressions.json`

## This run

Commands are run from the L09 experiment root:

```powershell
python -B l09/run_regressions.py prepare
python -B l09/run_regressions.py numerical --stable-inputs
python -B l09/run_regressions.py numerical --stable-inputs --retry-failed
python -B l09/run_regressions.py simulations --stable-inputs
```

The first numerical attempt failed to launch GCC with Windows error 623 inside
the sandbox, before numerical validation began. The explicit retry and the
simulation command were executed with approved elevated tool permissions. The
retry did not change algorithms, firmware, model bytes, final native DLLs or the
original input manifest. The identity validator itself compiles its existing
ABI3 reference helper as part of the prescribed independent validation.

The retry archived the first attempt under:

`tests/l09/L09_system_r1/failed_attempts/20261029T114922972246Z/`

That directory retains the original aggregate, execution record, log and an
archive index with hashes. The original driver revision remains in the frozen
workspace; retry and subsequent executions record the actual controlling driver
revision. The original manifest binds the driver used by the first failure. The
only driver revision after the initial attempt added the explicit diagnostic
retry and its provenance handling. No further driver changes are permitted for
this run.

## Frozen inputs and order

`tests/l09/L09_system_r1/input_manifest.json` binds both repository inputs and
copied inputs in the private `w/` workspace. It has not been rewritten. The
firmware SHA-256 must be
`68a30e0a48694a14ec054a66980d2d6d314c3824bb349d8b22486b5921f2e635`,
and its build metadata must select `fused_preprocess=true`.

The private workspace preserves both final DLLs. Since the existing validators
hardcode `l06_native.dll`, that private alias points to the selected fused DLL;
the original reference DLL is retained there as `l09_reference.dll`. The
repository DLL files are never changed. The legacy ABI4 model needed by an
identity rejection test is copied beside the private workspace. L08 is read
only and supplies golden wire results, never an inherited L09 PASS.

Execution order:

1. Identity: 20 inputs with 97 independently checked layers, embedding equality
   and the existing ABI/profile/corruption validation cases.
2. Wire: 260 Pillow-exact crops and 12 complete wire pipelines; compare all
   non-timing result words, embeddings and crop hashes against L08 goldens.
3. Compare reference/fused detector input bytes for 300 synthetic and 12 wire
   inputs. Record detector/identity input CRC32 values for the wire fixtures.
4. Publish `tests/ai_model_wire.json` once, then bind it in
   `numerical_inputs.json`. Its frozen SHA-256 is
   `105616bb0b7907334db4815b8d9954c4834b9e9f59d81200b8ab30d7813de05b`.
5. Start fresh joint and real-deadline timeout simulations in parallel. Joint
   checks replay, CRC conflict, stale host image, reset and corrupted model;
   it rejects LPF1 fused=false and records actual DDR tensor input CRCs.
6. After joint passes, run SPI valid, bad_header, bad_payload and unknown JEDEC
   scenarios using the freshly generated joint RTL. The SPI model rejects all
   write/erase commands.

The driver checks input hashes before/after subprocesses and checks the frozen
wire report before simulations. Each execution records its full command, UTC
start/end time, exit code, duration, log hash and input manifest; retry and later
records also include the controlling driver hash.
The final aggregate records repository-relative source and artifact hashes.

`--retry-failed` is restricted to a recorded numerical failure before any joint
output or completed numerical freeze exists. It cannot rerun completed wire
results or passed simulations. `run` is the alternative one-shot stage for a
fresh run only; it is not used to restart this completed/active run.

## Artifacts and scope

Fresh simulation outputs are published to:

- `tests/production_joint_L09_fused_r1/`
- `tests/production_joint_L09_timeout_r1/`
- `tests/flash_boot_L09_fused_r1/`

Independent numerical reports and execution provenance remain under
`tests/l09/L09_system_r1/`. `joint_profile.json` retains the raw 80-byte LPF1
record, compares its fused flag against build metadata, and checks actual RTL
detector/identity input CRCs against the native inputs. Only the final aggregate
with `status=PASS` and `passed=true` represents completion of all stages.

These runs use behavioral DDR/SPI and real RV32 instructions, GPIO/UART
handshakes, CNN RTL and unmodified deadline counters. They do not establish
physical DDR timing, board cold boot, camera accuracy, TD qualification or
30-sample performance statistics.
