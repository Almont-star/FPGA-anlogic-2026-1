"""Exhaustive integer identities against the frozen L08 formulas; no native build."""
from pathlib import Path
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
BASELINE = ROOT.parent / '20261029_dual_board_ux_perf_L08'
OUTPUT = ROOT / 'tests/l09/math.json'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def original_quantize(value):
    a = value * 254 - 32385
    return -((-a + 127) // 255) if a < 0 else (a + 127) // 255


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def main():
    report = {
        'status': 'RUNNING', 'passed': False,
        'scope': 'EXACT_INTEGER_IDENTITIES_NOT_COMPILED_C_OR_BOARD_PROOF',
        'reference_formula': 'a=v*254-32385; a<0 ? -((-a+127)/255) : (a+127)/255',
        'candidate_identity': 'v-127-(v>>7), only for 0<=v<=255',
        'baseline_root': str(BASELINE),
        'source_sha256': {str(Path(__file__).resolve()): sha(Path(__file__))},
        'baseline_source_sha256': {},
        'candidate_source_sha256': {},
        'checks': [],
    }
    try:
        old = BASELINE / 'extracted/fpga2/firmware/l08_preprocess.c'
        check(sha(old) == '56a166ba38b5530bd95e29be970bf3b9d8e3f9fd8788d5a4ff039a58e043583b',
              'Frozen L08 formula source changed')
        for folder, key in [(BASELINE, 'baseline_source_sha256'),
                            (ROOT, 'candidate_source_sha256')]:
            for name in ('l08_preprocess.c', 'l06_image.c', 'pipeline.c'):
                p = folder / 'extracted/fpga2/firmware' / name
                report[key][str(p)] = sha(p)
        values = [original_quantize(v) for v in range(256)]
        for v in range(256):
            check(values[v] == v - 127 - (v >> 7), f'quantize({v})')
        check(values[0] == -127 and values[127:129] == [0, 0] and values[255] == 127,
              'Quantization endpoints / central plateau')
        report['checks'].append({'name': 'quantize_all_uint8', 'cases': 256,
                                 'signed_output_sha256': hashlib.sha256(bytes(v & 255 for v in values)).hexdigest()})
        for total in range(1021):
            avg = (total + 2) // 4
            check(original_quantize(avg) == avg - 127 - (avg >> 7),
                  f'rounded four-pixel sum {total}')
        report['checks'].append({'name': 'rounded_2x2_all_sums', 'cases': 1021,
                                 'sum_range': [0, 1020], 'average_range': [0, 255]})
        for length, source_size in ((384, 160), (216, 90)):
            raw = -75
            coords = []
            for t in range(length):
                expected = max(0, min((source_size - 1) * 256,
                                      ((2 * t + 1) * source_size * 128) // length - 128))
                actual = max(0, min((source_size - 1) * 256, raw))
                check(actual == expected, f'coordinate {length}:{t}')
                coords.append(actual)
                raw += (107, 106, 107)[t % 3]
            report['checks'].append({'name': f'coordinate_recurrence_{length}', 'cases': length,
                                     'purpose': 'Prospective identity; final L09 retains original coordinates',
                                     'raw_initial': -75, 'raw_increments': [107, 106, 107],
                                     'first_four': coords[:4], 'last_four': coords[-4:]})
        active = set(range(42, 150))
        check(all((2 * y >= 84 and 2 * y + 1 < 300) == (y in active)
                  for y in range(192)), 'Letterbox / downsample row boundaries')
        check(42 * 192 * 3 * 2 == 48384 and 108 * 192 * 3 == 62208,
              'Padding/active output coverage')
        report['checks'].append({'name': 'padding_partition', 'cases': 192,
                                 'padding_rows': [[0, 42], [150, 192]],
                                 'active_rows_half_open': [42, 150], 'padding_int8': -127,
                                 'padding_bytes': 48384, 'active_bytes': 62208})
        report.update(status='PASS', passed=True,
                      exhaustive_quantize_cases=256, exhaustive_sum_cases=1021,
                      coordinate_cases=600, padding_row_cases=192)
    except Exception as exc:
        report.update(status='FAIL', error=f'{type(exc).__name__}: {exc}')
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(report['status'], 'math:', OUTPUT, flush=True)
    if not report['passed']:
        print(report['error'], file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
