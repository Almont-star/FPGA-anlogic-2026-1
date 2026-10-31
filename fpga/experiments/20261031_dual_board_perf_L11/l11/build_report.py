"""Review this candidate's routed resources and inherited warnings; no board IO."""
from pathlib import Path
from collections import Counter
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT.parent / '20261029_dual_board_perf_L09'
sources = {}


def read(path):
    sources[str(path)] = hashlib.sha256(path.read_bytes()).hexdigest()
    return path.read_text(errors='replace')


def review(build):
    area = read(build / 'phy_1/camera_to_dsi_display_phy.area')
    resources = {name: {'used': int(a), 'available': int(b), 'percent': float(c)}
                 for name, a, b, c in re.findall(
                     r'^#(IO|lut6|slice|eram|dsp|pll|gclk)\s+(\d+)\s+out of\s+(\d+)\s+([\d.]+)%', area, re.M)}
    assert len(resources) == 7
    check = read(build / 'phy_1/camera_to_dsi_display_chk.timing')
    issues = {name: int(count) for name, count in re.findall(
        r'^\d+\. checking ([^\n(]+)\((\d+)\)', check, re.M)}
    warnings = {}
    for stage in ('syn_1', 'phy_1'):
        lines = [line for path in (build / stage).glob('*.logw')
                 for line in read(path).splitlines() if 'WARNING:' in line]
        warnings[stage] = {'counts_by_code': dict(Counter(line.split()[0] for line in lines)),
                           'unique_messages': sorted(set(lines))}
    return {'resources': resources, 'timing_check_issues': issues, 'warnings': warnings}


def main():
    candidate = review(ROOT / 'builds/ai_L11_rows_r1')
    baseline = review(BASE / 'builds/ai_L09_fused_r1')
    report = {'scope': 'L11_ROUTED_AI_REVIEW_NOT_BOARD_OR_FULL_CDC_SIGNOFF',
              'candidate': candidate, 'baseline_L09': baseline,
              'resources_within_capacity': all(v['used'] <= v['available']
                                               for v in candidate['resources'].values()),
              'source_sha256': sources,
              'script_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'video': 'UNCHANGED_REUSE_L10B_NOT_REBUILT',
              'limitations': ['Vendor warnings and unconstrained paths remain; not warning-free.',
                              'CDC register/path audit is not full physical CDC/MTBF signoff.',
                              'No clocks, constraints, CNN, DDR or pins changed.']}
    target = ROOT / 'tests/l11/build_review.json'
    target.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'within_capacity': report['resources_within_capacity'],
                      'resources': candidate['resources']}))


if __name__ == '__main__':
    main()
