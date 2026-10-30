"""Post-build evidence audit. Passing STA is not board or full CDC signoff."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()

def load(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))

def mailbox_names(name):
    # TD can canonicalize a displayed bit to its continuous-assignment wire.
    # Allow only the exact bit alias defined by the packed RTL assignment, not
    # arbitrary names observed after synthesis. get_regs still must return one.
    allowed = {name, "{" + name + "}"}
    fields = [("display_valid",1),("stale",1),("fresh",1),("state",3),
              ("identity",2),("warning",1),("bx",11),("by",10),("bw",11),
              ("bh",10),("result_frame",32),("perf_frame",32),("cap_cycles",32),
              ("tx_cycles",32),("wait_cycles",32),("interval_cycles",32),
              ("perf_flags",3),("infer_digits",20),("age_digits",20)]
    bit = 0
    for field, width in reversed(fields):
        for index in range(width):
            if name == f"u_cnn_roi_overlay/displayed[{bit}]":
                alias = "u_cnn_roi_overlay/" + field + (f"[{index}]" if width > 1 else "")
                allowed.update((alias, "{" + alias + "}"))
            bit += 1
    assert bit == 286
    return allowed


def audit(tag, apps_tag):
    build = ROOT / "builds" / ("video_" + tag)
    checks = {}
    manifest = load(build / "source_manifest.json")
    changed = [x["Path"] for x in manifest if not Path(x["Path"]).is_file()
               or sha(Path(x["Path"])) != x["SHA256"].upper()]
    checks["manifest_matches_current_inputs"] = not changed
    checks["build_reported_unchanged_inputs"] = load(build / "source_after.json")["InputsUnchanged"]
    stages = load(build / "stage_exits.json")
    if isinstance(stages, dict):
        stages = [stages]
    checks["two_completed_stages"] = len(stages) == 2 and all(
        x["ExitCode"] == 0 and x["CompletionMarker"] for x in stages)
    policy = load(ROOT / "scripts/video_cdc_policy.json")
    required = policy["RequiredRegisters"] + policy["ExtensionRequiredRegisters"]
    for stage in ("syn_1", "phy_1"):
        objects = build / stage / "cdc_objects.txt"
        rows = [x.split("|", 1) for x in objects.read_text().splitlines()] if objects.is_file() else []
        checks[stage + "_174_exact_cdc_objects"] = (
            len(rows) == len(required) == 174
            and all(row[0] == name and row[1] in (name, "{" + name + "}")
                    for row, name in zip(rows, required)))
        log = (build / stage / "console.log").read_text(errors="replace")
        checks[stage + "_cdc_audit_completed"] = "CDC_OBJECTS_PASS" in log
        checks[stage + "_no_errors"] = not re.search(r"(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b", log)
    for stage in ("syn_1", "phy_1"):
        rows = [line.split("|", 1) for line in (build / stage / "mailbox_objects.txt").read_text().splitlines()]
        expected = policy["MailboxSourceRegisters"]
        checks[stage + "_held_mailbox_objects"] = len(rows) == len(expected) and all(
            row[0] == name and row[1] in mailbox_names(name) for row, name in zip(rows, expected))
    sdc = (ROOT / "integration/video_image.sdc").read_text()
    checks["all_286_payload_bits_constrained"] = all(
        f"set_max_delay -from [get_regs {{u_cnn_roi_overlay/mailbox[{i}]}}] -to [get_regs {{u_cnn_roi_overlay/displayed[{i}]}}] -datapath_only 10.000" in sdc
        for i in range(286))
    prep = load(ROOT / "integration/video_preparation.json")
    frozen = prep["OriginalConstraints"]
    checks["five_original_constraints_unchanged"] = len(frozen) == 5 and all(
        sha(base / x["Path"]) == x["BaselineSHA256"].upper()
        for x in frozen for base in (
            ROOT / "integration/video_source", Path(prep["Baseline"])))
    timing_file = build / "phy_1/camera_to_dsi_display_pr.timing"
    timing = timing_file.read_text(errors="replace") if timing_file.is_file() else ""
    metrics = {}
    for field in ("SWNS", "STNS", "HWNS", "HTNS"):
        match = re.search(field + r":\s*(-?\d+(?:\.\d+)?)ns", timing)
        if match:
            metrics[field + "_ns"] = float(match[1])
    checks["routed_setup_hold_pass"] = (
        "Confidence          : Routed" in timing and "Both (Slow and Fast)" in timing
        and re.search(r"Slow\s*\|\s*yes\s+yes", timing) is not None
        and re.search(r"Fast\s*\|\s*yes\s+yes", timing) is not None
        and len(metrics) == 4 and metrics["SWNS_ns"] >= .100
        and metrics["HWNS_ns"] >= .020
        and metrics["STNS_ns"] == 0 and metrics["HTNS_ns"] == 0)
    violations = [int(v) for v in re.findall(r"(\d+) Viol Endpoints", timing)]
    checks["reported_violation_endpoints_zero"] = bool(violations) and all(v == 0 for v in violations)
    coverage = re.search(r"STA coverage\s*:\s*([\d.]+)%", timing)
    if coverage:
        metrics["sta_coverage_percent"] = float(coverage[1])
    checks["sta_coverage_95_percent"] = metrics.get("sta_coverage_percent", 0) >= 95
    ext = load(ROOT / "tests/results/summary.json")
    expected_ext = {x.stem for x in (ROOT / "tests").glob("tb_ext_*.v")}
    checks[f"extension_regression_{len(expected_ext)}_pass"] = (
        len(ext) == len(expected_ext)
        and {x["test"] for x in ext} == expected_ext
        and all(x["passed"] for x in ext))
    provenance = load(ROOT / "tests/results/source_provenance.json")
    checks["extension_test_sources_match"] = all(
        sha(ROOT / path) == digest.upper() for path, digest in provenance["sources"].items())
    apps = load(ROOT / "integration/results" / ("apps_" + apps_tag) / "summary.json")
    checks["legacy_regression_27_pass"] = apps["Result"] == "PASS" and apps["Count"] == 27 and apps["InputsUnchanged"]
    checks["legacy_sources_match"] = all(Path(path).is_file() and sha(Path(path)) == digest.upper()
                                              for path,digest in apps["Inputs"].items())
    checks["real_wrapper_top_pass"] = "tb_design_top_wrapper_controls" in apps["Passes"]
    protocol = load(ROOT / "tests/results/protocol_v4/summary.json")
    checks["protocol_display_6_pass"] = protocol["passed"] and protocol["inputs_unchanged"] and len(protocol["tests"]) == 6
    checks["protocol_sources_match"] = all(Path(path).is_file() and sha(Path(path)) == digest.upper()
                                              for path,digest in protocol["inputs"].items())
    bits = [{"path": str(x.relative_to(ROOT)), "bytes": x.stat().st_size, "sha256": sha(x)}
            for x in sorted((build / "phy_1").glob("*.bit"))]
    checks["both_bitstreams_present"] = len(bits) == 2 and all(x["bytes"] > 1000000 for x in bits)
    report = {"build_tag": tag, "audited_utc": datetime.now(timezone.utc).isoformat(),
              "checks": checks, "passed": all(checks.values()), "timing": metrics,
              "auditor_sha256": sha(Path(__file__)),
              "changed_inputs": changed, "bits": bits,
              "board_verified": False, "full_cdc_signoff": False, "apps_tag": apps_tag,
              "status": "OFFLINE_CANDIDATE_ONLY" if all(checks.values()) else "NOT_QUALIFIED",
              "limitations": ["Vendor PHY/DDR black boxes in wrapper regression",
                  "STA coverage is not 100%; frozen baseline async clock groups retained",
                  "Exact register existence is not physical synchronizer/MTBF signoff",
                  "Sensor/HDMI/AI link, latency and AE convergence require board acceptance"]}
    out = build / "candidate_audit.json"
    out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report["passed"] else 1

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-tag", required=True)
    parser.add_argument("--apps-tag", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_-]+", args.build_tag):
        parser.error("invalid build tag")
    sys.exit(audit(args.build_tag, args.apps_tag))
