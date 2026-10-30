"""Export one behavioral-DDR simulation profile, never label it a board benchmark."""
from pathlib import Path
import hashlib
import json
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'host'))
from performance import decode
joint = ROOT / 'tests/production_joint_L08_reference_r2'
profile = joint / 'result.json.profile.bin'
summary = joint / 'summary.json'
assert json.loads(summary.read_text())['passed']
record = decode(profile.read_bytes())
report = {'scope': 'ONE_BEHAVIORAL_DDR_RV32_GPIO_CNN_SIMULATION_NOT_BOARD',
          'samples': 1, 'median_p95_qualification': False, 'record': record,
          'timings_ms': {k: cycles / 50000 for k, cycles in record['cycles'].items()},
          'source_sha256': {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                            for p in [Path(__file__), profile, summary]}}
(ROOT / 'tests/l08/rtl_reference_profile.json').write_text(json.dumps(report, indent=2))
print(json.dumps(report['timings_ms'], indent=2))
