"""Offline host acceptance regression. All serial devices and run files are fake.

Only tests/l09/host_performance.json is written. PASS is a host-test result,
not evidence of board sampling or software performance qualification.
"""
from contextlib import redirect_stdout, redirect_stderr
from pathlib import Path
from unittest import mock
import ast
import csv
import hashlib
import io
import json
import struct
import sys
import unittest
import zlib

ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / 'host'))
import performance as perf
from model_flash import ProtocolError


def packet(generation=1, frame=100, state=2, stage=1000, total=2000,
           fused=False, **changes):
    words = [0x3146504c, 1, 80, 1 | (2 if state >= 4 else 0) | (4 if fused else 0),
             frame, state, 50000000, generation, 10, stage, 20, 30, 40, 5, 5,
             total & 0xffffffff, total >> 32, 8, 0, 0]
    for index, value in changes.items():
        words[int(index)] = value
    return struct.pack('<20I', *words)


class FakeSerial:
    """Exercise the real Client/PacedSerial with fragmented BFP1 responses."""
    def __init__(self, replies, corrupt=None):
        self.replies = iter(replies)
        self.corrupt = corrupt
        self.input = bytearray()
        self.output = bytearray()
        self.requests = []
        self.closed = False

    def write(self, data):
        self.input.extend(data)
        if len(self.input) < 12:
            return
        magic, cmd, flags, seq, size = struct.unpack('<4sBBHI', self.input[:12])
        if len(self.input) < 16 + size:
            return
        request = bytes(self.input[:16 + size])
        del self.input[:16 + size]
        if magic != b'BFP1' or cmd != 0x0b or flags or size:
            raise AssertionError('Only empty-payload 0x0B is permitted')
        if zlib.crc32(request[:-4]) != struct.unpack('<I', request[-4:])[0]:
            raise AssertionError('Bad outgoing CRC')
        self.requests.append(request)
        body = next(self.replies)
        head = struct.pack('<4sBBHI', b'BFP1', cmd | 128, 0,
                           seq + (self.corrupt == 'sequence'), len(body))
        crc = zlib.crc32(head + body) ^ (self.corrupt == 'crc')
        self.output.extend(head + body + struct.pack('<I', crc))

    def read(self, size):
        count = min(size, 7, len(self.output))
        data = bytes(self.output[:count])
        del self.output[:count]
        return data

    def close(self):
        self.closed = True


