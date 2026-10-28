#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
EVIDENCE="evidence/accel/bash_$(date -u +%Y%m%dT%H%M%SZ)"
export BF_SIM_EVIDENCE="$EVIDENCE"
mkdir -p build/r13_accelerator "$EVIDENCE"
python3 tools/make_requant_vectors.py
IVL="$PWD/.tools/sysroot/usr/bin/iverilog"
IVL_LIB="$PWD/.tools/sysroot/usr/lib/x86_64-linux-gnu/ivl"
VVP="$PWD/.tools/sysroot/usr/bin/vvp"
python3 - <<'PY'
from pathlib import Path
import sys
sys.path.insert(0,'host')
from protocol import encode
import struct
p=[encode(1,1),encode(7,2),encode(1,3),encode(1,4),encode(5,5),
   encode(2,6,struct.pack('<I',0)+bytes((i*37+11)&255 for i in range(1000))),
   encode(6,7,struct.pack('<II',0,1000))]
p[2]=p[2][:-1]+bytes([p[2][-1]^1]);b=b''.join(p)
Path('build/r13_accelerator/fw_packets.hex').write_text(''.join('%02x\n'%x for x in b));Path('build/r13_accelerator/fw_packets_length.txt').write_text(str(len(b)))
PY
for test in uart cache cache_timeout line_arbiter requant_pipe ddr_bridge boot_report firmware; do
 "$IVL" -B "$IVL_LIB" -g2012 -s "tb_$test" -o "build/tb_$test.vvp" "fpga/sim/tb_$test.v" fpga/rtl/*.v third_party/picorv32/picorv32.v 2>&1 | tee "${EVIDENCE}/${test}_compile.log"
 "$VVP" -M "$IVL_LIB" "build/tb_$test.vvp" 2>&1 | tee "${EVIDENCE}/${test}_run.log"
 grep -q "tb_$test PASS" "${EVIDENCE}/${test}_run.log"
done
python3 - <<'PY'
from pathlib import Path
import hashlib,json,os
paths=list(Path('fpga/rtl').glob('*.v'))
paths += [Path('fpga/sim/tb_'+name+'.v') for name in ('uart','cache','cache_timeout','line_arbiter','requant_pipe','ddr_bridge','boot_report','firmware')]
paths += [Path('third_party/picorv32/picorv32.v'),Path('build/r13_accelerator/firmware.hex'),Path('build/r13_accelerator/firmware_manifest.json'),Path('tools/run_sim.sh')]
(Path(os.environ['BF_SIM_EVIDENCE'])/'source_manifest.json').write_text(json.dumps({
 'scope':'ACTUALLY_COMPILED_RTL_PROTOCOL_TEST_INPUTS_NOT_COMPLETE_MODEL_OR_PHYSICAL_DDR',
 'sources':{str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(paths)}},indent=2)+'\n')
PY
echo 'RTL tests 8/8 PASS (behavioural backend; NOT physical DDR/board validation)'
