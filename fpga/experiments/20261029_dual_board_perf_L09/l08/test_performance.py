"""Offline LPF1/host regression. Does not open a serial port."""
from pathlib import Path
import importlib.util
import json
import struct
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'host'))
import performance as perf


def packet(**changes):
    words = [0x3146504c, 1, 80, 1, 42, 1, 50000000, 7,
             10, 20, 30, 40, 50, 60, 70, 300, 0, 8, 0, 0]
    for index, value in changes.items():
        words[int(index)] = value
    return struct.pack('<20I', *words)


class PerformanceTests(unittest.TestCase):
    def test_startup_and_roundtrip(self):
        self.assertIsNone(perf.decode(bytes(80)))
        record = perf.decode(packet())
        self.assertEqual(record['raw_hex'], packet().hex())
        self.assertEqual(record['cycles']['ai_total'], 300)
        self.assertEqual((record['generation'], record['frame_id']), (7, 42))

    def test_reject_invalid_records(self):
        invalid = [bytes(79), bytes(81), packet(**{'0': 0}), packet(**{'1': 2}),
                   packet(**{'2': 79}), packet(**{'3': 0}), packet(**{'3': 9}),
                   packet(**{'3': 3}), packet(**{'5': 7}), packet(**{'6': 1}),
                   packet(**{'18': 1}), packet(**{'19': 1}), packet(**{'15': 1})]
        for raw in invalid:
            with self.subTest(raw=raw.hex()), self.assertRaises(ValueError):
                perf.decode(raw)

    def test_fault_fused_and_64_bit_total(self):
        record = perf.decode(packet(**{'3': 7, '5': 6, '16': 1}))
        self.assertTrue(record['fault'] and record['fused'])
        self.assertEqual(record['cycles']['ai_total'], 2**32 + 300)

    def test_summary_and_percentile(self):
        self.assertAlmostEqual(perf.percentile(list(range(1, 31))), 28.55)
        records = [perf.decode(packet(**{'4': i, '7': i, '15': 300 + i})) for i in range(30)]
        report = perf.summary(records)
        self.assertEqual(report['samples'], 30)
        self.assertEqual(report['fault_samples'], 0)
        self.assertAlmostEqual(report['timings_ms']['ai_total']['median'], 314.5 / 50000)
        with self.assertRaises(ValueError):
            perf.summary([])
        with self.assertRaises(ValueError):
            perf.summary(records + [perf.decode(packet(**{'3': 5}))])

    def test_duplicate_and_zero_loading(self):
        with tempfile.TemporaryDirectory(dir=ROOT / 'tests/l08') as temp:
            path = Path(temp) / 'raw.jsonl'
            raw = json.dumps({'raw_hex': packet().hex()}) + '\n'
            path.write_text(json.dumps({'raw_hex': bytes(80).hex()}) + '\n' + raw)
            self.assertEqual(len(perf.load(path)), 1)
            path.write_text(raw + raw)
            with self.assertRaises(ValueError):
                perf.load(path)

    def test_real_rv32_gpio_profile(self):
        path = ROOT / 'tests/production_joint_L08_reference_r2/result.json.profile.bin'
        record = perf.decode(path.read_bytes())
        self.assertFalse(record['fused'])
        self.assertFalse(record['fault'])
        self.assertTrue(all(record['cycles'][stage] for stage in perf.STAGES))

    def test_query_is_read_only(self):
        import ast
        tree = ast.parse((ROOT / 'host/performance.py').read_text())
        calls = [node for node in ast.walk(tree) if isinstance(node, ast.Call)
                 and isinstance(node.func, ast.Attribute) and node.func.attr == 'transact']
        self.assertEqual(len(calls), 2)
        for call in calls:
            self.assertEqual(len(call.args), 1)
            self.assertEqual(ast.literal_eval(call.args[0]), 0x0b)


if __name__ == '__main__':
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(PerformanceTests)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    report = {'status': 'PASS' if result.wasSuccessful() else 'FAIL', 'tests': result.testsRun,
              'failures': len(result.failures), 'errors': len(result.errors), 'serial_opened': False,
              'source_sha256': {str(p.relative_to(ROOT)): __import__('hashlib').sha256(p.read_bytes()).hexdigest()
                                for p in [Path(__file__), ROOT / 'host/performance.py', ROOT / 'host/model_flash.py']}}
    (ROOT / 'tests/l08/host_performance.json').write_text(json.dumps(report, indent=2))
    raise SystemExit(not result.wasSuccessful())
