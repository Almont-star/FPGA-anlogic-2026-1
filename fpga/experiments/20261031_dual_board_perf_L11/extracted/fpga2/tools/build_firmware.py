"""Build hardware-only RV32IM firmware. Does not run TD or access a board."""
from pathlib import Path
import argparse, struct, subprocess, tempfile

ROOT = Path(__file__).resolve().parents[1]

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--zig', required=True, type=Path, help='Local Zig 0.13 executable')
    a = ap.parse_args()
    zig = a.zig.resolve()
    version = subprocess.check_output([str(zig), 'version'], text=True).strip()
    if version != '0.13.0':
        ap.error('Use Zig 0.13.0 for this build profile; compiler changes need revalidation.')
    out = ROOT / 'build/core'
    out.mkdir(parents=True, exist_ok=True)
    common = [str(zig), 'cc', '-target', 'riscv32-freestanding',
              '-mcpu=baseline_rv32+m-a-c-d-f', '-mabi=ilp32', '-mno-relax']
    flags = ['-ffreestanding', '-fno-builtin', '-fno-strict-aliasing',
             '-ffunction-sections', '-fdata-sections', '-msmall-data-limit=0',
             '-Wall', '-Wextra', '-Werror', '-Wno-empty-body',
             '-Wno-misleading-indentation', '-Oz', '-Ifirmware']
    units = ['start', 'main', 'kernels', 'pipeline_fixed', 'runtime', 'accel']
    # Object files live only during compilation, not in the delivered core.
    with tempfile.TemporaryDirectory(prefix='compile_', dir=out) as tmp:
        work = Path(tmp).resolve()
        assert out.resolve() in work.parents
        objects = []
        for unit in units:
            obj = work / (unit + '.o')
            src = 'firmware/' + unit + ('.S' if unit == 'start' else '.c')
            options = [] if unit == 'start' else flags + (['-O2'] if unit in ('pipeline_fixed','accel') else [])
            subprocess.run(common + options + ['-c', src, '-o', str(obj)], cwd=ROOT, check=True)
            objects.append(str(obj))
        elf = work / 'firmware.elf'
        subprocess.run(common + ['-nostdlib', '-Wl,--gc-sections,-T,firmware/link.ld'] + objects + ['-o', str(elf)], cwd=ROOT, check=True)
        e = elf.read_bytes()
        if e[:7] != b'\x7fELF\x01\x01\x01':
            raise RuntimeError('Not a little-endian ELF32 file')
        h = struct.unpack_from('<16sHHIIIIIHHHHHH', e)
        if h[2] != 243 or h[4] != 0 or h[7] != 0:
            raise RuntimeError('Expected RV32IM soft-float, uncompressed ISA, entry 0')
        data = bytearray(24576)
        end = memory_end = 0
        for i in range(h[10]):
            typ, off, va, pa, fs, ms, fl, al = struct.unpack_from('<IIIIIIII', e, h[5] + i*h[9])
            if typ != 1 or not ms:
                continue
            if va + ms >= 16384 or fs > ms or off + fs > len(e):
                raise RuntimeError('Firmware/BSS exceeds 16KiB or invalid ELF segment')
            data[va:va+fs] = e[off:off+fs]
            end, memory_end = max(end, va+fs), max(memory_end, va+ms)
        (out/'firmware.hex').write_text(''.join('%08x\n' % v for v in struct.unpack('<6144I', data)), encoding='ascii', newline='\n')
    print('COMPILED ONLY: ABI3 RV32IM; binary=%d bytes; firmware+BSS=%d/16384; stack=8192' % (end, memory_end))
    print('Not a new bitstream, not a board test: ' + str(out))

if __name__ == '__main__':
    main()
