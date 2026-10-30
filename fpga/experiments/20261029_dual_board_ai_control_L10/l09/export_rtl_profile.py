"""Compare single fixed-input simulated profiles, never physical speed qualification."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = Path(json.loads((ROOT / 'BASELINE_L08.json').read_text(encoding='utf-8'))['baseline'])
sys.path.insert(0, str(ROOT / 'host'))
from performance import decode


def main():
    old = BASE / 'tests/production_joint_L08_reference_r2'
    new = ROOT / 'tests/production_joint_L09_fused_r1'
    inputs = []
    profiles = []
    for path in (old, new):
        summary = json.loads((path / 'summary.json').read_text(encoding='utf-8'))
        assert summary['passed']
        inputs.extend(path / name for name in ('summary.json', 'frame.rgb', 'result.json.profile.bin'))
        profiles.append(decode((path / 'result.json.profile.bin').read_bytes()))
    assert inputs[1].read_bytes() == inputs[4].read_bytes(), 'fixed input differs'
    assert not profiles[0]['fused'] and profiles[1]['fused']
    assert profiles[0]['state'] == profiles[1]['state']
    timings = [{k: v / 50000 for k, v in p['cycles'].items()} for p in profiles]
    report = {'scope': 'ONE_FIXED_INPUT_BEHAVIORAL_DDR_RV32_SIMULATION_NOT_BOARD_ABA',
              'samples_per_variant': 1, 'physical_speedup_qualified': False,
              'reference': {'record': profiles[0], 'timings_ms': timings[0]},
              'candidate': {'record': profiles[1], 'timings_ms': timings[1]},
              'source_sha256': {str(p): hashlib.sha256(p.read_bytes()).hexdigest()
                                for p in [Path(__file__), ROOT / 'host/performance.py', *inputs]},
              'limitations': ['Behavioral DDR is not physical controller latency.',
                              'These single runs are not median/P95 or physical speedup.']}
    (ROOT / 'tests/l09/rtl_profile_comparison.json').write_text(
        json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'reference_ms': timings[0], 'candidate_ms': timings[1]}, indent=2))


if __name__ == '__main__':
    main()
