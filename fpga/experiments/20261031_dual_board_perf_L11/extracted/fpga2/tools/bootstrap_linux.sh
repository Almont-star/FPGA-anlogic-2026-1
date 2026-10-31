#!/usr/bin/env bash
# No sudo / no conda changes / only writes below this source checkout.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .tools/debs .tools/sysroot build
python3 - <<'PY'
import urllib.request,hashlib,json,subprocess
from pathlib import Path
root=Path.cwd(); records=[]
for filename in [
 'pool/universe/g/gcc-riscv64-unknown-elf/gcc-riscv64-unknown-elf_9.3.0-0ubuntu1_amd64.deb',
 'pool/universe/b/binutils-riscv64-unknown-elf/binutils-riscv64-unknown-elf_2.34-0ubuntu1_amd64.deb',
 'pool/universe/i/iverilog/iverilog_10.3-1build1_amd64.deb']:
 p=root/'.tools/debs'/Path(filename).name
 if not p.exists(): urllib.request.urlretrieve('https://archive.ubuntu.com/ubuntu/'+filename,p)
 records.append({'url':'https://archive.ubuntu.com/ubuntu/'+filename,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
 subprocess.run(['dpkg-deb','-x',str(p),str(root/'.tools/sysroot')],check=True)
(root/'.tools/tool_manifest.json').write_text(json.dumps(records,indent=2)+'\n')
PY
