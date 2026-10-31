"""Read-only publication checks; report matching file names, never secret values."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import zipfile


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('publication', type=Path)
    args = parser.parse_args()
    pub = args.publication.resolve()
    manifest = load(pub / 'PUBLICATION_FINAL_20261031.json')
    drift = [name for name, item in manifest['files'].items() if sha(pub / name) != item['sha256']]
    ai = pub / 'fpga/experiments/20261031_dual_board_perf_L11'
    origins = load(ai / 'builds/ai_L11_rows_r1/input_manifest.json')['origin_sources']
    missing = [name for name, digest in origins.items()
               if not (ai / 'extracted/fpga2' / name).is_file()
               or sha(ai / 'extracted/fpga2' / name) != digest]
    delivery = ai / 'deliveries/L11_sram_test_candidate_20261031_r1'
    sealed = load(delivery / 'MANIFEST.sha256.json')['files']
    exact = 0
    redacted_sealed = []
    for p, item in sealed.items():
        if sha(delivery / p) == item['sha256']:
            exact += 1
        else:
            derived = load(delivery / p)['_publication_redactions']
            assert derived['original_sha256'] == item['sha256'] and not derived['new_qualification_claimed']
            redacted_sealed.append(p)
    release = pub / 'release/FINAL_20261031'
    released = load(release / 'RELEASE_MANIFEST.json')['files']
    assert all(sha(release / p) == item['sha256'] for p, item in released.items())
    for line in (release / 'SHA256SUMS.txt').read_text().splitlines():
        digest, name = line.split('  ', 1)
        assert sha(release / name) == digest
    with zipfile.ZipFile(pub / 'release/FINAL_20261031_runtime.zip') as archive:
        assert archive.testzip() is None
        assert not any(Path(name).suffix.lower() in {'.dmp', '.png', '.jpg', '.npy', '.rgb', '.raw'} for name in archive.namelist())
    forbidden = []
    secrets = []
    vector_arrays = []
    high_confidence = {
        'provider_token': re.compile(r'(?:github_pat_[A-Za-z0-9_]{40,}|gh[pousr]_[A-Za-z0-9]{30,}|AKIA[A-Z0-9]{16}|sk-proj-[A-Za-z0-9_-]{40,})'),
        'private_key': re.compile(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
        'literal_credential': re.compile(r'''(?i)\b(?:password|passwd|api_key|access_token)\s*[:=]\s*['"]([^'"\n]{6,})['"]'''),
    }

    def scan_vectors(value, key, filename):
        if isinstance(value, list):
            if len(value) == 128 and all(isinstance(x, (int, float)) for x in value):
                vector_arrays.append({'file': filename, 'key': key})
            for i, child in enumerate(value):
                if isinstance(child, (list, dict)):
                    scan_vectors(child, key + '/' + str(i), filename)
        elif isinstance(value, dict):
            for name, child in value.items():
                if isinstance(child, (list, dict)):
                    scan_vectors(child, key + '/' + name, filename)

    for name in manifest['files']:
        path = pub / name
        if path.suffix.lower() in {'.dmp', '.png', '.jpg', '.npy', '.npz', '.rgb', '.raw', '.pem', '.pfx', '.lic'}:
            forbidden.append(name)
        if path.suffix.lower() in {'.bit', '.bfb', '.qnet', '.bin', '.zip'}:
            continue
        body = path.read_bytes().decode('utf-8', errors='replace')
        for rule, pattern in high_confidence.items():
            for match in pattern.finditer(body):
                secrets.append({'file': name, 'line': body.count('\n', 0, match.start()) + 1, 'rule': rule})
        if path.suffix == '.json':
            scan_vectors(load(path), '', name)
    report = {'public_hash_bindings': len(manifest['files']), 'hash_drift': drift,
              'AI_production_inputs': len(origins), 'AI_missing_or_changed_inputs': missing,
              'sealed_AI_unchanged_files_verified': exact, 'sealed_AI_derived_reports': redacted_sealed,
              'release_files_verified': len(released),
              'forbidden_files': forbidden, 'credential_findings': secrets,
              'review_128_number_array_count': len(vector_arrays),
              'review_128_number_array_files': sorted({x['file'] for x in vector_arrays}), 'runtime_zip_valid': True}
    print(json.dumps(report, indent=2))
    return 1 if drift or missing or forbidden or secrets or vector_arrays else 0


if __name__ == '__main__':
    raise SystemExit(main())
