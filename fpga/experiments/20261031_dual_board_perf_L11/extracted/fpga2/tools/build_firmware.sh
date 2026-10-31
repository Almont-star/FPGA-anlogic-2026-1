#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
TC="$ROOT/.tools/sysroot/usr"
export PATH="$TC/bin:$PATH"
export GCC_EXEC_PREFIX="$TC/lib/gcc/"
CC="$TC/bin/riscv64-unknown-elf-gcc"
OUT="${BF_FW_OUT:-build/r13_accelerator}"
export BF_FW_OUT="$OUT"
export BF_CC_VERSION="$("$CC" --version | head -n 1)"
mkdir -p "$OUT/obj"
mkdir -p .tools/crossbin
for name in as ld ar nm ranlib; do ln -sf "$TC/bin/riscv64-unknown-elf-$name" ".tools/crossbin/$name"; done
COMMON=(-B"$ROOT/.tools/crossbin/" -march=rv32im -mabi=ilp32 -ffreestanding -fno-builtin -fno-strict-aliasing -msmall-data-limit=0 -mno-relax -Wall -Wextra -Werror -Ifirmware)
# Optimize the MAC hotspot for speed, retain small cold protocol/geometry code.
for unit in main kernels pipeline runtime accel; do
 opt=-Os; if [[ "$unit" == kernels ]]; then opt=-O2; fi
 "$CC" "${COMMON[@]}" "$opt" -fstack-usage -c "firmware/$unit.c" -o "$OUT/obj/$unit.o"
done
"$CC" "${COMMON[@]}" -c firmware/start.S -o $OUT/obj/start.o
"$CC" "${COMMON[@]}" -nostdlib -Wl,--no-relax,-T,firmware/link.ld,-Map,$OUT/firmware.map \
 $OUT/obj/start.o $OUT/obj/main.o $OUT/obj/kernels.o $OUT/obj/pipeline.o $OUT/obj/runtime.o $OUT/obj/accel.o -lgcc -o $OUT/firmware.elf
"$TC/bin/riscv64-unknown-elf-objcopy" -O binary $OUT/firmware.elf $OUT/firmware.bin
"$TC/bin/riscv64-unknown-elf-size" $OUT/firmware.elf
python3 - <<'PY'
from pathlib import Path
import hashlib,json,struct,os
out=Path(os.environ["BF_FW_OUT"])
p=Path(out/'firmware.bin');b=p.read_bytes()
if len(b)>=24576:raise ValueError('32KiB BRAM requires firmware+BSS below 24KiB; see linker assertion')
b+=b'\0'*(32768-len(b))
Path(out/'firmware.hex').write_text(''.join('%08x\n'%x for x in struct.unpack('<%dI'%(len(b)//4),b)))
Path(out/'firmware_manifest.json').write_text(json.dumps({'abi':2,'elf_machine':'RISC-V RV32IM','bin_bytes':len(p.read_bytes()),'bin_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),
 'hex_sha256':hashlib.sha256(Path(out/'firmware.hex').read_bytes()).hexdigest(),
 'sources':{str(f):hashlib.sha256(f.read_bytes()).hexdigest() for f in sorted(Path('firmware').iterdir()) if f.is_file()},
 'bram_bytes':32768,'stack_reserved_bytes':8192,
 'compiler':os.environ['BF_CC_VERSION']+'; -march=rv32im -mabi=ilp32 kernels:-O2 others:-Os -mno-relax -nostdlib',
 'status':'HARDWARE_CNN_COMPILED_NOT_TD_OR_BOARD_VALIDATED'},indent=2)+'\n')
PY
