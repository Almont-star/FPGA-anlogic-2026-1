"""Independent L06 result-wire oracle; no board access.

The video receiver and firmware must agree with these bytes. This module does
not decide identity from an image and must never replace the CNN pipeline.
"""
from dataclasses import dataclass
import json
from pathlib import Path
import struct

NAMES = {1: 'ai_test', 2: 'wangyao', 3: 'zhoujinhao'}
STATES = ('no_face', 'registered', 'unknown', 'quality', 'model_error', 'link_error', 'inference_error')

def crc16(data):
    c = 0xffff
    for b in data:
        c ^= b << 8
        for _ in range(8):
            c = ((c << 1) ^ (0x1021 if c & 0x8000 else 0)) & 0xffff
    return c

@dataclass(frozen=True)
class Result:
    state: int
    identity: int = 0
    warning: int = 0
    frame_id: int = 0
    x: int = 0
    y: int = 0
    width: int = 0
    height: int = 0
    detection: int = 0
    score: int = 0
    margin: int = 0
    inference_ms: int = 0
    pixel_crc: int = 0
    generation: int = 1

    def validate(self):
        if not 0 <= self.state <= 6: raise ValueError('state')
        if self.generation != 1: raise ValueError('model generation')
        if self.state == 1:
            if self.identity not in NAMES: raise ValueError('identity')
            if self.warning != int(self.identity in (2, 3)): raise ValueError('identity warning')
        elif self.identity != 0 or self.warning != int(self.state == 2):
            raise ValueError('non-identity state fields')
        if self.state in (1, 2):
            if not (0 <= self.x < 1280 and 0 <= self.y < 720 and
                    0 < self.width <= 1280-self.x and 0 < self.height <= 720-self.y):
                raise ValueError('bbox')
        elif any((self.x, self.y, self.width, self.height)):
            raise ValueError('status must have no bbox')
        if not 0 <= self.detection <= 32767 or not 0 <= self.margin <= 65534:
            raise ValueError('unsigned Q15')
        if not -32768 <= self.score <= 32767: raise ValueError('signed Q15')
        if not 0 <= self.inference_ms <= 0xffffffff: raise ValueError('inference time')
        if not 0 <= self.frame_id <= 0xffffffff or not 0 <= self.pixel_crc <= 0xffffffff:
            raise ValueError('frame binding')
        return self

    def encode(self):
        self.validate()
        b = bytearray(40)
        b[:8] = bytes((0xd3, 0xa4, 4, 40, self.state, self.identity, self.warning, 1))
        struct.pack_into('<I5Hh2HIIH', b, 8, self.frame_id, self.x, self.y,
                         self.width, self.height, self.detection, self.score,
                         self.margin, 0, self.inference_ms, self.pixel_crc, self.generation)
        struct.pack_into('>H', b, 38, crc16(b[2:38]))
        return bytes(b)

    @classmethod
    def decode(cls, b, expected_frame=None, expected_crc=None):
        if len(b) != 40 or b[:4] != b'\xd3\xa4\x04\x28': raise ValueError('version/length/magic')
        if b[7] != 1 or b[26:28] != b'\0\0': raise ValueError('flags/reserved')
        if struct.unpack_from('>H', b, 38)[0] != crc16(b[2:38]): raise ValueError('CRC16')
        fields = struct.unpack_from('<I5Hh2HIIH', b, 8)
        frame, x, y, width, height, detection, score, margin, reserved, ms, crc, generation = fields
        r = cls(b[4], b[5], b[6], frame, x, y, width, height,
                detection, score, margin, ms, crc, generation).validate()
        if expected_frame is not None and r.frame_id != expected_frame: raise ValueError('late/different frame')
        if expected_crc is not None and r.pixel_crc != expected_crc: raise ValueError('different snapshot')
        return r


@dataclass(frozen=True)
class FaultNotice:
    """Unsolicited model/accelerator fault; never acknowledges a snapshot."""
    state: int

    def encode(self):
        if self.state not in (4, 6): raise ValueError('fault state')
        b = bytearray(Result(self.state).encode())
        b[7] = 0x80
        struct.pack_into('>H', b, 38, crc16(b[2:38]))
        return bytes(b)

    @classmethod
    def decode(cls, b):
        if len(b) != 40 or b[:4] != b'\xd3\xa4\x04\x28' or b[7] != 0x80:
            raise ValueError('fault version/flags')
        notice = cls(b[4])
        # Exact canonical match checks every reserved, binding and payload byte,
        # including CRC, so a fault cannot masquerade as an image response.
        if bytes(b) != notice.encode(): raise ValueError('fault fields/CRC')
        return notice


def golden_vectors():
    common = dict(frame_id=0x12345678, pixel_crc=0x89abcdef, inference_ms=2345)
    cases = {name: Result(i, **common) for i, name in enumerate(STATES) if i not in (1, 2)}
    for identity, name in NAMES.items():
        cases[name] = Result(1, identity, int(identity != 1), x=320, y=80, width=384,
                             height=512, detection=29491, score=24576, margin=4096, **common)
    cases['high_margin'] = Result(1, 1, 0, x=0, y=0, width=1280, height=720, detection=32767, score=32767, margin=65534, **common)
    cases['unknown'] = Result(2, warning=1, x=1272, y=712, width=8, height=8,
                              detection=28000, score=-1234, margin=10, **common)
    return {k: {'result': vars(v), 'hex': v.encode().hex()} for k, v in cases.items()}

if __name__ == '__main__':
    dest = Path(__file__).resolve().parents[1] / 'tests/result_v4_vectors.json'
    dest.write_text(json.dumps(golden_vectors(), indent=2)+'\n', encoding='utf8')
    print(f'Wrote {dest}')


