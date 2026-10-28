"""Fail-closed paired L06 offline qualification. Never programs hardware or publishes.

Reports refer to the CURRENT local files. Missing, stale or incomplete evidence fails.
Physical acceptance is recorded separately; it is not claimed by this command.
"""
if not __debug__:
    raise SystemExit("Qualification and packaging require Python without -O/-OO.")

from pathlib import Path
import argparse
import datetime
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]
VIDEO_GATES = (
    "protocol_transactions_overlay", "original_l04_regressions", "l04_extensions",
    "top_elaboration", "timing_signoff", "constraints_cdc", "warnings_reviewed",
    "source_and_build_identity", "second_simulator_attempt", "pins_preserved",
    "cross_end_protocol_review",
)
AI_GATES = (
    "native_integer_arithmetic", "integer_geometry", "actual_wire_resolution_pipeline",
    "protocol_and_model_rejection", "pipeline_inference_failure_propagation",
    "production_firmware_build", "conservative_stack_bound", "production_main_state_guard",
)
HARDWARE_GATES = (
    "production_main_cnn", "replay_reset_timeout", "flash_boot_success_failure",
    "TD", "source_freeze", "pins", "warnings",
)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inside(name, base=ROOT):
    path = (base / str(name).replace("\\", "/")).resolve()
    if not path.is_relative_to(ROOT.resolve()):
        raise ValueError("evidence outside candidate: " + str(name))
    return path


class Audit:
    def __init__(self):
        self.checks = []
        self.evidence = {}

    def check(self, name, operation):
        try:
            detail = operation()
            self.checks.append({"name": name, "passed": True, "detail": detail})
            return detail
        except (OSError, ValueError, KeyError, TypeError, AssertionError) as error:
            self.checks.append({"name": name, "passed": False, "detail": str(error)})
            return None

    def read(self, path):
        path = inside(path)
        self.evidence[path.relative_to(ROOT).as_posix()] = sha(path)
        return json.loads(path.read_text(encoding="utf-8-sig"))

    def hashes(self, mapping, base=ROOT):
        assert mapping, "empty hash manifest"
        for name, digest in mapping.items():
            path = inside(name, base)
            actual = sha(path)
            assert actual.lower() == digest.lower(), "stale/missing input: " + str(name)
            self.evidence[path.relative_to(ROOT).as_posix()] = actual
        return len(mapping)

    def gates(self, report, names):
        frozen = {}
        for key in ("sources", "source_sha256", "evidence_hashes", "evidence_sha256"):
            frozen.update({str(k).replace("\\", "/"): v for k, v in report.get(key, {}).items()})
        for name in names:
            gate = report["gates"][name]
            assert gate["passed"] is True, "incomplete gate: " + name
            assert gate["evidence"], "gate has no evidence: " + name
            for evidence in gate["evidence"]:
                normalized = str(evidence).replace("\\", "/")
                assert normalized in frozen, "gate evidence is not hash-bound: " + normalized
                path = inside(evidence)
                assert sha(path) == frozen[normalized], "stale gate evidence: " + normalized
                assert path.is_file(), "missing gate evidence: " + evidence
                self.evidence[path.relative_to(ROOT).as_posix()] = sha(path)
        return list(names)


def timing(report):
    assert report["passed"] is True
    assert report["setup_ns"] >= 0.100, "setup margin < 0.100ns"
    assert report["hold_ns"] >= 0.020, "hold margin < 0.020ns"
    assert report["coverage_percent"] >= 95, "STA coverage <95%"
    assert report["TNS_ns"] == 0 and report["violation_endpoints"] == 0
    assert {x.lower() for x in report["corners"]} == {"slow", "fast"}
    return {key: report[key] for key in
            ("setup_ns", "hold_ns", "coverage_percent", "TNS_ns", "violation_endpoints")}



