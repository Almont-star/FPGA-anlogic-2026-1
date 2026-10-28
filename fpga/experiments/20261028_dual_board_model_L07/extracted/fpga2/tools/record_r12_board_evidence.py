"""Summarize saved r12 evidence only. No serial, JTAG, inference or training."""
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
TAG = 'b_board_r12_regfile_r1_20261023'
RESULT = ROOT / 'results/20261022T174150Z_b45862'
OUT = ROOT / 'evidence/board_debug/regfile_r12_20261023'


def read(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def top_normalized(data):
    return re.sub(rb'parameter FIRMWARE="[^"]+"', b'parameter FIRMWARE="__FROZEN__"', data)


def main():
    build = ROOT / 'build/td' / TAG
    manifest = read(build / 'source_manifest.json')
    stale = []
    for row in manifest:
        live, frozen = Path(row['Path']), Path(row['Snapshot'])
        if sha(live).upper() != row['SHA256'].upper():
            stale.append(str(live))
        if live.name == 'design_top_wrapper.v':
            equal = top_normalized(live.read_bytes()) == top_normalized(frozen.read_bytes())
        else:
            equal = sha(live) == sha(frozen)
        if not equal:
            stale.append(str(frozen))
    timing = (build / 'phy_1/camera_to_dsi_display_pr.timing').read_text(errors='replace')
    match = re.search(r'SWNS:\s*([\d.-]+)ns.*?HWNS:\s*([\d.-]+)ns', timing, re.S)
    coverage = float(re.search(r'STA coverage\s*:\s*([\d.]+)%', timing)[1])
    parity = read(RESULT / 'golden_parity.json')
    cases = []
    for p in RESULT.glob('*.json'):
        r = read(p)
        if r.get('backend') != 'FPGA_PICORV32_REAL_MODEL':
            continue
        name = Path(r['file']).name
        checks = [c for c in parity['cases'] if c['file'] == name]
        cases.append({'file': name, 'state': r['state'], 'identity': r['identity'],
                      'warning_required': r['warning_required'],
                      'cycles': r['inference_cycles'],
                      'configured_clock_hz': r['cpu_clock_hz'],
                      'seconds_from_cycles': r['inference_seconds_cycles'],
                      'measured_run_roundtrip_seconds': r['roundtrip_seconds'],
                      'stage_crc32': r['stage_crc32'],
                      'non_cycle_words_match_reference': bool(checks and checks[0]['pass'])})
    bit = build / 'phy_1/camera_to_dsi_display.bit'
    model = ROOT / 'models/deploy/exp7_int8_v1/model.bfb'
    report = {
        'scope': 'SAVED_ACTUAL_BOARD_EVIDENCE_NOT_ACCURACY_OR_FULL_STA_SIGNOFF',
        'recorded_utc': datetime.now(timezone.utc).isoformat(),
        'build_tag': TAG, 'bit': str(bit), 'bit_sha256': sha(bit),
        'model': str(model), 'model_sha256': sha(model),
        'frozen_build_inputs_checked': len(manifest), 'stale_inputs': stale,
        'setup_wns_ns': float(match[1]), 'hold_wns_ns': float(match[2]),
        'sta_coverage_percent': coverage, 'full_sta_signoff': False,
        'connection_at_start_before_upload': read(RESULT / 'connection.json'),
        'selftest': read(RESULT / 'selftest.json'),
        'actual_model_cases': sorted(cases, key=lambda x: x['file']),
        'full_golden_completed': parity['completed'],
        'full_golden_passed': parity['passed'],
        'accuracy_claim_supported': False,
        'identity_case_verified': any(c['state'] == 'registered' and c['non_cycle_words_match_reference'] for c in cases),
        'warning_case_verified': any(c['warning_required'] and c['non_cycle_words_match_reference'] for c in cases),
        'results': str(RESULT),
        'host_execution_sources_sha256': {str(p.relative_to(ROOT)): sha(p) for p in
                                        sorted((ROOT / 'host').glob('*.py'))},
        'server_training_used_for_this_bringup': False,
        'flash_written': False,
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / 'bringup_summary.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({k: report[k] for k in ('frozen_build_inputs_checked', 'stale_inputs',
          'full_golden_completed', 'full_golden_passed', 'identity_case_verified', 'warning_case_verified')}, indent=2))
    if stale:
        raise SystemExit('Build inputs no longer match; saved board packets must not be discarded.')


if __name__ == '__main__':
    main()
