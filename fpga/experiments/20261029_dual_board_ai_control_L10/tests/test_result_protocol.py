import importlib.util
from pathlib import Path
import struct
import sys
import unittest
r = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('result_protocol', r/'host/result_protocol.py')
p = importlib.util.module_from_spec(spec); sys.modules[spec.name] = p; spec.loader.exec_module(p)

class ResultTests(unittest.TestCase):
    def test_ccitt(self):
        self.assertEqual(p.crc16(b'123456789'), 0x29b1)
    def test_all_states_roundtrip(self):
        for vector in p.golden_vectors().values():
            b = bytes.fromhex(vector['hex'])
            self.assertEqual(len(b), 40)
            self.assertEqual(p.Result.decode(b).encode(), b)
    def test_every_bit_corruption_rejected(self):
        for vector in p.golden_vectors().values():
            b = bytes.fromhex(vector['hex'])
            for bit in range(320):
                damaged = bytearray(b); damaged[bit//8] ^= 1 << (bit%8)
                with self.assertRaises(ValueError): p.Result.decode(damaged)
    def test_frame_binding(self):
        b = bytes.fromhex(p.golden_vectors()['ai_test']['hex'])
        p.Result.decode(b, 0x12345678, 0x89abcdef)
        with self.assertRaises(ValueError): p.Result.decode(b, 0x12345679, 0x89abcdef)
        with self.assertRaises(ValueError): p.Result.decode(b, 0x12345678, 0x89abcdee)
    def test_state_semantics_even_with_good_crc(self):
        good = bytes.fromhex(p.golden_vectors()['ai_test']['hex'])
        for at, value in [(4,7), (5,0), (5,3), (6,1), (7,0), (26,1), (36,2)]:
            b = bytearray(good); b[at] = value
            struct.pack_into('>H', b, 38, p.crc16(b[2:38]))
            with self.assertRaises(ValueError): p.Result.decode(b)
    def test_bbox_edges(self):
        p.Result(2, warning=1, x=1279, y=719, width=1, height=1).encode()
        for kwargs in [dict(x=1280), dict(y=720), dict(width=0), dict(height=0), dict(x=1279,width=2)]:
            args = dict(warning=1, width=1, height=1); args.update(kwargs)
            with self.assertRaises(ValueError): p.Result(2, **args).encode()
    def test_unsolicited_fault_is_not_image_result(self):
        for state in (4, 6):
            b = p.FaultNotice(state).encode()
            self.assertEqual(p.FaultNotice.decode(b).state, state)
            with self.assertRaises(ValueError): p.Result.decode(b)
            for bit in range(320):
                damaged = bytearray(b); damaged[bit//8] ^= 1 << (bit%8)
                with self.assertRaises(ValueError): p.FaultNotice.decode(damaged)
            for at in (5, 6, 8, 12, 20, 22, 24, 26, 28, 32, 36):
                damaged = bytearray(b); damaged[at] ^= 1
                struct.pack_into('>H', damaged, 38, p.crc16(damaged[2:38]))
                with self.assertRaises(ValueError): p.FaultNotice.decode(damaged)
        for state in (0, 1, 2, 3, 5):
            with self.assertRaises(ValueError): p.FaultNotice(state).encode()
    def test_margin_range(self):
        p.Result(1, 1, x=0, y=0, width=1, height=1, margin=65534).encode()
        with self.assertRaises(ValueError):
            p.Result(1, 1, x=0, y=0, width=1, height=1, margin=65535).encode()

    def test_old_version_rejected(self):
        with self.assertRaises(ValueError): p.Result.decode(bytes.fromhex('d3a203')+bytes(37))

if __name__ == '__main__': unittest.main()
