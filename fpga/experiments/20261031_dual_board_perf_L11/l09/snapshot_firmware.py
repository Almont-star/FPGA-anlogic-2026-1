"""Seal a successfully linked L09 software variant without overwriting snapshots."""
from pathlib import Path
import argparse
import hashlib
import json
import shutil

ROOT = Path(__file__).resolve().parents[1]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('name', choices=('quant_only', 'fused_rows', 'fused_compact'))
    args = parser.parse_args()
    build = ROOT / 'ai_model/build'
    firmware = ROOT / 'extracted/fpga2/firmware'
    meta = json.loads((build / 'build.json').read_text(encoding='utf-8'))
    assert meta['firmware_hex_sha256'] == sha(build / 'firmware.hex')
    assert meta['bram_words'] == 8192 and meta['reserved_stack_bytes'] == 8192
    assert meta['firmware_bss_bytes'] < 0x6000
    for name, digest in meta['sources'].items():
        assert sha(firmware / name) == digest, 'stale source: ' + name
    destination = ROOT / 'candidates' / args.name
    assert not destination.exists(), 'snapshot already exists'
    destination.mkdir(parents=True)
    shutil.copytree(build, destination / 'build', ignore=shutil.ignore_patterns('compile_*'))
    shutil.copytree(firmware, destination / 'firmware')
    for name in ('build_firmware.py', 'audit_stack.py'):
        shutil.copy2(ROOT / 'ai_model' / name, destination / name)
    files = {p.relative_to(destination).as_posix(): sha(p)
             for p in sorted(destination.rglob('*')) if p.is_file()}
    record = {'schema': 1, 'variant': args.name,
              'scope': 'LINK_AND_STATIC_STACK_ONLY_NOT_NUMERICAL_OR_BOARD',
              'files': files, 'firmware': meta,
              'model_sha256': sha(ROOT / 'ai_model/model.bfb')}
    (destination / 'manifest.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'variant': args.name, 'binary_bytes': meta['binary_bytes'],
                      'bss_end': meta['firmware_bss_bytes'],
                      'stack_bound': meta['conservative_stack_bound']}))


if __name__ == '__main__':
    main()
