from pathlib import Path
import hashlib,json,tarfile
ROOT=Path(__file__).resolve().parents[1]
files=[]
for folder in ['firmware','tools','host','tests','fpga/rtl','fpga/sim','config','third_party/picorv32','docs','md']:
    for p in (ROOT/folder).rglob('*'):
        if p.is_file() and '__pycache__' not in p.parts and not p.is_symlink():files.append(p)
files += [ROOT/name for name in ['README.md','setup_host.ps1','run_board_test.ps1','check_files.ps1'] if (ROOT/name).is_file()]
out=ROOT/'build';out.mkdir(exist_ok=True)
with tarfile.open(out/'source_upload.tar.gz','w:gz') as tf:
    for p in sorted(files):tf.add(p,arcname=p.relative_to(ROOT).as_posix(),recursive=False)
(out/'source_manifest.json').write_text(json.dumps({p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(files)},indent=2)+'\n')
print(out/'source_upload.tar.gz',len(files))
