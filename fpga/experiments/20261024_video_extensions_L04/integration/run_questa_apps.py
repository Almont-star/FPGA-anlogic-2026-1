"""Serialize the original 20 application scenarios on the local Questa license."""
from pathlib import Path
import argparse
from datetime import datetime, timezone
import hashlib
import json
import re
import subprocess

HERE = Path(__file__).resolve().parent
CASE = HERE / "video_source"
TESTS = ["tb_alert_control", "tb_gray_96", "tb_red_mask", "tb_video_mode_mux_96",
         "tb_target_stats_96", "tb_key_control", "tb_mode_control", "tb_motion_intrusion",
         "tb_frame_metadata_cdc", "tb_xt_osd_overlay", "tb_xt_video_pipeline_96",
         "tb_vision_app_top", "tb_style_map_96", "tb_key_bank_router",
         "tb_switch_control", "tb_contrast_enhance_96", "tb_display_stream_96",
         "tb_brightness_compare", "tb_xt_detail_enhance_hdmi", "tb_xt_rgb_diagnostic_hdmi"]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_-]+", args.tag):
        raise ValueError("Invalid tag")
    out = HERE / "results" / ("questa_apps_" + args.tag)
    out.mkdir(parents=True, exist_ok=False)
    app = CASE / "fpga/rtl/app"
    sources = [*sorted(app.glob("*.v")), *sorted((CASE / "fpga/rtl/reference").glob("*.v")),
               *(CASE / "fpga/sim" / (test + ".v") for test in TESTS)]
    tracked = [*sources, app / "xt_params.vh", Path(__file__)]
    def hashes():
        return {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in tracked}
    before = hashes()
    base = Path("C:/intelFPGA_lite/24.1std/questa_fse/win64")
    report = {"Result": "RUNNING", "Inputs": before, "StartedUtc": datetime.now(timezone.utc).isoformat(), "Runs": [], "Commands": []}
    def save():
        (out / "summary.json").write_text(json.dumps(report, indent=2))
    def run(command, filename):
        report["Commands"].append(command)
        completed = subprocess.run(command, cwd=out, capture_output=True, text=True)
        text = completed.stdout + completed.stderr
        (out / filename).write_text(text)
        if completed.returncode or re.search(r"(?im)^\s*#?\s*\*\*\s*(?:Error|Fatal)\b", text):
            raise RuntimeError("Questa failure: " + filename)
        return text
    save()
    try:
        run([str(base / "vlib.exe"), "work"], "library.log")
        run([str(base / "vlog.exe"), "-sv", "-work", "work", "+incdir+" + str(app), *map(str, sources)], "compile.log")
        for name in TESTS:
            log = run([str(base / "vsim.exe"), "-c", "-do", "run -all; quit -f", "work." + name], name + ".log")
            if name + " PASS" not in log or re.search(r"\bFATAL\b|\bFAIL\b", log):
                raise RuntimeError("Missing pass marker: " + name)
            report["Runs"].append({"Test": name, "Result": "PASS"})
            save()
            print(name + " PASS", flush=True)
        report["Result"] = "PASS"
    except Exception as error:
        report["Result"] = "FAIL"
        report["Error"] = str(error)
    report["InputsUnchanged"] = before == hashes()
    if not report["InputsUnchanged"]:
        report["Result"] = "FAIL"
    report["Count"] = len(report["Runs"])
    report["FinishedUtc"] = datetime.now(timezone.utc).isoformat()
    save()
    print(json.dumps({"Result": report["Result"], "Count": report["Count"], "Summary": str(out / "summary.json")}))
    if report["Result"] != "PASS":
        raise SystemExit(1)


if __name__ == "__main__":
    main()
