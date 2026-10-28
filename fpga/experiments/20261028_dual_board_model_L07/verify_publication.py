"""Verify published L07 bytes without tools, serial ports, or private fixtures."""
from pathlib import Path
import hashlib
import json
import zipfile

root = Path(__file__).resolve().parent
repo = root.parents[2]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

sources = json.loads((root / 'PUBLIC_SOURCE_SHA256.json').read_text(encoding='utf-8'))
for name, expected in sources.items():
    assert digest(root / name) == expected, 'Source mismatch: ' + name
omissions = json.loads((root / 'PUBLICATION_OMISSIONS.json').read_text(encoding='utf-8'))
for item in omissions['items']:
    assert not (root / item['file']).exists(), 'Local-only file present: ' + item['file']
release = repo / 'release/L07_20261028'
for line in (release / 'SHA256SUMS.txt').read_text(encoding='utf-8').splitlines():
    expected, name = line.split('  ', 1)
    assert digest(release / name) == expected, 'Release mismatch: ' + name
manifest = json.loads((release / 'RELEASE_MANIFEST.json').read_text(encoding='utf-8'))
for item in manifest['artifacts']:
    path = release / item['file']
    assert path.stat().st_size == item['bytes']
    assert digest(path) == item['sha256'], item['file']
archive = repo / 'release/L07_20261028_runtime.zip'
expected = archive.with_suffix('.zip.sha256.txt').read_text().split()[0]
assert digest(archive) == expected
with zipfile.ZipFile(archive) as bundle:
    assert bundle.testzip() is None
    for path in release.rglob('*'):
        if path.is_file():
            name = 'L07_20261028/' + path.relative_to(release).as_posix()
            assert bundle.read(name) == path.read_bytes(), name
print('PASS:', len(sources), 'source/evidence hashes, release hashes and runtime ZIP; no board I/O')