def routed_timing(audit, path):
    path = inside(path)
    text = path.read_text(errors="replace")
    assert re.search(r"Confidence\s*:\s*Routed", text), "timing is not routed"
    assert re.search(r"Check Corner\s*:\s*Both \(Slow and Fast\)", text)
    assert re.search(r"^Slow\s*\|\s*yes\s+yes", text, re.M)
    assert re.search(r"^Fast\s*\|\s*yes\s+yes", text, re.M)
    groups = re.findall(r"^(Max|Min)\s*:\s*.*?([0-9]+)\s+Viol Endpoints", text, re.M)
    assert len(groups) >= 4 and sum(n == "Max" for n, _ in groups) == sum(n == "Min" for n, _ in groups), "incomplete timing groups"
    assert all(int(v) == 0 for _, v in groups), "routed timing has violated endpoints"
    values = {}
    for name in ("SWNS", "STNS", "HWNS", "HTNS"):
        match = re.search(r"\b" + name + r":\s*([-+0-9.]+)ns", text)
        assert match, "missing timing metric: " + name
        values[name] = float(match[1])
    coverage = re.search(r"STA coverage\s*:\s*([0-9.]+)%", text)
    assert coverage, "missing STA coverage"
    audit.evidence[path.relative_to(ROOT).as_posix()] = sha(path)
    result = {"passed": True, "setup_ns": values["SWNS"], "hold_ns": values["HWNS"],
              "coverage_percent": float(coverage[1]), "TNS_ns": values["STNS"] + values["HTNS"],
              "violation_endpoints": sum(int(v) for _, v in groups), "corners": ["Slow", "Fast"]}
    assert values["STNS"] == 0 and values["HTNS"] == 0
    timing(result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ai-build", required=True, help="relative final AI build directory")
    parser.add_argument("--hardware-summary", default="tests/production_validation.json")
    args = parser.parse_args()
    audit = Audit()
    artifacts = []

    def root_checks():
        report = audit.read("tests/root_checks/summary.json")
        assert report["passed"] is True
        assert {x["name"] for x in report["tests"]} == {
            "shared_flash_layout", "flash_compile", "flash_memory_mock",
            "host_flash_unit", "result_protocol_unit"}
        assert all(x["passed"] is True for x in report["tests"])
        return audit.hashes(report["sources"])
    audit.check("flash_host_protocol_unit_checks_current", root_checks)

    def video():
        report = audit.read("video/validation_summary.json")
        assert report["passed"] is True
        audit.hashes(report["sources"])
        audit.hashes(report["evidence_hashes"])
        audit.gates(report, VIDEO_GATES)
        expected_counts = {"protocol_transactions_overlay": 4, "original_l04_regressions": 27, "l04_extensions": 9}
        for name, count in expected_counts.items():
            gate = report["gates"][name]
            assert gate["count"] == count and len(gate["tests"]) == count
            assert len(set(gate["tests"])) == count, "duplicate test names"
        cross = audit.read("video/tests/results/cross_end_review/summary.json")
        assert cross["passed"] and cross["glyph_pixels"] == 840
        assert len(cross["commands"]) == 4 and all(c["exit_code"] == 0 for c in cross["commands"])
        audit.hashes(cross["sources"])
        routed = inside("video/builds/video_" + report["build_tag"] + "/phy_1/final_timing.rpt")
        raw = routed_timing(audit, routed)
        metric = report["gates"]["timing_signoff"]["metrics"]
        assert metric["STNS_ns"] == 0 and metric["HTNS_ns"] == 0
        assert metric["SWNS_ns"] == raw["setup_ns"] and metric["HWNS_ns"] == raw["hold_ns"]
        assert metric["sta_coverage_percent"] == raw["coverage_percent"]
        for bit in report["bits"]:
            path = inside(bit["path"])
            assert path.stat().st_size == bit["bytes"] and sha(path) == bit["sha256"].lower()
            artifacts.append({"role": "VIDEO", **bit})
        assert len(report["bits"]) >= 1
        return {"build": report["build_tag"], "tests": 41, "timing": metric,
                "second_simulator_cases": report["gates"]["second_simulator_attempt"]["simulated_cases"],
                "full_second_simulator_regression_completed": report["second_simulator"].get("full_second_simulator_regression_completed", False)}
    audit.check("video_regression_timing_identity", video)

    def ai_reference():
        report = audit.read("ai_model/validation_summary.json")
        assert report["offline_pass"] is True
        audit.hashes(report["source_sha256"])
        audit.hashes(report["evidence_sha256"])
        audit.gates(report, AI_GATES)
        assert report["model_sha256"] == sha(ROOT / "ai_model/model.bfb")
        assert report["firmware_hex_sha256"] == sha(ROOT / "ai_model/build/firmware.hex")
        return {"model_sha256": report["model_sha256"], "firmware_sha256": report["firmware_hex_sha256"]}
    audit.check("ai_integer_geometry_model_and_firmware", ai_reference)

    def hardware():
        report = audit.read(args.hardware_summary)
        assert report["passed"] is True
        audit.hashes(report["source_sha256"])
        audit.hashes(report["evidence_hashes"])
        audit.gates(report, HARDWARE_GATES)
        assert report["firmware_hex_sha256"] == sha(ROOT / "ai_model/build/firmware.hex")
        assert report["model_sha256"] == sha(ROOT / "ai_model/model.bfb")
        assert inside(report["ai_build"]) == inside(args.ai_build), "hardware report/build mismatch"
        return list(HARDWARE_GATES)
    audit.check("production_joint_flash_and_fault_coverage", hardware)

    def ai_build():
        directory = inside(args.ai_build)
        manifest = audit.read(directory / "input_manifest.json")
        audit.hashes(manifest["sources"], directory / "inputs")
        origins = audit.read(directory / "origin_manifest.json")
        assert origins["passed"] is True and origins["input_manifest_sha256"] == sha(directory / "input_manifest.json")
        audit.hashes(origins["origin_sources"], ROOT / "extracted/fpga2")
        assert manifest["bram_kib"] == 32
        frozen = directory / "inputs/build/core"
        firmware = audit.read(frozen / "build.json")
        assert firmware["firmware_hex_sha256"] == sha(ROOT / "ai_model/build/firmware.hex") == sha(frozen / "firmware.hex")
        audit.hashes(firmware["sources"], ROOT / "extracted/fpga2/firmware")
        audit.hashes(firmware["sources"], directory / "inputs/firmware")
        assert firmware["reserved_stack_bytes"] >= 8192
        assert firmware["firmware_bss_bytes"] < 32768 - firmware["reserved_stack_bytes"]
        for path in (ROOT / "extracted/fpga2/fpga/rtl").glob("*.v"):
            assert sha(path) == sha(directory / "inputs/fpga/rtl" / path.name), "RTL changed since build: " + path.name
        report = audit.read(directory / "sta_signoff.json")
        metric = timing(report)
        raw = routed_timing(audit, directory / "phy_1/final_timing.rpt")
        for key in metric:
            assert metric[key] == raw[key], "AI timing summary differs from raw report: " + key
        bit = inside(report["bit"])
        assert bit.parent == directory / "phy_1"
        assert sha(bit) == report["bit_sha256"] and bit.stat().st_size > 100000
        artifacts.append({"role": "AI", "path": bit.relative_to(ROOT).as_posix(),
                          "bytes": bit.stat().st_size, "sha256": sha(bit)})
        return metric
    audit.check("ai_final_routed_bit_and_current_firmware", ai_build)

    def rollback():
        report = audit.read("rollback/manifest.json")
        entries = report.get("files", report.get("artifacts"))
        assert isinstance(entries, list) and len(entries) >= 2
        for entry in entries:
            path = inside(entry.get("path", entry.get("file", entry.get("name"))), ROOT / "rollback")
            assert sha(path) == entry["sha256"].lower()
        return len(entries)
    audit.check("historical_rollback_integrity", rollback)

    passed = all(item["passed"] for item in audit.checks)
    result = {"status": "OFFLINE_PAIRED_CANDIDATE_PENDING_BOARD" if passed else "INCOMPLETE_DO_NOT_PROGRAM",
              "qualified_for_test_bit_delivery": passed, "board_verified": False,
              "generated_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
              "checks": audit.checks, "artifacts": artifacts if passed else [],
              "evidence_hashes": audit.evidence, "qualifier_sha256": sha(Path(__file__)),
              "limitations": ["No board programming or flash writes are performed by qualification.",
                  "Physical JEDEC/partition, camera performance, standalone restart and ten-minute acceptance remain pending.",
                  "Enrollment fixtures overlap regression; no measured accuracy claim.",
                  "Second simulator success must be read from the video report; an attempted launch is not a completed regression."]}
    out = ROOT / "qualification"
    out.mkdir(exist_ok=True)
    (out / "summary.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    for check in audit.checks:
        print(("PASS " if check["passed"] else "FAIL ") + check["name"] + ": " + str(check["detail"]))
    print(result["status"])
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
