# L07 portable build and qualification

Use this document with the complete L07 source/evidence tree. Run commands in the candidate root, the directory containing `ai_model`, `scripts`, `video`, and `update`. Python 3.10+ without `-O` is required. Install NumPy and Pillow into the selected Python environment. Reference tooling expects GCC with shared-library support, Zig 0.13.0, Icarus Verilog, Verilator 5.040, and the matching Anlogic TD distribution. This Windows FPGA project and its vendor tools have not been ported to Linux.

`update/build_l07.py` accepts absolute paths for tools. It substitutes only legacy tool-path constants in memory and records each execution under `update/evidence/build_invocations`; it does not rewrite production sources or constraints. The video application runner also substitutes its two tool-root literals in memory. There are no serial, JTAG, Flash-write, packaging, publishing, or board-programming stages.

Set paths for your machine, for example in PowerShell:

```powershell
$py = 'C:\Python311\python.exe'
$zig = 'D:\tools\zig-0.13.0\zig.exe'
$gcc = 'D:\tools\mingw64\bin\gcc.exe'
$vt = 'D:\tools\verilator_5_040\ucrt64'
$iv = 'D:\tools\iverilog\bin'
$td = 'D:\tools\anlogic-TD'
& $py update/build_l07.py firmware --zig $zig --dry-run
```

`$td` must contain `bin/td_commands_prompt.exe`. Passing a parent directory that does not contain this executable caused the abandoned L07_ai_r2 invocation. The launcher checks this before starting TD. `$vt` must contain `bin/verilator_bin.exe` and `share/verilator/include/verilated.cpp`.

The following ordered stages reconstruct the model, software, and numerical references. These commands modify generated outputs and invalidate existing evidence until the corresponding tests are rerun.

```powershell
& $py update/build_l07.py model
& $py update/build_l07.py firmware --zig $zig
& $py update/build_l07.py native --gcc $gcc
& $py update/build_l07.py identity --gcc $gcc
& $py update/build_l07.py wire
& $py update/build_l07.py root-checks --gcc $gcc
& $py update/build_l07.py hardware --icarus-bin $iv
```

Full hardware verification and TD runs take substantial time. Their tagged directories are immutable: use a fresh tag for independent reproduction instead of deleting or reusing the release evidence. For the frozen release, production joint uses `L07_r2`, actual deadline uses `L07_timeout_r2`, Flash boot uses `L07_r2`, video application tests use `L07_r1`, and final TD uses `L07_ai_r3`.

```powershell
& $py update/build_l07.py joint --zig $zig --verilator-root $vt --tag REPRO_joint
& $py update/build_l07.py timeout --zig $zig --verilator-root $vt --tag REPRO_timeout
& $py update/build_l07.py flash --zig $zig --verilator-root $vt --tag REPRO_flash --rtl-dir tests/production_joint_REPRO_joint
& $py update/build_l07.py video-apps --icarus-bin $iv --td-home $td --tag REPRO_video
& $py update/build_l07.py ai --td-home $td --tag REPRO_ai
& $py update/build_l07.py attest --tag REPRO_ai
```

The raw 128-byte hardware embedding harness (`update/run_raw_joint.py`) reuses the frozen production r2 Verilator objects and tool command recorded by that run. On a new machine, first regenerate a production joint run with the local tools; retargeting that specialized diagnostic harness is a reviewed engineering change, not an automatic portability claim. Its release evidence remains independently checked by qualification. Likewise, the preserved Questa driver needs local simulator/license configuration; current L07 results distinguish an executed pass from a missing-license attempt. A missing license can be documented as a limitation, but is never called a completed second-simulator regression.

For the frozen release, qualification is read-only except for its output report:

```powershell
& $py update/qualify_l07.py --ai-tag L07_ai_r3
# Equivalent launcher entry:
& $py update/build_l07.py qualify
```

The qualifier writes `qualification/L07_summary.json`, returns nonzero for missing/stale/incomplete evidence, and emits no deliverable artifact list on failure. It pins firmware `62d276ef6ade75481de428deb9a697bced613b08fc632691cfc3d4c85c916faf`, model `c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66`, final TD `L07_ai_r3`, and all named regression runs. It verifies 20×97 independent identity-layer records, 260 Pillow-exact fixed-ROI cases, actual wire fixtures, production GPIO/CNN execution including raw INT8 embedding, real timeout, Flash boot failures, host/UART tests, original video regressions, current Icarus/Questa evidence, raw routed timing, source freeze, pins, CDC stages, unchanged constraints and warning deltas. Reproductions under other tags are diagnostic; they do not silently replace the reviewed frozen release.

Video uses the unchanged L06 implementation. The qualifier rebases historical paths only at known L06/L07 directory markers and then checks actual local source/constraint bytes. The original L06 cross-end firmware evidence is checked against its frozen L06 build inputs, separately from current L07 protocol and real-CNN checks. Its VIDEO bit is read from `rollback/L06/bits/VIDEO_L06.bit` and must match SHA256 `07856a18b5c6265df5d0223b080ad4708b21769d4e0f96e9097e550b65428dc4`. The L06 source and timing evidence is labelled inherited.

The package must preserve every candidate-relative path in `evidence_hashes`, including frozen sources and necessary generated Verilator C++/headers. Absolute historical tool paths in recorded commands are provenance; qualification does not execute them or read another computer's files. Relocated L07 trees may have a different outer folder name; the known original marker stored in historical JSON is still rebased to the current candidate root.

A qualified report means **offline candidate ready for board testing**. `board_verified` remains `false`. Camera accuracy, physical DDR/Flash behavior, both independent reset/power cycles, disconnected-PC startup and ten-minute stability still need actual board acceptance. The L06 rollback files are integrity checked; restoration from an already committed ABI5 model is not an independently verified downgrade procedure. Preserve the full Flash backup made before updating.