class RunFiles:
    """Virtual files, so fixture CSV/JSONL/bin writes never leave the test process."""
    def __init__(self):
        self.files = {}
        self.paths = []
        for index, phase in enumerate(perf.PHASES):
            path = ROOT / 'tests/l09' / ('host_performance_' + phase + '.json')
            self.paths.append(path.resolve())
            candidate = phase == 'candidate'
            name = 'run_' + phase
            manifest = {
                'schema': 'l09.performance.run.v1', 'run_id': name, 'phase': phase,
                'software_type': 'software_candidate' if candidate else 'reference',
                'software_label': 'fused_rows' if candidate else 'original',
                'optimized_stage': 'det_preprocess', 'warmup': 5,
                'scenario': {'name': 'unknown_fixed', 'identity': 'unknown',
                             'expected_state': 2, 'fixture_sha256': perf.sha256(b'fixture')},
                'environment': {key: 'same_' + key for key in perf.ENV_FIELDS},
                'started_at': f'2026-10-29T{12 + index:02d}:00:00+08:00',
                'ended_at': f'2026-10-29T{12 + index:02d}:10:00+08:00',
                'run_events': dict.fromkeys(('resets', 'scene_changes', 'link_errors', 'retries'), 0),
                'artifacts': {},
            }
            data = {'model': b'model', 'firmware': b'optimized' if candidate else b'original',
                    'ai_bit': b'candidate_bit' if candidate else b'baseline_bit',
                    'video_bit': b'video_bit'}
            for kind, blob in data.items():
                target = path.with_name('host_performance_' + kind + '_' + phase + ('.hex' if kind == 'firmware' else '.json'))
                self.files[target.resolve()] = blob
                manifest['artifacts'][kind] = {'path': target.name, 'sha256': perf.sha256(blob)}
            stage = 700 if candidate else (1000 if index == 0 else 1020)
            total = 1700 if candidate else (2000 if index == 0 else 2020)
            upd = 1750 if candidate else (2050 if index == 0 else 2070)
            observations = [dict(raw_hex=packet(generation=i + 1, frame=100 + i * 7,
                                                stage=stage, total=total, fused=candidate).hex(),
                                 run_id=name, scenario='unknown_fixed', identity='unknown',
                                 sample_role='warmup' if i < 5 else 'sample') for i in range(35)]
            raw = ('\n'.join(json.dumps(row) for row in observations) + '\n').encode()
            buffer = io.StringIO()
            writer = csv.DictWriter(buffer, fieldnames=(*perf.VIDEO_FIELDS, 'run_id'))
            writer.writeheader()
            for i in range(5, 35):
                writer.writerow(dict(frame_id=100 + i * 7, capture_cycles=10, tx_cycles=20,
                                     wait_cycles=upd - 30, interval_cycles=upd, flags=3, run_id=name))
            for kind, blob in (('raw', raw), ('video_csv', buffer.getvalue().encode())):
                target = path.with_name('host_performance_' + phase + '_' + kind + '.json')
                self.files[target.resolve()] = blob
                manifest['artifacts'][kind] = {'path': target.name, 'sha256': perf.sha256(blob)}
            build_dir = path.parent / ('host_performance_build_' + phase)
            compiler_path = build_dir / 'inputs/build/core/build.json'
            frozen_hex = build_dir / 'inputs/build/core/firmware.hex'
            compiler = {'fused_preprocess': candidate, 'firmware_hex_sha256': perf.sha256(data['firmware'])}
            compiler_blob = json.dumps(compiler).encode()
            self.files[compiler_path.resolve()] = compiler_blob
            self.files[frozen_hex.resolve()] = data['firmware']
            inputs = {'sources': {'build/core/build.json': perf.sha256(compiler_blob),
                                  'build/core/firmware.hex': perf.sha256(data['firmware'])},
                      'cnn_capacity': {'model_sha256': perf.sha256(data['model'])}}
            sta = {'passed': True, 'bit_sha256': perf.sha256(data['ai_bit']),
                   'bit': str((path.parent / manifest['artifacts']['ai_bit']['path']).resolve())}
            sealed = {'schema': 'l09.performance.build.v1', 'software_type': manifest['software_type'],
                      'software_label': manifest['software_label'],
                      'artifacts': {key: dict(manifest['artifacts'][key]) for key in perf.BUILD_ARTIFACTS}}
            for kind, target, blob in (('firmware_build', compiler_path, compiler_blob),
                                       ('input_manifest', build_dir / 'input_manifest.json', json.dumps(inputs).encode()),
                                       ('sta_signoff', build_dir / 'sta_signoff.json', json.dumps(sta).encode())):
                self.files[target.resolve()] = blob
                sealed['artifacts'][kind] = {'path': str(target.resolve()), 'sha256': perf.sha256(blob)}
            sealed_path = path.with_name('host_performance_sealed_' + phase + '.json')
            sealed_blob = json.dumps(sealed).encode()
            self.files[sealed_path.resolve()] = sealed_blob
            manifest['artifacts']['build_manifest'] = {'path': sealed_path.name, 'sha256': perf.sha256(sealed_blob)}
            self.files[path.resolve()] = json.dumps(manifest).encode()

    def read(self, path):
        try:
            return self.files[Path(path).resolve()]
        except KeyError:
            raise FileNotFoundError(str(path)) from None

    def manifest(self, index):
        return json.loads(self.files[self.paths[index]])

    def update(self, index, edit):
        manifest = self.manifest(index)
        edit(manifest)
        self.files[self.paths[index]] = json.dumps(manifest).encode()

    def replace(self, index, kind, blob):
        manifest = self.manifest(index)
        path = self.paths[index].parent / manifest['artifacts'][kind]['path']
        self.files[path.resolve()] = blob
        manifest['artifacts'][kind]['sha256'] = perf.sha256(blob)
        self.files[self.paths[index]] = json.dumps(manifest).encode()

    def raw(self, index, edit):
        spec = self.manifest(index)['artifacts']['raw']
        rows = [json.loads(line) for line in self.read(self.paths[index].parent / spec['path']).splitlines()]
        edit(rows)
        self.replace(index, 'raw', ('\n'.join(json.dumps(row) for row in rows) + '\n').encode())

    def video(self, index, edit):
        spec = self.manifest(index)['artifacts']['video_csv']
        rows = list(csv.DictReader(io.StringIO(self.read(self.paths[index].parent / spec['path']).decode())))
        edit(rows)
        stream = io.StringIO()
        writer = csv.DictWriter(stream, fieldnames=rows[0].keys() if rows else perf.VIDEO_FIELDS)
        writer.writeheader()
        writer.writerows(rows)
        self.replace(index, 'video_csv', stream.getvalue().encode())

    def sealed(self, index):
        spec = self.manifest(index)['artifacts']['build_manifest']
        return json.loads(self.read(self.paths[index].parent / spec['path']))

    def build_evidence(self, index, kind, edit):
        sealed = self.sealed(index)
        target = Path(sealed['artifacts'][kind]['path'])
        contents = json.loads(self.read(target));edit(contents)
        blob = json.dumps(contents).encode();self.files[target.resolve()] = blob
        sealed['artifacts'][kind]['sha256'] = perf.sha256(blob)
        self.replace(index, 'build_manifest', json.dumps(sealed).encode())

    def fused_flag(self, index, value):
        self.build_evidence(index, 'firmware_build', lambda m: m.update(fused_preprocess=value))
        digest = self.sealed(index)['artifacts']['firmware_build']['sha256']
        self.build_evidence(index, 'input_manifest', lambda m: m['sources'].update({'build/core/build.json': digest}))


def codes(report):
    return {error['code'] for error in report['errors']} | {
        error['code'] for run in report.get('runs', []) for error in run['errors']}


