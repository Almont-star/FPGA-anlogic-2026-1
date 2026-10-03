"""Archive an offline candidate; never programs hardware or overwrites another bit."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[3]
CANDIDATE = ROOT / "fpga/p2_lower_resource"
RELEASE = ROOT / "release/p2_lower_resource"
BASE_REPORTS = ROOT / "fpga/xt_vision/board_checkpoints/20261001_stylization/reports"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def text(path):
    return path.read_text(encoding="utf-8-sig", errors="replace")


def write_json(path, obj):
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def resources(path):
    source = text(path)
    fields = {"Slice": "slice", "LUT6": "lut6", "FF": "slice reg", "ERAM": "eram", "DSP": "dsp"}
    result = {}
    for label, name in fields.items():
        m = re.search(r"(?m)^\s*#" + name + r"\s+(\d+)\s+out of\s+(\d+)\s+([\d.]+)%", source)
        if not m:
            raise RuntimeError(f"Missing metric {label}: {path}")
        result[label] = {"used": int(m[1]), "capacity": int(m[2]), "percent": float(m[3])}
    return result


def io_rows(path):
    source = text(path).split("Detailed IO Report", 1)[1].split("Report Clock Domain Luts:", 1)[0]
    rows = {}
    for line in source.splitlines():
        cols = line.split()
        if len(cols) >= 4 and cols[1] in ("INPUT", "OUTPUT", "INOUT"):
            rows[cols[0]] = cols[1:]
    return rows


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--build-tag", default="lower_20261002_r2_stylefix")
    parser.add_argument("--sim-tag", default="final_v2_pass")
    parser.add_argument("--bit-name", default="p2_lower_resource_20261002_stylefix.bit")
    args = parser.parse_args()
    build = CANDIDATE / "td_project" / args.build_tag
    if build.resolve().parent != (CANDIDATE / "td_project").resolve():
        raise RuntimeError("Build tag must be one immediate child directory")
    phy = build / "phy_1"
    syn = build / "syn_1"
    if not (syn / ".opt_gate.end.f").is_file() or not (phy / ".bitgen.end.f").is_file():
        raise RuntimeError("TD synthesis/bitgen did not complete")
    timing = text(phy / "camera_to_dsi_display_pr.timing")
    setup = float(re.search(r"SWNS:\s*([\d.-]+)ns", timing)[1])
    hold = float(re.search(r"HWNS:\s*([\d.-]+)ns", timing)[1])
    stns = float(re.search(r"STNS:\s*([\d.-]+)ns", timing)[1])
    htns = float(re.search(r"HTNS:\s*([\d.-]+)ns", timing)[1])
    status = text(phy / "route_flow.status")
    violations = [int(v) for v in re.findall(r"NUM_FEPS\s+(\d+)", status)]
    if setup < 0 or hold < 0 or stns != 0 or htns != 0 or len(violations) != 2 or any(violations):
        raise RuntimeError("Final timing failed; will not archive a delivery bit")
    sim = CANDIDATE / "sim/work" / args.sim_tag
    if sim.resolve().parent != (CANDIDATE / "sim/work").resolve():
        raise RuntimeError("Simulation tag must be one immediate child directory")
    benches = sorted((CANDIDATE / "sim").glob("tb_*.v"))
    for bench in benches:
        log = sim / (bench.stem + ".log")
        if not log.is_file() or f"{bench.stem} PASS" not in text(log) or "FATAL:" in text(log):
            raise RuntimeError(f"Final regression incomplete: {bench.stem}")
    manifest = json.loads(text(build / "source_manifest.json"))
    for row in manifest:
        if sha(ROOT / row["Path"]) != row["SHA256"]:
            raise RuntimeError(f"Source differs from actual TD build: {row['Path']}")
    # Do not accept old PASS logs after a normal edit of RTL/tests/scripts.
    # The retained compiled vvp files must postdate every build/test dependency.
    # This freshness check complements the exact HDL-build SHA-256 verification.
    simulation_sources = [p for p in (CANDIDATE / "sim").glob("**/*")
                          if p.is_file() and "work" not in p.relative_to(CANDIDATE / "sim").parts]
    dependencies = [ROOT / row["Path"] for row in manifest] + simulation_sources
    newest_dependency = max(p.stat().st_mtime_ns for p in dependencies)
    for bench in benches:
        compiled = sim / (bench.stem + ".vvp")
        if not compiled.is_file() or compiled.stat().st_mtime_ns < newest_dependency:
            raise RuntimeError(f"Stale simulation: rerun final regression before collecting {bench.stem}")
    before_path = BASE_REPORTS / "camera_to_dsi_display_phy.area"
    after_path = phy / "camera_to_dsi_display_phy.area"
    before, after = resources(before_path), resources(after_path)
    old_io, new_io = io_rows(before_path), io_rows(after_path)
    if not old_io or old_io != new_io:
        raise RuntimeError("Physical IO assignment differs from committed baseline")
    RELEASE.mkdir(parents=True, exist_ok=True)
    bit_name = args.bit_name
    if Path(bit_name).name != bit_name or not bit_name.endswith(".bit"):
        raise RuntimeError("Bit name must be a plain .bit filename")
    bit = phy / "camera_to_dsi_display.bit"
    destination = RELEASE / bit_name
    if destination.exists() and sha(destination) != sha(bit):
        raise RuntimeError("Refusing to overwrite a different existing release bit")
    shutil.copy2(bit, destination)
    (RELEASE / "SHA256SUMS.txt").write_text(f"{sha(destination)}  {bit_name}\n", encoding="ascii")
    reports = RELEASE / "reports"
    reports.mkdir(exist_ok=True)
    for name in ("camera_to_dsi_display_phy.area", "camera_to_dsi_display_pr.timing",
                 "camera_to_dsi_display_chk.timing", "camera_to_dsi_display_exception.timing",
                 "route_flow.status", "route.qor", ".bitgen_param.f"):
        shutil.copy2(phy / name, reports / name)
    shutil.copy2(syn / "console.log", reports / "td_synthesis.log")
    shutil.copy2(phy / "console.log", reports / "td_physical.log")
    shutil.copy2(syn / "camera_to_dsi_display_gate.area", reports / "camera_to_dsi_display_gate.area")
    shutil.copy2(syn / "settings.cfg", reports / "syn_settings.cfg")
    shutil.copy2(phy / "settings.cfg", reports / "phy_settings.cfg")
    shutil.copy2(before_path, reports / "baseline_phy.area")
    shutil.copy2(BASE_REPORTS / "final_timing.rpt", reports / "baseline_final_timing.rpt")
    for name in ("source_manifest.json", "base_commit.txt", "formal_project_hash.json"):
        shutil.copy2(build / name, RELEASE / name)
    sim_archive = RELEASE / "validation/sim"
    sim_archive.mkdir(parents=True, exist_ok=True)
    for log in sim.glob("*.log"):
        shutil.copy2(log, sim_archive / log.name)
    provenance = sim_archive / "model_provenance"
    provenance.mkdir(exist_ok=True)
    for path in (sim / "td_models").glob("*.provenance.json"):
        shutil.copy2(path, provenance / path.name)
    sim_files = sorted((CANDIDATE / "sim").glob("**/*"))
    sim_files = [p for p in sim_files if p.is_file() and "work" not in p.relative_to(CANDIDATE / "sim").parts]
    write_json(RELEASE / "simulation_manifest.json", [
        {"Path": str(p.relative_to(ROOT)).replace("\\", "/"), "SHA256": sha(p)} for p in sim_files
    ])
    metrics = {
        "date": datetime.datetime.now().astimezone().isoformat(),
        "branch": subprocess.check_output(["git", "branch", "--show-current"], cwd=ROOT, text=True).strip(),
        "base_commit": text(build / "base_commit.txt").strip(),
        "td_version": "6.2.178840", "top": "design_top_wrapper", "device": "PH1P35MDG324", "speed": -3,
        "build_tag": args.build_tag, "bit": str(destination.relative_to(ROOT)).replace("\\", "/"),
        "bit_bytes": destination.stat().st_size, "bit_sha256": sha(destination),
        "board_validated": False, "sim_passed": len(benches), "source_manifest_files": len(manifest),
        "before": before, "after": after,
        "savings": {k: {"count": before[k]["used"]-after[k]["used"],
                        "relative_percent": round(100*(before[k]["used"]-after[k]["used"])/before[k]["used"], 2),
                        "remaining": after[k]["capacity"]-after[k]["used"]} for k in before},
        "timing": {"setup_wns_ns": setup, "hold_wns_ns": hold, "setup_tns_ns": stns, "hold_tns_ns": htns,
                   "violating_endpoints": violations,
                   "sta_coverage_percent": float(re.search(r"STA coverage\s*:\s*([\d.]+)%", timing)[1])},
        "io_assignment_rows": len(new_io), "io_identical": True,
        "clock_constraints_relaxed": False,
        "ram_simulation": "restricted synchronous-read behavioral stand-in; NOT vendor encrypted ERAM model",
        "wrapper_simulation": "ideal clocks, ISP injection, vendor black boxes; NOT board/video-link validation",
    }
    write_json(RELEASE / "resource_comparison.json", metrics)
    print(json.dumps(metrics, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
