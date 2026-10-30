"""Frozen L08 DLL versus both L09 DLLs. Offline only; never builds or opens serial.

Default: prepare provenance without loading a DLL. --run executes the full suite.
Input snapshots use the existing post-op BFProgress callback. The model is checked
to ensure op 1 cannot overwrite its input before that callback.
"""
from pathlib import Path
import argparse
import ctypes as C
import hashlib
import json
import platform
import struct
import sys
import time
import traceback
import zlib

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
BASELINE = ROOT.parent / '20261029_dual_board_ux_perf_L08'
OUTPUT = ROOT / 'tests/l09/numerical.json'
FROZEN = {
    'ai_model/l06_native.dll': '94d32f47e17d8596e5f960b045925f78fca56accbbbf4ba93ca562e457170997',
    'ai_model/model.bfb': 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66',
    'ai_model/native_build.json': '43503af50fdf5d8cc216cb463224e8c2632fb8d0fa29c589a2e4322db19be12a',
    'tests/l08/numerical.json': '4ee7d84b06d27fe6df4549e9b9ffbcea65ff5072f29c963bf3becdf3ee7b9825',
    'ai_model/native_cnn.c': 'daaada47d3792af96a07cadce071c6845b77561b81fe43b6fc41970366f6d3fe',
    'extracted/fpga2/firmware/bface.h': '36a02bfa6dc747a95eb29e566dcbf9ebf8b1c4c6295c7264dfce7a995dec4b6d',
}
PROGRESS = C.CFUNCTYPE(None, C.c_uint32)
NATIVE_NAMES = ('l06_native.dll', 'l08_fused.dll')


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def sha(path):
    return digest(path.read_bytes())


