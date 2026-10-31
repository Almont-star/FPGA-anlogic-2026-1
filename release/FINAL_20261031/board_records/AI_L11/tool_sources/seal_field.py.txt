"""Bind completed field records and their observer sources in a separate manifest."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
FIELD = ROOT / 'field_reports'


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    report = json.loads((FIELD / 'L11_performance.json').read_text(encoding='utf-8'))
    assert report['NO_FACE_AI_timing_gate_passed'] and report['restored_L11_verified']
    assert report['sealed_package_unchanged'] and report['sealed_files_verified'] == 90
    original = json.loads((FIELD / 'offline_evidence_recheck.json').read_text(encoding='utf-8'))
    assert original['status'] == 'PASS' and not original['mismatches']
    archive = FIELD / 'tool_sources'
    archive.mkdir(exist_ok=True)
    source_hashes = {}
    for name in ('observe_phase.py', 'field_report.py', 'verify_runtime.py', 'seal_field.py'):
        source = ROOT / 'l11' / name
        copy = archive / (name + '.txt')
        copy.write_bytes(source.read_bytes())
        source_hashes['l11/' + name] = sha(source)
    for phase in ('before', 'candidate', 'after'):
        assert report['phases'][phase]['script_sha256'] == source_hashes['l11/observe_phase.py']
    assert report['post_comparison_restore']['script_sha256'] == source_hashes['l11/verify_runtime.py']
    out = FIELD / 'L11_field_manifest.sha256.json'
    files = {p.relative_to(FIELD).as_posix(): {'sha256': sha(p), 'bytes': p.stat().st_size}
             for p in sorted(FIELD.rglob('*')) if p.is_file() and p != out}
    manifest = {'sealed_utc': datetime.now(timezone.utc).isoformat(),
                'scope': 'NO FACE AI timing only; full identity and video UPD pending',
                'bit_sha256': report['post_comparison_restore']['bit_sha256'],
                'model_sha256': report['model_sha256'], 'observer_sources': source_hashes,
                'sealed_candidate_manifest_sha256': report['sealed_manifest_sha256'],
                'files': files}
    out.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    for name, binding in files.items():
        assert sha(FIELD / name) == binding['sha256'], name
    print(json.dumps({'field_files_verified': len(files), 'manifest_sha256': sha(out),
                      'restored_L11_verified': True, 'formal_samples': 90}))


if __name__ == '__main__':
    main()
