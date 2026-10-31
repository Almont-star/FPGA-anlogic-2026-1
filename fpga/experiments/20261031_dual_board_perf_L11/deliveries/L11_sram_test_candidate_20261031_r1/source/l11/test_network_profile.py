"""Offline extension ABI, transport CRC and completed-record ownership tests."""
from pathlib import Path
import ctypes as C
import hashlib
import json
import struct
import sys
import unittest
import zlib

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'host'))
import network_performance as net
from model_flash import Client, ProtocolError


def sample(state=2):
    basic = [0x3146504C, 1, 80, 5, 123, state, 50000000, 7,
             10, 20, 1000, 30, 1000, 1, 1, 2100, 0, 4, 0, 0]
    metrics = [1, 2, 3, 900, 4, 880, 12345, 100, 20, 81,
               1, 2, 3, 900, 4, 880, 23456, 110, 30, 97]
    if state in (0, 3):
        basic[12] = basic[13] = basic[14] = 0
        basic[15] = 1100
        metrics[10:] = [0] * 10
    return struct.pack('<41I', *basic, *metrics, 1)


class MemorySerial:
    def __init__(self, corrupt=False):
        self.response = b''
        self.sent = []
        self.corrupt = corrupt

    def write(self, packet):
        magic, cmd, flags, seq, size = struct.unpack_from('<4sBBHI', packet)
        assert (magic, cmd, flags, size) == (b'BFP1', 0x0C, 0, 0)
        assert len(packet) == 16 and zlib.crc32(packet[:-4]) == struct.unpack_from('<I', packet, 12)[0]
        self.sent.append(packet)
        body = sample()
        head = struct.pack('<4sBBHI', b'BFP1', 0x8C, 0, seq, len(body))
        crc = zlib.crc32(head + body) ^ int(self.corrupt)
        self.response = head + body + struct.pack('<I', crc)

    def read(self, size):
        # Fragmented responses exercise the real Client exact-read path.
        take = min(size, 7)
        chunk, self.response = self.response[:take], self.response[take:]
        return chunk


class Tests(unittest.TestCase):
    def test_valid_and_early_return(self):
        for state in (0, 1, 2, 3):
            record = net.decode(sample(state))
            self.assertEqual(record['profile']['state'], state)
            self.assertEqual(bytes.fromhex(record['profile']['raw_hex']), sample(state)[:80])

    def test_reject_bad_contracts(self):
        raw = sample()
        bad = [raw[:-1], raw + b'\0', raw[:-4] + struct.pack('<I', 2)]
        for offset, value in ((0, 0), (24, 1), (72, 1), (116, 80), (156, 96), (80, 99999)):
            changed = bytearray(raw); struct.pack_into('<I', changed, offset, value); bad.append(changed)
        changed = bytearray(sample(0)); struct.pack_into('<I', changed, 120, 1); bad.append(changed)
        for payload in bad:
            with self.assertRaises(ValueError): net.decode(payload)

    def test_initial_empty(self):
        empty = bytes(160) + struct.pack('<I', 1)
        self.assertIsNone(net.decode(empty))
        wrong = bytearray(empty); struct.pack_into('<I', wrong, 80, 1)
        with self.assertRaises(ValueError): net.decode(wrong)

    def test_actual_client(self):
        serial = MemorySerial()
        self.assertIsNotNone(net.decode(Client(serial).transact(0x0C)))
        self.assertEqual(len(serial.sent), 1)
        with self.assertRaises(ProtocolError): Client(MemorySerial(True)).transact(0x0C)

    def test_native_completed_ownership(self):
        lib = C.CDLL(str(ROOT / 'ai_model/l08_fused.dll'))
        lib.l08_profile_begin.argtypes = [C.c_uint32]
        lib.l08_profile_finish.argtypes = [C.c_uint32, C.c_uint64, C.c_uint32]
        pending = (C.c_uint32 * 20).in_dll(lib, 'l08_pending')
        last = (C.c_uint32 * 20).in_dll(lib, 'l08_last')
        counters = (C.c_uint32 * 20).from_address(C.c_void_p.in_dll(lib, 'l11_pending').value)
        completed = (C.c_uint32 * 20).from_address(C.c_void_p.in_dll(lib, 'l11_last').value)
        lib.l08_profile_begin(123)
        original = struct.unpack('<41I', sample())
        for i in range(8, 15): pending[i] = original[i]
        for i in range(20): counters[i] = original[20 + i]
        lib.l08_profile_finish(2, 2100, 4)
        payload = bytes(last) + bytes(completed) + struct.pack('<I', 1)
        self.assertIsNotNone(net.decode(payload))
        lib.l08_profile_begin(124)
        counters[0] = 0xFFFFFFFF
        self.assertEqual(bytes(last) + bytes(completed) + struct.pack('<I', 1), payload)


if __name__ == '__main__':
    result = unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(Tests))
    report = {'status': 'PASS' if result.wasSuccessful() else 'FAIL', 'tests': result.testsRun,
              'failures': len(result.failures), 'errors': len(result.errors), 'serial_opened': False,
              'source_sha256': {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                                for p in (Path(__file__), ROOT / 'host/network_performance.py',
                                          ROOT / 'host/performance.py', ROOT / 'host/model_flash.py')},
              'candidate_dll_sha256': hashlib.sha256((ROOT / 'ai_model/l08_fused.dll').read_bytes()).hexdigest()}
    (ROOT / 'tests/l11/network_host.json').write_text(json.dumps(report, indent=2) + '\n')
    raise SystemExit(0 if result.wasSuccessful() else 1)