def original_quantize(values):
    # Deliberately retain the original signed /255 rounding, not the L09 identity.
    a = np.asarray(values, dtype=np.int32) * 254 - 32385
    return np.where(a < 0, -((-a + 127) // 255), (a + 127) // 255).astype(np.int8)


def equal_bytes(actual, expected, label):
    if actual != expected:
        require(len(actual) == len(expected), f'{label}: lengths differ')
        i = next(i for i, (a, b) in enumerate(zip(actual, expected)) if a != b)
        raise AssertionError(f'{label}: first different byte {i}: {actual[i]} != {expected[i]}')


def input_files():
    files = {Path(__file__).resolve(), ROOT / 'l09/test_math.py'}
    for root in (ROOT, BASELINE):
        fw = root / 'extracted/fpga2/firmware'
        files.update(fw.glob('*.c'))
        files.update(fw.glob('*.h'))
        files.update(root / 'ai_model' / name for name in
                     ('model.bfb', 'native_build.json', 'native_cnn.c', 'native_entry.c', 'build_native.py'))
        files.update((root / 'ai_model').glob('wire_*.npy'))
    files.update(BASELINE / p for p in FROZEN)
    files.update(ROOT / 'ai_model' / p for p in
                 ('l06_native.dll', 'l08_fused.dll', 'native_fused_build.json'))
    files.update((BASELINE / 'extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors').glob('*.png'))
    files.update(p for p in (ROOT / 'tests/l09/math.json', ROOT / 'ai_model/build/build.json',
                             ROOT / 'ai_model/build/firmware.hex') if p.exists())
    return sorted(files, key=str)


def snapshot():
    return {str(p): sha(p) if p.is_file() else None for p in input_files()}


def verify_baseline():
    for name, expected in FROZEN.items():
        require(sha(BASELINE / name) == expected, f'Frozen L08 input changed: {name}')
    old = json.loads((BASELINE / 'tests/l08/numerical.json').read_text())
    require(old['passed'] and len(old['detector_cases']) == 312 and len(old['pipeline_cases']) == 12,
            'Frozen L08 numerical evidence incomplete')
    for name, expected in old['source_sha256'].items():
        require(sha(BASELINE / name) == expected, f'L08 recorded source/fixture mismatch: {name}')
    require(sha(ROOT / 'ai_model/model.bfb') == FROZEN['ai_model/model.bfb'], 'L09 model changed')
    return old


def verify_candidate():
    result = {}
    for fused, name, manifest in ((False, 'l06_native.dll', 'native_build.json'),
                                  (True, 'l08_fused.dll', 'native_fused_build.json')):
        meta = json.loads((ROOT / 'ai_model' / manifest).read_text())
        require(sha(ROOT / 'ai_model' / name) == meta['dll_sha256'], f'{name}: build hash mismatch')
        require(f'-DL08_FUSED_PREPROCESS={int(fused)}' in meta['command'], f'{name}: wrong macro')
        for source, expected in meta['sources'].items():
            p = (ROOT / source).resolve()
            require(sha(p) == expected, f'{name}: stale source {source}')
            require(str(p) in meta['command'], f'{name}: manifest points outside L09: {source}')
        require(sha(ROOT / 'ai_model/native_cnn.c') == FROZEN['ai_model/native_cnn.c'],
                'Native callback implementation changed; re-audit capture contract')
        require(sha(ROOT / 'extracted/fpga2/firmware/bface.h') == FROZEN['extracted/fpga2/firmware/bface.h'],
                'Model/result ABI changed')
        result[name] = {'dll_sha256': meta['dll_sha256'], 'manifest': str(ROOT / 'ai_model' / manifest),
                        'fused_preprocess': fused}
    return result


def model_layout(blob):
    result = {}
    for name, ptr, shape in (('detector', 16, (192, 192, 3)), ('identity', 20, (112, 112, 3))):
        offset = struct.unpack_from('<I', blob, ptr)[0]
        net = struct.unpack_from('<16I', blob, offset)
        require(net[0] == 0x3154454E and 0 < net[1] <= 256, f'{name}: invalid net')

        def tensor(index):
            require(index < net[2], f'{name}: tensor index')
            t = struct.unpack_from('<4Ii3I', blob, offset + net[9] + index * 32)
            length = t[1] * t[2] * t[3]
            require(t[0] + length <= net[8], f'{name}: tensor outside arena')
            return {'offset': t[0], 'shape': list(t[1:4]), 'bytes': length, 'scale_q24': t[4]}

        inp = tensor(net[3])
        require(tuple(inp['shape']) == shape, f'{name}: unexpected input shape')
        op = struct.unpack_from('<32I', blob, offset + net[10])
        out = tensor(op[3])
        require(op[0] == 1 and op[1] == net[3], f'{name}: first op is not input convolution')
        require(out['offset'] >= inp['offset'] + inp['bytes'] or
                inp['offset'] >= out['offset'] + out['bytes'], f'{name}: first op overwrites input')
        result[name] = {'bundle_offset': offset, 'nops': net[1], 'arena_bytes': net[8],
                        'input': inp, 'outputs': [tensor(i) for i in net[4:4 + net[7]]],
                        'capture_after_op': 1, 'first_op_output': out}
    require(result['identity']['outputs'][0]['bytes'] == 128, 'Expected raw int8 embedding[128]')
    return result


class Native:
    def __init__(self, path):
        self.lib = C.CDLL(str(path))
        for name in ('l06_letterbox', 'l08_detector_input', 'l08_detector_reference'):
            fn = getattr(self.lib, name)
            fn.argtypes = [C.c_void_p, C.c_void_p]
            fn.restype = None
        self.lib.bf_validate.argtypes = [C.c_void_p, C.c_uint32]
        self.lib.bf_validate.restype = C.c_int
        self.lib.bf_run_wire_verified.argtypes = [C.c_void_p] * 7 + [C.c_uint32]
        self.lib.bf_run_wire_verified.restype = C.c_int
        self.lib.bf_run_verified.argtypes = [C.c_void_p] * 6 + [C.c_uint32]
        self.lib.bf_run_verified.restype = C.c_int
        self.lib.bf_embedding_q15.argtypes = [C.c_void_p] * 3
        self.lib.bf_embedding_q15.restype = C.c_int

    def letterbox(self, wire):
        frame = np.empty((384, 384, 3), dtype=np.uint8)
        self.lib.l06_letterbox(wire.ctypes.data, frame.ctypes.data)
        return frame

    def detector(self, image, fused=False):
        # Different fill from the padding value catches skipped black rows.
        data = np.full(192 * 192 * 3 + 64, 0x5A, dtype=np.uint8)
        fn = self.lib.l08_detector_input if fused else self.lib.l08_detector_reference
        fn(image.ctypes.data, data.ctypes.data + 32)
        require(np.all(data[:32] == 0x5A) and np.all(data[-32:] == 0x5A), 'Detector output guard')
        return data[32:-32].tobytes()


def pipeline(lib, model, layout, frame, wire=None):
    arena_size = max(n['arena_bytes'] for n in layout.values())
    arena = C.create_string_buffer(arena_size + 64)
    crop = C.create_string_buffer(112 * 112 * 3 + 64)
    aa, ca = C.addressof(arena) + 32, C.addressof(crop) + 32
    for p, size in ((aa, arena_size), (ca, 112 * 112 * 3)):
        C.memset(p - 32, 0xA5, 32)
        C.memset(p + size, 0xA5, 32)
    words = (C.c_uint32 * 32)()
    captured, errors = {}, []
    state = {'network': 'detector', 'next_op': 1, 'callbacks': 0}

    def on_progress(op):
        if errors:
            return
        try:
            name = state['network']
            require(name in layout and op == state['next_op'], f'Unexpected callback {name}:{op}')
            net = layout[name]
            if op == 1:
                t = net['input']
                captured[name + '_input'] = C.string_at(aa + t['offset'], t['bytes'])
            if op == net['nops']:
                captured[name + '_outputs'] = [C.string_at(aa + t['offset'], t['bytes'])
                                                for t in net['outputs']]
                state['network'] = 'identity' if name == 'detector' else 'complete'
                state['next_op'] = 1
            else:
                state['next_op'] += 1
            state['callbacks'] += 1
        except Exception as exc:
            errors.append(f'{type(exc).__name__}: {exc}')

    callback = PROGRESS(on_progress)
    crc = zlib.crc32((wire if wire is not None else frame).tobytes())
    if wire is None:
        ret = lib.lib.bf_run_verified(model, frame.ctypes.data, aa, ca, words, callback, crc)
    else:
        ret = lib.lib.bf_run_wire_verified(model, wire.ctypes.data, frame.ctypes.data,
                                          aa, ca, words, callback, crc)
    require(not errors, f'Input capture failed: {errors}')
    require(ret == 0, f'Pipeline returned {ret}, words={list(words)}')
    require('detector_outputs' in captured, 'Detector did not finish')
    require(list(words)[1] in (1, 2, 3, 5), f'Unexpected pipeline state {words[1]}')
    identity_ran = words[1] in (1, 2)
    require(('identity_input' in captured) == identity_ran and
            ('identity_outputs' in captured) == identity_ran, 'Identity execution/capture mismatch')
    require(state['network'] == ('complete' if identity_ran else 'identity'), 'Partial network execution')
    crop_bytes = C.string_at(ca, 112 * 112 * 3)
    embedding = None
    if identity_ran:
        expected_input = original_quantize(np.frombuffer(crop_bytes, dtype=np.uint8)).tobytes()
        equal_bytes(captured['identity_input'], expected_input, 'Actual identity input vs original quantization')
        v = (C.c_int16 * 128)()
        require(lib.lib.bf_embedding_q15(C.addressof(model) + layout['identity']['bundle_offset'], aa, v) == 0,
                'Embedding normalization failed')
        embedding = list(v)
    for p, size in ((aa, arena_size), (ca, 112 * 112 * 3)):
        require(C.string_at(p - 32, 32) == b'\xa5' * 32 and
                C.string_at(p + size, 32) == b'\xa5' * 32, 'Pipeline arena/crop guard')
    return {'words': list(words), 'crop': crop_bytes, 'embedding_q15': embedding,
            'captured': captured, 'callback_count': state['callbacks']}


def compare_pipeline(actual, expected, label):
    require(actual['words'] == expected['words'], f'{label}: BFResult words differ: '
            f'{[(i, a, b) for i, (a, b) in enumerate(zip(actual["words"], expected["words"])) if a != b]}')
    equal_bytes(actual['crop'], expected['crop'], label + ' crop')
    require(actual['embedding_q15'] == expected['embedding_q15'], label + ' normalized embedding')
    require(actual['captured'].keys() == expected['captured'].keys(), label + ' capture keys')
    for name, value in expected['captured'].items():
        if isinstance(value, list):
            require(len(actual['captured'][name]) == len(value), label + ' output count')
            for i, data in enumerate(value):
                equal_bytes(actual['captured'][name][i], data, f'{label} {name}[{i}]')
        else:
            equal_bytes(actual['captured'][name], value, f'{label} {name}')


def pipeline_record(name, value):
    capture = value['captured']
    raw = capture.get('identity_outputs', [None])[0]
    return {'name': name, 'words': value['words'], 'compared_word_indices': list(range(32)),
            'crop_sha256': digest(value['crop']), 'embedding_q15': value['embedding_q15'],
            'raw_embedding_int8': np.frombuffer(raw, dtype=np.int8).tolist() if raw is not None else None,
            'raw_embedding_sha256': digest(raw) if raw is not None else None,
            'detector_input_sha256': digest(capture['detector_input']),
            'identity_input_sha256': digest(capture['identity_input']) if 'identity_input' in capture else None,
            'identity_input_bytes': len(capture.get('identity_input', b'')),
            'identity_input_original_quantization_equal': 'identity_input' in capture,
            'detector_output_sha256': [digest(x) for x in capture['detector_outputs']],
            'callback_count': value['callback_count'], 'equal_candidates': list(NATIVE_NAMES)}


def detector_cases(old, baseline, candidates, report):
    rng = np.random.default_rng(20261029)
    fixtures = sorted((BASELINE / 'ai_model').glob('wire_*.npy'))
    require(len(fixtures) == 12, 'Expected exactly 12 frozen wire fixtures')
    wires = []
    for p in fixtures:
        require(sha(p) == sha(ROOT / 'ai_model' / p.name), f'L09 fixture changed: {p.name}')
        w = np.ascontiguousarray(np.load(p, allow_pickle=False))
        require(w.shape == (90, 160, 3) and w.dtype == np.uint8, p.name + ' shape/dtype')
        wires.append((p.stem, w))
    golden = {case['name']: case['detector_sha256'] for case in old['detector_cases']}
    for i in range(312):
        if i < 300:
            wire = rng.integers(0, 256, (90, 160, 3), dtype=np.uint8)
            if i == 0:
                wire.fill(0)
            elif i == 1:
                wire.fill(255)
            elif i == 2:
                wire = ((np.indices(wire.shape).sum(axis=0) % 2) * 255).astype('uint8')
            elif i == 3:
                wire = np.broadcast_to(np.arange(160, dtype='uint8')[None, :, None], wire.shape).copy()
            elif i == 4:
                wire.fill(0)
                wire[0] = wire[-1] = 255
                wire[:, 0] = wire[:, -1] = 255
            name = f'synthetic_{i}'
        else:
            name, wire = wires[i - 300]
        frame = baseline.letterbox(wire)
        expected = baseline.detector(frame)
        require(digest(expected) == golden[name], name + ': frozen L08 digest mismatch')
        # Independent old arithmetic checks the DLL oracle, including uint8 rounding order.
        rgb = frame.astype(np.uint16)
        avg = (rgb[0::2, 0::2] + rgb[0::2, 1::2] + rgb[1::2, 0::2] + rgb[1::2, 1::2] + 2) // 4
        equal_bytes(expected, original_quantize(avg).tobytes(), name + ' old formula oracle')
        for label, candidate in candidates.items():
            candidate_frame = candidate.letterbox(wire)
            equal_bytes(candidate_frame.tobytes(), frame.tobytes(), name + ' ' + label + ' letterbox')
            equal_bytes(candidate.detector(candidate_frame), expected, name + ' ' + label + ' reference')
            equal_bytes(candidate.detector(wire, fused=True), expected, name + ' ' + label + ' fused')
        report['detector_cases'].append({'name': name, 'wire_pixels_sha256': digest(wire.tobytes()),
                                         'letterbox_sha256': digest(frame.tobytes()),
                                         'detector_sha256': digest(expected),
                                         'candidate_reference_and_fused_equal': list(candidates)})
        if (i + 1) % 50 == 0 or i == 311:
            print(f'PASS detector {i + 1}/312', flush=True)
    # Exercise every quantizer value and every legal four-pixel sum in compiled C.
    for kind, count in (('uint8_values', 256), ('four_pixel_sums', 1021)):
        frame = np.zeros((384, 384, 3), dtype=np.uint8)
        expected = np.full((192, 192, 3), -127, dtype=np.int8)
        for i in range(count):
            y, x = divmod(i, 192)
            total = i * 4 if kind == 'uint8_values' else i
            remaining = total
            for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1)):
                v = min(255, remaining)
                frame[y * 2 + dy, x * 2 + dx] = v
                remaining -= v
            expected[y, x] = original_quantize((total + 2) // 4)
        for label, lib in [('L08', baseline), *candidates.items()]:
            equal_bytes(lib.detector(frame), expected.tobytes(), kind + ' ' + label)
        report['compiled_math_cases'].append({'name': kind, 'cases': count,
                                               'frame_sha256': digest(frame.tobytes()),
                                               'expected_sha256': digest(expected.tobytes())})
    return wires


def full_pipelines(old, baseline, candidates, model, layout, wires, report):
    golden = {c['name']: c for c in old['pipeline_cases']}
    for name, wire in wires:
        frame = baseline.letterbox(wire)
        expected = pipeline(baseline, model, layout, frame, wire)
        previous = golden[name]
        require(expected['words'] == previous['words'] and expected['embedding_q15'] == previous['embedding'],
                name + ': frozen full-pipeline golden mismatch')
        require(digest(expected['crop']) == previous['crop_sha256'], name + ': frozen crop golden mismatch')
        equal_bytes(expected['captured']['detector_input'], baseline.detector(frame), name + ' actual detector input')
        for label, lib in candidates.items():
            compare_pipeline(pipeline(lib, model, layout, frame, wire), expected, name + ' ' + label)
        report['pipeline_cases'].append(pipeline_record(name, expected))
        print('PASS wire pipeline', name, flush=True)
    # Original square photos directly enter bf_run_verified; no wire/letterbox substitution.
    from PIL import Image
    paths = sorted((BASELINE / 'extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors').glob('*.png'))
    require(len(paths) == 6, 'Expected six original 384 diagnostic fixtures')
    for path in paths:
        with Image.open(path) as image:
            frame = np.ascontiguousarray(np.asarray(image.convert('RGB')))
        require(frame.shape == (384, 384, 3), path.name + ' diagnostic size')
        expected = pipeline(baseline, model, layout, frame)
        equal_bytes(expected['captured']['detector_input'], baseline.detector(frame), path.name + ' diagnostic input')
        for label, lib in candidates.items():
            compare_pipeline(pipeline(lib, model, layout, frame), expected, path.name + ' diagnostic ' + label)
        record = pipeline_record(path.stem, expected)
        record.update(fixture=str(path), fixture_sha256=sha(path), pixels_sha256=digest(frame.tobytes()),
                      entrypoint='bf_run_verified')
        report['diagnostic384_cases'].append(record)
        print('PASS diagnostic384', path.stem, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--run', action='store_true', help='Execute all tests after native DLLs are frozen')
    mode.add_argument('--prepare-only', action='store_true', help='Provenance only (default)')
    args = parser.parse_args()
    started = time.monotonic()
    report = {'status': 'RUNNING' if args.run else 'PREPARED_NOT_RUN', 'passed': False,
              'scope': 'OFFLINE_NATIVE_NUMERICAL_ONLY_NOT_RV32_SPEED_RTL_OR_BOARD',
              'baseline_root': str(BASELINE), 'candidate_root': str(ROOT),
              'python': sys.version, 'numpy': np.__version__, 'platform': platform.platform(),
              'rng_seed': 20261029, 'frozen_baseline_pins': FROZEN,
              'compared_result_words': list(range(32)), 'excluded_timing_word_indices': [],
              'word_policy': 'All 32 BFResult words; timing is stored separately in l08_profile, not BFResult',
              'capture_method': 'BFProgress after op 1; checked input/first-output disjointness; final output before normalization',
              'detector_cases': [], 'compiled_math_cases': [], 'pipeline_cases': [], 'diagnostic384_cases': [],
              'not_repeated': ['260 crop tests', '20x97 layer tests'], 'serial_opened': False,
              'dlls_built_by_this_script': False}
    before = None
    try:
        old = verify_baseline()
        before = snapshot()
        report['input_sha256_before'] = before
        if args.run:
            report['candidate_builds'] = verify_candidate()
            math_path = ROOT / 'tests/l09/math.json'
            math_report = json.loads(math_path.read_text())
            require(math_report['passed'] and math_report['status'] == 'PASS', 'Run test_math.py successfully first')
            require(math_report['source_sha256'][str(ROOT / 'l09/test_math.py')] == sha(ROOT / 'l09/test_math.py'),
                    'Math evidence is stale')
            blob = (BASELINE / 'ai_model/model.bfb').read_bytes()
            layout = model_layout(blob)
            report['model_layout'] = layout
            model = C.create_string_buffer(blob)
            baseline = Native(BASELINE / 'ai_model/l06_native.dll')
            candidates = {name: Native(ROOT / 'ai_model' / name) for name in NATIVE_NAMES}
            for label, lib in [('L08', baseline), *candidates.items()]:
                require(lib.lib.bf_validate(model, len(blob)) == 0, label + ': model validation failed')
            wires = detector_cases(old, baseline, candidates, report)
            full_pipelines(old, baseline, candidates, model, layout, wires, report)
            require(len(report['detector_cases']) == 312 and len(report['pipeline_cases']) == 12 and
                    len(report['diagnostic384_cases']) == 6, 'Incomplete suite')
            require(any(x['identity_input_bytes'] == 37632 for x in report['pipeline_cases']),
                    'No wire identity-input capture coverage')
            require(any(x['identity_input_bytes'] == 37632 for x in report['diagnostic384_cases']),
                    'No diagnostic identity-input capture coverage')
            report.update(status='PASS', passed=True)
        else:
            report['next_command'] = 'python -B l09/validate_numerical.py --run'
        after = snapshot()
        report['input_sha256_after'] = after
        require(before == after, 'Inputs changed during validation; rerun after sources/DLLs freeze')
        report['inputs_unchanged'] = True
    except Exception as exc:
        report.update(status='FAIL', passed=False, error=f'{type(exc).__name__}: {exc}',
                      traceback=traceback.format_exc())
        if before is not None:
            report['input_sha256_after'] = snapshot()
            report['inputs_unchanged'] = before == report['input_sha256_after']
    report['validation_wall_seconds_not_benchmark'] = time.monotonic() - started
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(report['status'], OUTPUT, flush=True)
    if report['status'] == 'FAIL':
        print(report['error'], file=sys.stderr, flush=True)
        return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
