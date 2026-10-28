"""Run all preserved quality20 application cases against the L02 wrapper."""
from pathlib import Path
import argparse
from datetime import datetime, timezone
import hashlib
import json
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
CASE = HERE / "video_source"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_-]+", args.tag):
        raise ValueError("Bad tag")
    out = HERE / "results" / ("apps_" + args.tag)
    out.mkdir(parents=True, exist_ok=False)
    paths = [*list((CASE / "fpga/rtl").rglob("*.v")), *list((CASE / "fpga/sim").rglob("*.v")),
             *list((CASE / "fpga/xt_vision/user_source").rglob("*.v")), *list((ROOT / "rtl").glob("*.v")),
             CASE / "fpga/sim/run_iverilog.ps1", Path(__file__)]
    paths = sorted(set(paths))
    def hashes():
        return {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
    before = hashes()
    report = {"Result": "RUNNING", "Inputs": before, "StartedUtc": datetime.now(timezone.utc).isoformat()}
    summary = out / "summary.json"
    summary.write_text(json.dumps(report, indent=2))
    import shutil
    pwsh = shutil.which("pwsh") or shutil.which("powershell")
    if not pwsh: raise FileNotFoundError("PowerShell")
    command = [str(pwsh), "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(CASE / "fpga/sim/run_iverilog.ps1"),
               "-IcarusBin", "C:/iverilog/bin", "-TDHome", "C:/Users/35087/Desktop/FPGA-local-tools", "-BuildDirectory", str(out)]
    report["Command"] = command
    with (out / "runner.log").open("w", encoding="utf-8") as stream:
        completed = subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT)
    log = (out / "runner.log").read_text(encoding="utf-8", errors="replace")
    report["ExitCode"] = completed.returncode
    report["Passes"] = re.findall(r"^(tb_\w+) PASS\s*$", log, re.M)
    report["Count"] = len(report["Passes"])
    report["InputsUnchanged"] = before == hashes()
    report["Result"] = "PASS" if completed.returncode == 0 and report["Count"] == 27 and report["InputsUnchanged"] else "FAIL"
    report["FinishedUtc"] = datetime.now(timezone.utc).isoformat()
    summary.write_text(json.dumps(report, indent=2))
    print(json.dumps({"Result": report["Result"], "Passes": report["Count"], "Summary": str(summary)}))
    if report["Result"] != "PASS":
        raise SystemExit(1)


if __name__ == "__main__":
    main()
