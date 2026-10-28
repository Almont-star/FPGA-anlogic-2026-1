from pathlib import Path
import hashlib, json, subprocess, sys
from datetime import datetime, timezone
ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "integration/video_source/fpga/rtl/app"
OUT = ROOT / "tests/results"
OUT.mkdir(exist_ok=True)
summary = []
provenance = {"started_utc": datetime.now(timezone.utc).isoformat(), "sources": {}}
for tb in sorted((ROOT / "tests").glob("tb_ext_*.v")):
    name = tb.stem
    exe = OUT / (name + ".vvp")
    sources = sorted(APP.glob("*.v")) + sorted((APP.parent / "reference").glob("*.v"))
    if name == "tb_ext_sensor_i2c":
        sensor = ROOT / "integration/video_source/fpga/xt_vision/user_source/hdl_source/uics500_cfg"
        sources += [sensor / f for f in ("uicfgcs500_720p.v", "uii2c.v", "uics500reg_720p60.v", "uics500regAE.v", "SC500GainTbl.v")]
    for source in sources + [tb, APP / "xt_params.vh"]:
        provenance["sources"][str(source.relative_to(ROOT))] = hashlib.sha256(source.read_bytes()).hexdigest()
    (OUT / "source_provenance.json").write_text(json.dumps(provenance, indent=2), encoding="utf-8")
    response = OUT / (name + ".sources.f")
    response.write_text("\n".join(x.as_posix() for x in sources + [tb]) + "\n", encoding="utf-8")
    command = [r"C:/iverilog/bin/iverilog.exe", "-g2012", "-Wall", "-Wno-timescale", "-I", str(APP), "-s", name, "-o", str(exe), "-c", str(response)]
    compile = subprocess.run(command, capture_output=True, text=True)
    (OUT / (name + ".compile.log")).write_text(compile.stdout + compile.stderr, encoding="utf-8")
    print(name, "compile_rc", compile.returncode, repr(compile.stdout), repr(compile.stderr), flush=True)
    if compile.returncode:
        print(compile.stderr); sys.exit(compile.returncode)
    run = subprocess.run([r"C:/iverilog/bin/vvp.exe", str(exe)], capture_output=True, text=True, timeout=30)
    (OUT / (name + ".log")).write_text(run.stdout + run.stderr, encoding="utf-8")
    passed = run.returncode == 0 and name + " PASS" in run.stdout
    summary.append({"test": name, "passed": passed, "test_sha256": hashlib.sha256(tb.read_bytes()).hexdigest()})
    (OUT / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(run.stdout, end="", flush=True)
    if not passed: sys.exit(1)
print(f"L04 extension regression: {len(summary)}/{len(summary)} PASS")