class AcceptanceTests(unittest.TestCase):
    def setUp(self):
        self.fixtures = RunFiles()
        fixtures = self.fixtures
        self.reader = mock.patch.object(Path, 'read_bytes', lambda path: fixtures.read(path))
        self.reader.start()
        self.addCleanup(self.reader.stop)
        self.serial_guard = mock.patch.object(perf, 'WinSerial', side_effect=AssertionError('Real serial forbidden'))
        self.serial_guard.start()
        self.addCleanup(self.serial_guard.stop)

    def aba(self):
        return perf.qualify_aba(*self.fixtures.paths)

    def reject(self, code):
        result = self.aba()
        self.assertFalse(result['qualified'])
        self.assertEqual(result['status'], 'notqualified')
        self.assertIn(code, codes(result))
        return result

    def test_complete_synthetic_aba(self):
        result = self.aba()
        self.assertTrue(result['qualified'], codes(result))
        self.assertFalse(result['accuracy_qualification'])
        self.assertEqual(set(result['gates']), {'det_preprocess', 'ai_total', 'video_upd'})
        for run in result['runs']:
            self.assertEqual(run['observations']['samples'], 30)
            self.assertEqual(run['observations']['warmup'], 5)
            self.assertEqual(run['video']['linked_samples'], 30)
            self.assertEqual(set(run['artifact_hashes']), set(perf.BUILD_ARTIFACTS) | {'build_manifest', 'raw', 'video_csv'})

    def test_same_fused_flag_still_accepts_software_candidate(self):
        def edit(rows):
            for row in rows:
                blob = bytearray.fromhex(row['raw_hex'])
                struct.pack_into('<I', blob, 12, 1)
                row['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        self.fixtures.fused_flag(1, False)
        self.assertTrue(self.aba()['qualified'])

    def test_pair_is_comparison_only(self):
        result = perf.compare_software(*self.fixtures.paths[:2])
        self.assertEqual(result['status'], 'comparison_only')
        self.assertFalse(result['qualified'])
        self.assertGreater(result['median_change_ms']['ai_total'], 0)

    def test_pair_cli_raw_cannot_override_manifest(self):
        result = perf.compare_software(*self.fixtures.paths[:2], ROOT / 'wrong.json')
        self.assertIn('cli_raw_binding_mismatch', codes(result))
        self.assertEqual(result['status'], 'notqualified')

    def test_hashes_are_recomputed_for_every_artifact(self):
        for kind in (*perf.BUILD_ARTIFACTS, 'raw', 'video_csv'):
            with self.subTest(kind=kind):
                spec = self.fixtures.manifest(1)['artifacts'][kind]
                path = (self.fixtures.paths[1].parent / spec['path']).resolve()
                original = self.fixtures.files[path]
                self.fixtures.files[path] = original + b' '
                self.reject('artifact_hash_mismatch')
                self.fixtures.files[path] = original

    def test_missing_files_and_invalid_hashes(self):
        self.fixtures.update(1, lambda m: m['artifacts']['firmware'].update(sha256='a' * 63))
        self.reject('artifact_binding_missing')
        self.fixtures.update(1, lambda m: m['artifacts']['ai_bit'].update(path='missing.bin'))
        self.reject('artifact_unreadable')

    def test_manifest_missing_or_not_object(self):
        self.fixtures.files.pop(self.fixtures.paths[1])
        self.reject('manifest_unreadable')
        self.fixtures.files[self.fixtures.paths[1]] = b'[]'
        self.reject('manifest_unreadable')

    def test_build_model_and_video_must_match(self):
        self.fixtures.replace(1, 'model', b'different_model')
        self.reject('build_mismatch')
        self.fixtures.replace(1, 'video_bit', b'different_video')
        self.reject('build_mismatch')

    def test_baseline_firmware_and_actual_bit_restored(self):
        self.fixtures.replace(2, 'firmware', b'not_restored')
        self.reject('baseline_build_changed')
        self.fixtures.replace(2, 'ai_bit', b'not_restored_bit')
        self.reject('baseline_build_changed')

    def test_unchanged_candidate_is_not_a_software_build(self):
        self.fixtures.replace(1, 'firmware', b'original')
        self.reject('candidate_firmware_unchanged')

    def test_different_firmware_with_old_actual_bit_cannot_qualify(self):
        self.fixtures.replace(1, 'ai_bit', b'baseline_bit')
        self.reject('candidate_ai_bit_unchanged')

    def test_missing_build_manifest_cannot_qualify(self):
        self.fixtures.update(1, lambda m: m['artifacts'].pop('build_manifest'))
        self.reject('artifact_binding_missing')

    def test_compiler_firmware_hash_must_match_actual_hex(self):
        self.fixtures.build_evidence(1, 'firmware_build', lambda m: m.update(firmware_hex_sha256='a' * 64))
        self.reject('build_firmware_mismatch')

    def test_sta_bit_hash_must_match_actual_bit(self):
        self.fixtures.build_evidence(1, 'sta_signoff', lambda m: m.update(bit_sha256='a' * 64))
        self.reject('build_bit_mismatch')

    def test_sta_bit_file_cannot_point_to_old_l08_bit(self):
        old_bit = self.fixtures.paths[0].parent / self.fixtures.manifest(0)['artifacts']['ai_bit']['path']
        self.fixtures.build_evidence(1, 'sta_signoff', lambda m: m.update(bit=str(old_bit)))
        self.reject('build_sta_bit_file_mismatch')

    def test_frozen_inputs_must_contain_the_compiled_firmware_and_build(self):
        for source in ('build/core/firmware.hex', 'build/core/build.json'):
            with self.subTest(source=source):
                self.fixtures.build_evidence(1, 'input_manifest', lambda m: m['sources'].update({source: 'a' * 64}))
                self.reject('build_frozen_input_mismatch')

    def test_frozen_files_are_rehashed_not_just_metadata(self):
        spec = self.fixtures.sealed(1)['artifacts']['input_manifest']
        frozen = Path(spec['path']).parent / 'inputs/build/core/firmware.hex'
        self.fixtures.files[frozen.resolve()] = b'old_firmware'
        self.reject('build_frozen_file_mismatch')

    def test_build_model_and_sta_pass_are_required(self):
        self.fixtures.build_evidence(1, 'input_manifest', lambda m: m['cnn_capacity'].update(model_sha256='a' * 64))
        self.reject('build_model_mismatch')
        self.fixtures.build_evidence(1, 'sta_signoff', lambda m: m.update(passed=False))
        self.reject('build_sta_not_passed')

    def test_every_lpf_flag_including_warmup_matches_build(self):
        def edit(rows):
            blob = bytearray.fromhex(rows[0]['raw_hex'])
            struct.pack_into('<I', blob, 12, 1);rows[0]['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        self.reject('lpf_build_fused_mismatch')

    def test_build_fused_flag_must_be_boolean(self):
        self.fixtures.build_evidence(1, 'firmware_build', lambda m: m.update(fused_preprocess=1))
        self.reject('build_fused_flag_invalid')

    def test_build_sealing_cli_extracts_actual_evidence(self):
        sealed = self.fixtures.sealed(1)
        argv = ['make-build-manifest', '--software-type', 'software_candidate',
                '--software-label', 'fused_rows', '--out', str(ROOT / 'tests/l09/host_performance_seal.json')]
        for name, spec in sealed['artifacts'].items():
            target = (self.fixtures.paths[1].parent / spec['path']).resolve()
            argv.extend(['--' + name.replace('_', '-'), str(target)])
        stream = io.StringIO()
        class RetainedStream:
            def __enter__(self):return stream
            def __exit__(self, *args):return False
        with mock.patch.object(Path, 'open', return_value=RetainedStream()), redirect_stdout(io.StringIO()) as output:
            self.assertEqual(perf.main(argv), 0)
        result = json.loads(output.getvalue())
        self.assertEqual(result['status'], 'sealed')
        self.assertFalse(result['qualified'])
        generated = json.loads(stream.getvalue())
        self.assertEqual(generated['software_label'], 'fused_rows')
        self.assertTrue(result['build']['fused_preprocess'])
        self.assertEqual(result['build_manifest']['sha256'], perf.sha256(stream.getvalue().encode()))

    def test_sealing_mismatched_build_never_writes_output(self):
        self.fixtures.build_evidence(1, 'sta_signoff', lambda m: m.update(bit_sha256='a' * 64))
        sealed = self.fixtures.sealed(1)
        artifacts = {name: (self.fixtures.paths[1].parent / spec['path']).resolve()
                     for name, spec in sealed['artifacts'].items()}
        with mock.patch.object(Path, 'open') as opened:
            result = perf.make_build_manifest(ROOT / 'tests/l09/host_performance_seal.json',
                                              'software_candidate', 'fused_rows', artifacts)
        self.assertEqual(result['status'], 'notqualified')
        opened.assert_not_called()

    def test_explicit_software_type_required(self):
        self.fixtures.update(1, lambda m: m.update(software_type='reference'))
        self.reject('phase_software_type')

    def test_labels_and_stage_are_bound(self):
        self.fixtures.update(2, lambda m: m.update(software_label='different_baseline'))
        self.reject('baseline_software_label_changed')
        self.fixtures.update(1, lambda m: m.update(optimized_stage='id_network'))
        self.reject('runs_binding_mismatch')

    def test_phase_order_and_distinct_runs(self):
        self.fixtures.update(1, lambda m: m.update(phase='baseline_after'))
        self.reject('phase_order')
        self.fixtures.update(1, lambda m: m.update(run_id='run_baseline_before'))
        self.reject('run_ids_not_unique')

    def test_chronology_timezone_and_overlap(self):
        self.fixtures.update(1, lambda m: m.update(started_at='2026-10-29T11:00:00+08:00'))
        self.reject('run_order_or_overlap')
        self.fixtures.update(1, lambda m: m.update(started_at='2026-10-29T13:00:00'))
        self.reject('run_time')

    def test_scenario_identity_fixture_and_environment_must_match(self):
        for section, field, value in (('scenario', 'name', 'other'), ('scenario', 'identity', 'other'),
                                     ('scenario', 'fixture_sha256', 'a' * 64),
                                     ('environment', 'lighting', 'changed')):
            with self.subTest(field=field):
                previous = self.fixtures.manifest(1)[section][field]
                self.fixtures.update(1, lambda m: m[section].update({field: value}))
                self.reject('runs_binding_mismatch')
                self.fixtures.update(1, lambda m: m[section].update({field: previous}))

    def test_event_declarations_are_required_and_not_filtered(self):
        for field in ('resets', 'scene_changes', 'link_errors', 'retries'):
            with self.subTest(field=field):
                self.fixtures.update(1, lambda m: m['run_events'].update({field: 1}))
                self.reject('run_event')
                self.fixtures.update(1, lambda m: m['run_events'].update({field: 0}))
        self.fixtures.update(1, lambda m: m['run_events'].pop('resets'))
        self.reject('event_count_missing')

    def test_warmup_evidence_and_thirty_sample_boundary(self):
        self.fixtures.raw(1, lambda rows: rows.pop())
        result = self.reject('insufficient_samples')
        self.assertEqual(result['runs'][1]['observations']['samples'], 29)

    def test_no_warmup_cannot_be_claimed_in_manifest(self):
        self.fixtures.raw(1, lambda rows: rows.__delitem__(slice(0, 5)))
        self.reject('sample_role_mismatch')
        self.fixtures.update(1, lambda m: m.update(warmup=0))
        self.reject('warmup_must_be_five')

    def test_duplicate_poll_is_reported_and_deduplicated(self):
        self.fixtures.raw(1, lambda rows: rows.insert(9, {**rows[8], 'sample_role': 'duplicate'}))
        result = self.aba()
        self.assertTrue(result['qualified'], codes(result))
        self.assertEqual(result['runs'][1]['observations']['duplicates'], 1)
        self.assertEqual(result['runs'][1]['observations']['samples'], 30)

    def test_conflicting_duplicate_and_old_replay_fail(self):
        def conflict(rows):
            row = dict(rows[8]);blob = bytearray.fromhex(row['raw_hex'])
            struct.pack_into('<I', blob, 68, 100)
            row['raw_hex'] = blob.hex();rows.insert(9, row)
        self.fixtures.raw(1, conflict)
        self.reject('duplicate_conflict')
        self.fixtures.raw(1, lambda rows: rows.append(rows[0]))
        self.reject('reset_or_reordered_replay')

    def test_reset_empty_after_completion_is_fatal(self):
        self.fixtures.raw(1, lambda rows: rows.insert(10, {**rows[0], 'raw_hex': bytes(80).hex()}))
        self.reject('reset_suspected_empty')

    def test_initial_zero_is_visible_and_allowed(self):
        self.fixtures.raw(1, lambda rows: rows.insert(0, {**rows[0], 'raw_hex': bytes(80).hex(), 'sample_role': 'empty'}))
        result = self.aba()
        self.assertTrue(result['qualified'], codes(result))
        self.assertEqual(result['runs'][1]['observations']['empty'], 1)

    def test_reset_generation_gap_and_frame_wrap(self):
        def edit(rows):
            blob = bytearray.fromhex(rows[10]['raw_hex'])
            struct.pack_into('<I', blob, 28, 1)
            struct.pack_into('<I', blob, 16, 0)
            rows[10]['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        self.reject('generation_discontinuity')
        self.reject('frame_counter_reset_or_wrap')

    def test_mixed_states_faults_and_bad_raw_not_dropped(self):
        self.fixtures.raw(1, lambda rows: rows[10].update(raw_hex=packet(generation=11, frame=170, state=6).hex()))
        result = self.reject('ai_fault')
        self.assertIn('mixed_states', codes(result))
        self.fixtures.raw(1, lambda rows: rows[12].update(raw_hex='not_hex'))
        self.reject('raw_record_invalid')

    def test_warmup_fault_is_still_fatal(self):
        self.fixtures.raw(1, lambda rows: rows[0].update(raw_hex=packet(state=4).hex()))
        self.reject('ai_fault')

    def test_raw_context_mismatch_and_legacy_raw(self):
        self.fixtures.raw(1, lambda rows: rows[8].update(scenario='wrong'))
        self.reject('raw_context_mismatch')
        self.fixtures.raw(1, lambda rows: [row.pop('sample_role', None) for row in rows])
        self.reject('sample_role_mismatch')

    def test_missing_video_is_notqualified(self):
        self.fixtures.update(1, lambda m: m['artifacts'].pop('video_csv'))
        result = self.reject('artifact_binding_missing')
        self.assertIn('video_frames_missing', codes(result))

    def test_video_must_link_all_measured_frames(self):
        self.fixtures.video(1, lambda rows: rows[0].update(frame_id='99999'))
        result = self.reject('video_frame_unlinked')
        self.assertIn('video_frames_missing', codes(result))

    def test_retry_flags_and_bad_intervals_not_silently_excluded(self):
        for flags, code in (('7', 'video_retry'), ('1', 'video_interval_invalid'),
                            ('2', 'video_incomplete_or_unknown_flags'), ('11', 'video_incomplete_or_unknown_flags')):
            with self.subTest(flags=flags):
                self.fixtures.video(1, lambda rows: rows[0].update(flags=flags))
                self.reject(code)

    def test_video_duplicate_bad_values_and_saturation(self):
        self.fixtures.video(1, lambda rows: rows.append(dict(rows[0])))
        self.reject('duplicate_video_frame')
        self.fixtures.video(1, lambda rows: rows[0].update(tx_cycles='-1'))
        self.reject('video_record_invalid')
        self.fixtures.video(1, lambda rows: rows[0].update(tx_cycles='0xffffffff'))
        self.reject('video_counter_saturated')

    def test_video_hex_and_legacy_six_columns_remain_usable(self):
        def edit(rows):
            for row in rows:
                row.pop('run_id')
                for key in row:
                    row[key] = hex(int(row[key]))
        self.fixtures.video(1, edit)
        self.assertTrue(self.aba()['qualified'])

    def test_video_optional_context_cannot_contradict_manifest(self):
        self.fixtures.video(1, lambda rows: rows[0].update(run_id='wrong'))
        self.reject('video_context_mismatch')

    def test_video_zero_interval_and_header_errors(self):
        self.fixtures.video(1, lambda rows: rows[0].update(interval_cycles='0'))
        self.reject('video_interval_invalid')
        self.fixtures.replace(1, 'video_csv', b'frame_id,flags\n1,3\n')
        self.reject('video_invalid')

    def test_candidate_must_beat_both_baselines_by_more_than_drift(self):
        # Before=1000, after=1020 => fluctuation=20. Candidate=980 ties,
        # so strict greater-than must fail, even if a float subtraction rounds up.
        def edit(rows):
            for row in rows:
                blob = bytearray.fromhex(row['raw_hex'])
                struct.pack_into('<I', blob, 36, 980)
                row['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        result = self.aba()
        self.assertFalse(result['qualified'])
        self.assertFalse(result['gates']['det_preprocess']['median_pass'])
        self.assertTrue(result['gates']['ai_total']['pass'])

    def test_zero_baseline_drift_still_requires_positive_improvement(self):
        def set_stage(stage):
            def edit(rows):
                for row in rows:
                    blob = bytearray.fromhex(row['raw_hex'])
                    struct.pack_into('<I', blob, 36, stage);row['raw_hex'] = blob.hex()
            return edit
        self.fixtures.raw(2, set_stage(1000))
        self.fixtures.raw(1, set_stage(1000))
        self.assertFalse(self.aba()['gates']['det_preprocess']['median_pass'])
        self.fixtures.raw(1, set_stage(999))
        self.assertTrue(self.aba()['qualified'])

    def test_stage_total_and_upd_each_gate_independently(self):
        self.fixtures.video(1, lambda rows: [row.update(interval_cycles='2060') for row in rows])
        result = self.aba()
        self.assertFalse(result['qualified'])
        self.assertFalse(result['gates']['video_upd']['median_pass'])
        self.assertTrue(result['gates']['ai_total']['pass'])

    def test_p95_tail_regression_fails_despite_better_median(self):
        def edit(rows):
            for row in rows[-3:]:
                blob = bytearray.fromhex(row['raw_hex'])
                struct.pack_into('<I', blob, 36, 1200);row['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        result = self.aba()
        self.assertTrue(result['gates']['det_preprocess']['median_pass'])
        self.assertFalse(result['gates']['det_preprocess']['p95_pass'])
        self.assertFalse(result['qualified'])

    def test_p95_equality_is_allowed(self):
        self.fixtures.video(1, lambda rows: [row.update(interval_cycles='2070') for row in rows[-3:]])
        result = self.aba()
        self.assertTrue(result['qualified'], codes(result))
        self.assertTrue(result['gates']['video_upd']['p95_pass'])

    def test_unmeasured_stage_cannot_qualify(self):
        self.fixtures.update(0, lambda m: m.update(optimized_stage='embedding'))
        self.fixtures.update(1, lambda m: m.update(optimized_stage='embedding'))
        self.fixtures.update(2, lambda m: m.update(optimized_stage='embedding'))
        def edit(rows):
            blob = bytearray.fromhex(rows[8]['raw_hex'])
            struct.pack_into('<I', blob, 52, 0);rows[8]['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        self.reject('unmeasured_optimized_stage')

    def test_aba_cli_status_and_output_report(self):
        output = io.StringIO()
        with redirect_stdout(output):
            status = perf.main(['aba', *map(str, self.fixtures.paths)])
        self.assertEqual(status, 0)
        self.assertEqual(json.loads(output.getvalue())['status'], 'qualified')
        self.fixtures.update(1, lambda m: m['artifacts'].pop('video_csv'))
        with redirect_stdout(io.StringIO()):
            self.assertEqual(perf.main(['aba', *map(str, self.fixtures.paths)]), 2)

    def test_report_file_matches_stdout(self):
        target = ROOT / 'tests/l09/host_performance_cli.json'
        with mock.patch.object(Path, 'write_text') as write, redirect_stdout(io.StringIO()) as output:
            status = perf.main(['aba', *map(str, self.fixtures.paths), '--out', str(target)])
        self.assertEqual(status, 0)
        self.assertEqual(json.loads(write.call_args.args[0]), json.loads(output.getvalue()))

    def test_legacy_summarize_compare_and_video_cli(self):
        fixtures = self.fixtures
        before = self.fixtures.paths[0].parent / self.fixtures.manifest(0)['artifacts']['raw']['path']
        candidate = self.fixtures.paths[1].parent / self.fixtures.manifest(1)['artifacts']['raw']['path']
        with mock.patch.object(Path, 'read_text', lambda path: fixtures.read(path).decode()):
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(perf.main(['summarize', str(before)]), 0)
            self.assertEqual(json.loads(output.getvalue())['samples'], 35)
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(perf.main(['compare', str(before), str(candidate)]), 0)
            self.assertFalse(json.loads(output.getvalue())['automatic_qualification'])
        video_path = self.fixtures.paths[0].parent / self.fixtures.manifest(0)['artifacts']['video_csv']['path']
        rows = self.fixtures.read(video_path).decode() + '999,10,20,30,60,7,run_baseline_before\n'
        with mock.patch.object(Path, 'open', return_value=io.StringIO(rows)), redirect_stdout(io.StringIO()) as output:
            self.assertEqual(perf.main(['video', str(video_path)]), 0)
        report = json.loads(output.getvalue())
        self.assertEqual(report['excluded'], 1)
        self.assertEqual(len(report['excluded_rows']), 1)
        self.assertFalse(report['qualification'])

    def test_invalid_manifest_types_report_instead_of_crashing(self):
        self.fixtures.update(1, lambda m: m.update(run_id=[], software_label=None,
                                                 optimized_stage={}, scenario=[], environment=[],
                                                 run_events=[], artifacts=[]))
        self.reject('manifest_field')

    def test_ai_total_median_and_p95_must_pass_independently(self):
        def edit(rows):
            for row in rows:
                blob = bytearray.fromhex(row['raw_hex'])
                struct.pack_into('<I', blob, 60, 2000);row['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        result = self.aba()
        self.assertTrue(result['gates']['det_preprocess']['pass'])
        self.assertFalse(result['gates']['ai_total']['median_pass'])
        self.assertFalse(result['qualified'])

    def test_generation_zero_and_mixed_fused_flags(self):
        def edit(rows):
            blob = bytearray.fromhex(rows[0]['raw_hex'])
            struct.pack_into('<I', blob, 28, 0)
            struct.pack_into('<I', blob, 12, 1)
            rows[0]['raw_hex'] = blob.hex()
        self.fixtures.raw(1, edit)
        result = self.reject('zero_generation')
        self.assertIn('mixed_implementation_flags', codes(result))

    def test_software_cli_and_missing_manifest_arguments(self):
        a, b = self.fixtures.paths[:2]
        raw_a = a.parent / self.fixtures.manifest(0)['artifacts']['raw']['path']
        raw_b = b.parent / self.fixtures.manifest(1)['artifacts']['raw']['path']
        with redirect_stdout(io.StringIO()) as stream:
            status = perf.main(['compare', str(raw_a), str(raw_b), '--kind', 'software',
                                '--reference-manifest', str(a), '--candidate-manifest', str(b)])
        self.assertEqual(status, 0)
        self.assertFalse(json.loads(stream.getvalue())['qualified'])
        with redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            perf.main(['compare', str(raw_a), str(raw_b), '--kind', 'software'])


class ProtocolTests(unittest.TestCase):
    def test_lpf1_decode_compatibility_and_rejections(self):
        self.assertIsNone(perf.decode(bytes(80)))
        record = perf.decode(packet(total=(1 << 32) + 2000))
        self.assertEqual(record['cycles']['ai_total'], (1 << 32) + 2000)
        self.assertEqual(record['raw_hex'], packet(total=(1 << 32) + 2000).hex())
        invalid = [bytes(79), bytes(81), packet(**{'0': 0}), packet(**{'1': 2}),
                   packet(**{'2': 79}), packet(**{'3': 0}), packet(**{'3': 9}),
                   packet(**{'3': 3}), packet(**{'5': 7}), packet(**{'6': 1}),
                   packet(**{'18': 1}), packet(**{'19': 1}), packet(total=1)]
        for blob in invalid:
            with self.subTest(raw=blob.hex()), self.assertRaises(ValueError):
                perf.decode(blob)

    def test_real_transport_fragmentation_crc_and_sequence(self):
        for corruption in (None, 'crc', 'sequence'):
            with self.subTest(corruption=corruption), mock.patch.object(perf.time, 'sleep'):
                serial = FakeSerial([packet()], corruption)
                client = perf.Client(perf.PacedSerial(serial))
                if corruption:
                    with self.assertRaises(ProtocolError):client.transact(0x0b)
                else:
                    self.assertEqual(client.transact(0x0b), packet())
                self.assertEqual(len(serial.requests), 1)

    def test_audit_collection_retains_warmup_zeros_and_duplicates(self):
        blobs = [bytes(80)] + [packet(generation=i + 1, frame=100 + i) for i in range(35)]
        blobs.insert(9, blobs[8])
        serial = FakeSerial(blobs)
        stream = io.StringIO()
        with mock.patch.object(perf.time, 'sleep'), redirect_stderr(io.StringIO()) as progress:
            result = perf.collect_records(perf.Client(perf.PacedSerial(serial)), stream, 30, 5, 1200,
                                          {'run_id': 'test', 'scenario': 'unknown', 'identity': 'unknown'})
        rows = [json.loads(row) for row in stream.getvalue().splitlines()]
        self.assertEqual(len(rows), 37)
        self.assertEqual(sum(row['sample_role'] == 'warmup' for row in rows), 5)
        self.assertEqual(sum(row['sample_role'] == 'sample' for row in rows), 30)
        self.assertEqual(result['collection']['duplicates'], 1)
        self.assertEqual(result['collection']['empty'], 1)
        self.assertEqual(len(serial.requests), 37)
        self.assertEqual(len(progress.getvalue().splitlines()), 30)
        self.assertIn('30/30 frame=', progress.getvalue())

    def test_legacy_collection_keeps_only_postwarmup(self):
        serial = FakeSerial([packet(generation=i + 1, frame=100 + i) for i in range(7)])
        stream = io.StringIO()
        with mock.patch.object(perf.time, 'sleep'), redirect_stderr(io.StringIO()) as progress:
            result = perf.collect_records(perf.Client(serial), stream, 2, 5, 1200)
        self.assertEqual(len(stream.getvalue().splitlines()), 2)
        self.assertEqual(result['samples'], 2)
        self.assertEqual(len(progress.getvalue().splitlines()), 2)
        self.assertTrue(all('raw_hex' in json.loads(line) for line in stream.getvalue().splitlines()))

    def test_bad_abi_preserved_before_collection_aborts(self):
        stream = io.StringIO()
        with self.assertRaises(ValueError):
            perf.collect_records(perf.Client(FakeSerial([b'bad'])), stream, 30, 5, 1200,
                                 {'run_id': 'test'})
        self.assertEqual(json.loads(stream.getvalue())['raw_hex'], b'bad'.hex())

    def test_collection_deadline_preserves_partial_raw(self):
        stream = io.StringIO()
        with mock.patch.object(perf.time, 'monotonic', side_effect=[0, 0, 100]), \
                mock.patch.object(perf.time, 'sleep'), self.assertRaises(TimeoutError):
            perf.collect_records(mock.Mock(transact=mock.Mock(return_value=packet())), stream, 30, 5, 50,
                                 {'run_id': 'test'})
        self.assertEqual(len(stream.getvalue().splitlines()), 1)

    def test_cli_query_closes_transport_and_accepts_startup_zero(self):
        for blob in (packet(), bytes(80)):
            serial = FakeSerial([blob])
            with mock.patch.object(perf, 'WinSerial', return_value=serial), \
                    mock.patch.object(perf.time, 'sleep'), redirect_stdout(io.StringIO()) as output:
                self.assertEqual(perf.main(['query', '--port', 'FAKE']), 0)
            self.assertTrue(serial.closed)
            self.assertEqual(json.loads(output.getvalue()), perf.decode(blob))

    def test_cli_query_closes_transport_on_bad_response(self):
        serial = FakeSerial([b'bad'])
        with mock.patch.object(perf, 'WinSerial', return_value=serial), \
                mock.patch.object(perf.time, 'sleep'), self.assertRaises(ValueError):
            perf.main(['query', '--port', 'FAKE'])
        self.assertTrue(serial.closed)

    def test_invalid_audit_cli_never_opens_transport(self):
        for options in (['--run-id', 'x'], ['--samples', '0'],
                        ['--deadline', 'nan'], ['--deadline', 'inf'],
                        ['--run-id', 'x', '--scenario', 'x', '--identity', 'x', '--warmup', '4']):
            with mock.patch.object(perf, 'WinSerial') as serial, redirect_stderr(io.StringIO()), \
                    self.assertRaises(SystemExit):
                perf.main(['collect', '--port', 'FAKE', '--out', 'unused', *options])
            serial.assert_not_called()

    def test_cli_audit_collect_uses_fake_transport_and_closes_it(self):
        serial = FakeSerial([packet(generation=i + 1, frame=100 + i) for i in range(35)])
        stream = io.StringIO()
        class RetainedStream:
            def __enter__(self):return stream
            def __exit__(self, *args):return False
        with mock.patch.object(perf, 'WinSerial', return_value=serial), \
                mock.patch.object(Path, 'open', return_value=RetainedStream()) as opened, \
                mock.patch.object(perf.time, 'sleep'), redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            status = perf.main(['collect', '--port', 'FAKE', '--out', 'unused', '--run-id', 'test',
                                '--scenario', 'unknown_fixed', '--identity', 'unknown'])
        self.assertEqual(status, 0)
        self.assertTrue(serial.closed)
        self.assertEqual(len(stream.getvalue().splitlines()), 35)
        self.assertEqual(opened.call_args.args, ('x',))

    def test_cli_output_exists_closes_without_querying(self):
        serial = FakeSerial([])
        with mock.patch.object(perf, 'WinSerial', return_value=serial), \
                mock.patch.object(Path, 'open', side_effect=FileExistsError), self.assertRaises(FileExistsError):
            perf.main(['collect', '--port', 'FAKE', '--out', 'unused'])
        self.assertTrue(serial.closed)
        self.assertFalse(serial.requests)

    def test_only_empty_0b_requests_in_maintenance_tool(self):
        tree = ast.parse((ROOT / 'host/performance.py').read_text(encoding='utf-8'))
        calls = [node for node in ast.walk(tree) if isinstance(node, ast.Call)
                 and isinstance(node.func, ast.Attribute) and node.func.attr == 'transact']
        self.assertEqual(len(calls), 2)
        for call in calls:
            self.assertEqual(len(call.args), 1)
            self.assertEqual(ast.literal_eval(call.args[0]), 0x0b)
        self.assertNotIn('import serial', ast.unparse(tree))

    def test_percentile_exact_gate_statistics(self):
        self.assertAlmostEqual(perf.percentile(list(range(1, 31))), 28.55)
        exact = perf._exact_stats(list(range(1, 31)))
        self.assertEqual(exact, {'median_x2': 31, 'p95_x20': 571})
        self.assertEqual(perf._exact_stats([7]), {'median_x2': 14, 'p95_x20': 140})


if __name__ == '__main__':
    suite = unittest.defaultTestLoader.loadTestsFromModule(sys.modules[__name__])
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    sources = [ROOT / 'host/performance.py', Path(__file__)]
    report = {
        'status': 'PASS' if result.wasSuccessful() else 'FAIL',
        'tests': result.testsRun, 'failures': len(result.failures), 'errors': len(result.errors),
        'serial_opened': False, 'scope': 'OFFLINE_FAKE_SERIAL_SYNTHETIC_RUNS_NOT_BOARD_SAMPLING',
        'board_performance_qualification': 'NOT_RUN',
        'source_sha256': {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                          for p in sources},
    }
    (ROOT / 'tests/l09/host_performance.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    raise SystemExit(not result.wasSuccessful())
