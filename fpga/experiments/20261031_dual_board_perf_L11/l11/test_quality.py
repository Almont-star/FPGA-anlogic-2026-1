"""Compare the original quality gate, row reuse, and an independent NumPy oracle."""
from pathlib import Path
import ctypes as C
import hashlib
import json
import struct
import numpy as np

ROOT = Path(__file__).resolve().parents[1]


def main():
    ref_path = ROOT / 'candidates/profile_reference_native/l08_fused.dll'
    new_path = ROOT / 'ai_model/l08_fused.dll'
    functions = []
    for path in (ref_path, new_path):
        lib = C.CDLL(str(path))
        fn = lib.l11_quality_probe
        fn.argtypes = [C.c_void_p, C.c_void_p, C.c_uint32]
        fn.restype = C.c_uint32
        functions.append((lib, fn))
    model = bytearray((ROOT / 'ai_model/model.bfb').read_bytes()[:128])
    rng = np.random.default_rng(110031)
    cases = []
    yy, xx = np.indices((112, 112))
    for value in (0, 5, 6, 127, 249, 250, 255):
        cases.append(np.full((112, 112, 3), value, dtype=np.uint8))
    for plane in (xx * 255 // 111, yy * 255 // 111, ((xx + yy) & 1) * 255):
        cases.append(np.repeat(plane[:, :, None], 3, axis=2).astype(np.uint8))
    for y, x in ((0, 0), (0, 111), (111, 0), (111, 111), (56, 56)):
        image = np.zeros((112, 112, 3), dtype=np.uint8)
        image[y, x] = 255
        cases.append(image)
    cases.extend(rng.integers(0, 256, (112, 112, 3), dtype=np.uint8) for _ in range(128))
    comparisons = 0
    for index, image in enumerate(cases):
        rgb = image.astype(np.int64)
        gray = (77 * rgb[:, :, 0] + 150 * rgb[:, :, 1] + 29 * rgb[:, :, 2] + 128) >> 8
        padded = np.pad(gray, 1, mode='reflect')
        lap = padded[1:-1, :-2] + padded[1:-1, 2:] + padded[:-2, 1:-1] + padded[2:, 1:-1] - 4 * gray
        n = 112 * 112
        total = int(lap.sum())
        variance = (int((lap * lap).sum()) * n - total * total) // (n * n)
        assert abs(total) <= n * 1020 < 2**31
        dark = int((gray <= 5).sum())
        bright = int((gray >= 250).sum())
        for threshold in sorted({0, max(0, variance - 1), variance, variance + 1, 2**32 - 1}):
            for limit in (0, 31129, 32767):
                header = bytearray(model)
                struct.pack_into('<III', header, 14 * 4, threshold, limit, limit)
                buffer = C.create_string_buffer(bytes(header))
                for valid in (0, 7525, 7526, 7527, n, 2**32 - 1):
                    expected = (1 if valid * 5 < n * 3 else 0)
                    expected |= 2 if dark * 32767 > limit * n else 0
                    expected |= 4 if bright * 32767 > limit * n else 0
                    expected |= 8 if variance < threshold else 0
                    actual = [fn(image.ctypes.data, buffer, valid) for _, fn in functions]
                    assert actual == [expected, expected], (index, threshold, limit, valid, actual, expected)
                    comparisons += 1
    result = {'status': 'PASS', 'images': len(cases), 'comparisons': comparisons,
              'reference_dll_sha256': hashlib.sha256(ref_path.read_bytes()).hexdigest(),
              'candidate_dll_sha256': hashlib.sha256(new_path.read_bytes()).hexdigest(),
              'source_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'limits': {'max_abs_laplacian': 1020, 'sum_abs_bound': 12544 * 1020,
                         'max_Q15_product': 12544 * 32767},
              'board_access': False}
    (ROOT / 'tests/l11/quality.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
