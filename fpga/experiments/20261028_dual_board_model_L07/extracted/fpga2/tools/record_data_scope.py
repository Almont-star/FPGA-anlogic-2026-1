"""Record existing dataset protocol metadata; no image reads or dataset changes."""
from collections import Counter
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SERVER = ROOT.parent


def main():
    paths = {'face_presence': SERVER / 'datasets/face_presence/937b22433b0c4fc8/manifest.json',
             'identity': SERVER / 'datasets/identity_protocol/ceb315f0025f9f78/manifest.json'}
    data = {k: json.loads(p.read_text(encoding='utf-8')) for k, p in paths.items()}
    det, identity = data['face_presence'], data['identity']
    validation = [r for r in identity['records'] if r['split'] == 'validation' and r['evaluation_state'] == 'ok']
    result = {'scope': 'EXISTING_OFFLINE_PROTOCOL_NOT_CAMERA_OR_BOARD_ACCEPTANCE',
              'manifest_sha256': {k: hashlib.sha256(p.read_bytes()).hexdigest() for k, p in paths.items()},
              'presence': {k: v for k, v in det.items() if k != 'records'},
              'identity_validation_counts': dict(Counter(r['identity'] for r in validation)),
              'registered_validation_images': sum(r['identity'] in ('ai_test', 'wangyao', 'zhoujinhao') for r in validation),
              'unknown_validation_images': sum(r['identity'] not in ('ai_test', 'wangyao', 'zhoujinhao') for r in validation),
              'limitations': ['negative images are annotation-filtered background crops, not manually accepted camera empty frames',
                             'identity validation has only five registered images',
                             'golden includes enrollment images; not an independent accuracy set']}
    out = ROOT / 'evidence/integer/data_scope.json'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(out)


if __name__ == '__main__':
    main()
