"""Offline UART recovery tests. These never open a Windows COM port."""
import importlib.util
import io
import json
import struct
import tempfile
import unittest
import zlib
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("model_flash_r1", ROOT / "host/model_flash.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def response(cmd, seq, body=b"ok", error=0, corrupt=False):
    head = struct.pack("<4sBBHI", b"BFP1", cmd | 128, error, seq, len(body))
    packet = head + body
    return packet + struct.pack("<I", zlib.crc32(packet) ^ int(corrupt))


class Transport:
    def __init__(self, mode="good"):
        self.mode = mode
        self.output = bytearray()
        self.requests = []

    def write(self, packet):
        _, cmd, _, seq, size = struct.unpack_from("<4sBBHI", packet)
        assert len(packet) == size + 16
        assert zlib.crc32(packet[:-4]) == struct.unpack_from("<I", packet, len(packet) - 4)[0]
        self.requests.append((cmd, seq))
        first = len(self.requests) == 1
        if self.mode == "os_error":
            raise OSError("disconnected")
        if self.mode == "drop" or (first and self.mode == "drop_first"):
            return
        if first and self.mode == "stale_first":
            seq -= 1
        if first and self.mode == "bad_length_first":
            self.output.extend(struct.pack("<4sBBHI", b"BFP1", cmd | 128, 0, seq, 1025))
            return
        self.output.extend(response(cmd, seq, error=int(self.mode == "rejected"),
                                    corrupt=first and self.mode == "corrupt_first"))

    def read(self, size):
        out = bytes(self.output[:size])
        del self.output[:len(out)]
        return out


class FakeClock:
    def __init__(self):
        self.value = 0

    def monotonic(self):
        self.value += 0.01
        return self.value

    def sleep(self, seconds):
        self.value += seconds


class Tests(unittest.TestCase):
    def setUp(self):
        self.clock = FakeClock()
        self.stack = []
        for name, value in (("monotonic", self.clock.monotonic), ("sleep", self.clock.sleep)):
            p = patch.object(m.time, name, value)
            p.start()
            self.addCleanup(p.stop)

    def test_readonly_timeout_retries_with_new_sequence(self):
        serial = Transport("drop_first")
        with redirect_stderr(io.StringIO()):
            self.assertEqual(m.Client(serial).transact(0x21), b"ok")
        self.assertEqual(serial.requests, [(0x21, 1), (0x21, 2)])

    def test_crc_stale_and_oversize_replies_never_become_results(self):
        for mode in ("corrupt_first", "stale_first", "bad_length_first"):
            with self.subTest(mode=mode), redirect_stderr(io.StringIO()):
                serial = Transport(mode)
                self.assertEqual(m.Client(serial).transact(0x20), b"ok")
                self.assertEqual(len(serial.requests), 2)

    def test_readonly_retries_are_bounded(self):
        serial = Transport("drop")
        with redirect_stderr(io.StringIO()), self.assertRaises(TimeoutError):
            m.Client(serial).transact(0x21)
        self.assertEqual(len(serial.requests), 3)

    def test_mutating_commands_are_never_replayed(self):
        for cmd in (0x22, 0x23, 0x24, 0x25):
            for mode in ("drop", "corrupt_first", "stale_first"):
                with self.subTest(cmd=cmd, mode=mode):
                    serial = Transport(mode)
                    with self.assertRaises((TimeoutError, m.ProtocolError)):
                        m.Client(serial).transact(cmd, timeout=1)
                    self.assertEqual(len(serial.requests), 1)

    def test_board_rejection_and_disconnect_are_not_retried(self):
        for mode, error in (("rejected", RuntimeError), ("os_error", OSError)):
            serial = Transport(mode)
            with self.assertRaises(error):
                m.Client(serial).transact(0x21)
            self.assertEqual(len(serial.requests), 1)

    def test_failed_backup_is_marked_partial_and_has_no_manifest(self):
        class Failure:
            def read_flash(self, address, size):
                if address == 2000:
                    raise TimeoutError("lost reply")
                return bytes(size)
        info = dict(jedec=0x20ba18, capacity=0x1000000,
                    partition_base=m.BASE, partition_span=m.SPAN,
                    model_offset=m.OFFSET, committed_header=0)
        with tempfile.TemporaryDirectory(dir=ROOT / "tests") as directory:
            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()), self.assertRaises(TimeoutError):
                m.backup(Failure(), directory, info)
            files = list(Path(directory).iterdir())
            self.assertEqual(len(files), 1)
            self.assertEqual(files[0].suffix, ".partial")
            self.assertEqual(files[0].stat().st_size, 2000)

    def test_pacing_preserves_packet_bytes(self):
        class Sink:
            def __init__(self):
                self.chunks = []
            def write(self, data):
                self.chunks.append(bytes(data))
        # Largest request used by the maintenance tool: 256 payload bytes
        # plus four-byte offset and 16 bytes of protocol framing.
        data = bytes(range(256)) + bytes(20)
        sink = Sink()
        m.PacedSerial(sink).write(data)
        self.assertEqual(b"".join(sink.chunks), data)
        self.assertEqual(len(sink.chunks[0]), 4)
        self.assertTrue(all(len(b) <= 8 for b in sink.chunks[1:]))
        self.assertLess(self.clock.value, 1)

    def test_busy_sender_fifo_model(self):
        # Deterministic scheduling model derived from main.c fault_notice
        # and bf_uart PTR=4. This is not a hardware or actual firmware sim.
        class BusyReceiver:
            def __init__(self, clock):
                self.clock = clock
                self.busy_until = clock.value + 0.004
                self.buffered = 0
                self.overrun = False
            def write(self, data):
                if self.clock.value < self.busy_until:
                    self.buffered += len(data)
                    self.overrun |= self.buffered > 16
                else:
                    self.buffered = 0
        request = bytes(24)
        old = BusyReceiver(self.clock)
        old.write(request)
        self.assertTrue(old.overrun)
        paced = BusyReceiver(self.clock)
        m.PacedSerial(paced).write(request)
        self.assertFalse(paced.overrun)


if __name__ == "__main__":
    unittest.main()
