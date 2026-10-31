"""Fail-closed L07 offline qualification. Does not program hardware or modify source.

Run with Python 3.10+ without -O. All accepted evidence is hash-bound to this tree.
Historical absolute paths are rebased ONLY at a known L06/L07 candidate marker.
"""
from pathlib import Path, PureWindowsPath
import argparse
import collections
import datetime
import hashlib
import importlib.util
import json
import re
import struct
import sys
import zlib

if not __debug__:
    raise SystemExit('Qualification requires Python without -O/-OO.')
R = Path(__file__).resolve().parents[1]
FW = '62d276ef6ade75481de428deb9a697bced613b08fc632691cfc3d4c85c916faf'
MODEL = 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66'
SOURCE_MODEL = '6ee0e6bd2cda4a5b601b8566e1b305e8861461ec6634a945f4ed28f1e412ceea'
GALLERY = 'c3956ffa0a6a7feb465d5a2dfa7524bf46166e37b7237f28ab75cfc280974d96'
VIDEO_BIT = '07856a18b5c6265df5d0223b080ad4708b21769d4e0f96e9097e550b65428dc4'
BUILD = 'builds/ai_L07_ai_r3'
MARKERS = ('20261028_dual_board_model_L07', '20261025_dual_board_full_L06')
BIT_ALIASES = {
    'video/builds/video_L06_v4_r4/phy_1/camera_to_dsi_display.bit': 'rollback/L06/bits/VIDEO_L06.bit',
    'video/builds/video_L06_v4_r4/phy_1/camera_to_dsi_display_compress.bit': 'rollback/L06/bits/VIDEO_L06_compress.bit',
}

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def path(name, base=R):
    text = str(name).replace('\\', '/')
    # Never follow historical machine-local absolute paths outside this candidate.
    if Path(text).is_absolute() or PureWindowsPath(text).is_absolute():
        try:
            candidate = Path(text).resolve()
            if candidate.is_relative_to(R.resolve()):
                return candidate
        except (OSError, ValueError):
            pass
        found = [text.split('/' + m + '/', 1)[1] for m in MARKERS if '/' + m + '/' in text]
        assert len(found) == 1, 'unrecognized external path: ' + text
        text = found[0]
        base = R
    text = BIT_ALIASES.get(text, text)
    p = (base / text).resolve()
    assert p.is_relative_to(R.resolve()), 'path escapes candidate: ' + text
    return p

class Audit:
    def __init__(self):
        self.checks, self.evidence = [], {}
    def bind(self, p):
        p = path(p)
        digest = sha(p)
        self.evidence[p.relative_to(R).as_posix()] = digest
        return digest
    def read(self, p):
        p = path(p)
        self.bind(p)
        return json.loads(p.read_text(encoding='utf-8-sig'))
    def hashes(self, values, base=R):
        assert isinstance(values, dict) and values, 'empty hash manifest'
        for n, digest in values.items():
            assert self.bind(path(n, base)) == digest.lower(), 'stale source/evidence: ' + str(n)
        return len(values)
    def check(self, name, operation, inherited=False):
        try:
            detail = operation()
            self.checks.append(dict(name=name, passed=True, inherited=inherited, detail=detail))
        except (OSError, ValueError, KeyError, TypeError, AssertionError, StopIteration, struct.error) as e:
            self.checks.append(dict(name=name, passed=False, inherited=inherited, detail=str(e)))
    def gates(self, d, names):
        frozen = {}
        for key in ('sources', 'source_sha256', 'evidence_hashes', 'evidence_sha256'):
            frozen.update({str(k).replace('\\', '/'): v.lower() for k, v in d.get(key, {}).items()})
        for n in names:
            g = d['gates'][n]
            assert g['passed'] is True and g['evidence'], 'incomplete gate: ' + n
            for item in g['evidence']:
                key = str(item).replace('\\', '/')
                assert key in frozen and self.bind(path(key)) == frozen[key], 'unbound gate evidence: ' + key

# Reuse the already reviewed raw STA parser, not the L06 qualification policy.
spec = importlib.util.spec_from_file_location('l06_sta_parser', R/'scripts/qualify_candidate.py')
legacy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(legacy)

def packet(data):
    assert len(data) == 40 and data[:4] == bytes.fromhex('d3a40428'), 'invalid result framing'
    # The production codec uses CRC16-CCITT with initial 0xffff.
    crc = 0xffff
    for b in data[2:38]:
        crc ^= b << 8
        for _ in range(8):
            crc = ((crc << 1) ^ (0x1021 if crc & 0x8000 else 0)) & 0xffff
    assert int.from_bytes(data[38:], 'big') == crc, 'result CRC mismatch'

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--ai-tag', default='L07_ai_r3', choices=['L07_ai_r3'], help='Only the final L07_ai_r3 production build is accepted.')
    ap.add_argument('--ai-build', choices=[BUILD], help='Alias identifying the same final build.')
    ap.add_argument('--questa-summary', default='video/integration/results/questa_apps_L07_r1/summary.json')
    ap.add_argument('--raw-summary', default='update/evidence/raw_joint/summary.json')
    args = ap.parse_args()
    a = Audit()
    artifacts = []
    limitations = [
        'Offline candidate only; camera accuracy, physical DDR/Flash, standalone power-cycle and ten-minute board acceptance remain pending.',
        'Fixed central 68x68 wire ROI, not landmark-aligned identity input; subject must be near the center.',
        'Enrollment/regression fixtures are not independent camera accuracy measurements.',
        'Historical L06 video implementation evidence is inherited only after source/constraint/bit hash checks.',
        'Rollback files are preserved; an ABI5-to-ABI4 downgrade workflow is not board-validated. Preserve the complete pre-update Flash backup.',
    ]

    def frozen_contract():
        assert a.bind(R/'ai_model/build/firmware.hex') == FW, 'wrong production firmware'
        assert a.bind(R/'ai_model/model.bfb') == MODEL, 'wrong ABI5 model'
        model = (R/'ai_model/model.bfb').read_bytes()
        source = (R/'incoming/fpga2/deploy/model.bfb').read_bytes()
        assert a.bind(R/'incoming/fpga2/deploy/model.bfb') == SOURCE_MODEL
        h = struct.unpack_from('<32I', model)
        assert h[0] == 0x31424642 and h[1] == 5 and h[2] == len(model) == 1833952
        assert h[3] == zlib.crc32(model[16:], zlib.crc32(model[:12]))
        assert h[4:9] == (128, 716848, 1830832, 12, 12)
        assert h[9:19] == (19660, 1638, 7536, 96, 0, 0, 31129, 31129, 3, 1)
        assert not any(h[19:])
        assert model[716720:] == source, 'source ABI3 bundle not embedded verbatim'
        assert hashlib.sha256(model[h[6]:]).hexdigest() == GALLERY
        assert [struct.unpack_from('<I', model, h[6]+i*260)[0] for i in range(12)] == [1]*3+[2]*3+[3]*6
        return dict(firmware_sha256=FW, model_sha256=MODEL, abi=5, gallery=12)
    a.check('frozen_L07_model_firmware_and_ABI', frozen_contract)

    def firmware():
        d = a.read('ai_model/build/build.json')
        assert d['firmware_hex_sha256'] == FW and d['abi'] == 5
        a.hashes(d['sources'], R/'extracted/fpga2/firmware')
        a.hashes(d['build_inputs'])
        assert d['firmware_bss_bytes'] < 32768-d['reserved_stack_bytes']
        assert d['reserved_stack_bytes'] >= 8192
        s = a.read('ai_model/build/stack_audit.json')
        assert a.bind(R/'ai_model/build/stack_audit.json') == d['stack_audit_sha256']
        assert s['status'] == 'PASS_CONSERVATIVE_STATIC_BOUND'
        assert s['elf_sha256'] == a.bind(R/'ai_model/build/firmware.elf')
        assert s['firmware_bin_sha256'] == a.bind(R/'ai_model/build/firmware.bin')
        assert s['main_worst_case_bytes'] <= s['stack_reserved_bytes'] == d['reserved_stack_bytes']
        n = a.read('ai_model/native_build.json')
        a.hashes(n['sources'])
        assert a.bind(R/'ai_model/l06_native.dll') == n['dll_sha256']
        return dict(firmware_bss_bytes=d['firmware_bss_bytes'], stack_bound=s['main_worst_case_bytes'])
    a.check('current_firmware_build_stack_and_native_oracle', firmware)

    def identity():
        d = a.read('update/evidence/identity_validation.json')
        assert d['status'] == 'PASS' and d['validation_failures'] == []
        assert d['integrated_bundle_sha256'] == MODEL and d['new_identity_bundle_sha256'] == SOURCE_MODEL
        assert d['gallery_sha256'] == GALLERY and d['gallery_count'] == 12
        assert d['gallery_entirely_new_bundle_bytes'] is True and d['new_metadata_parsed_from_binary'] is True
        assert d['policy'] == dict(tau_q15=19660, delta_q15=1638, warning_mask=12)
        a.hashes(d['inputs'])
        ref = d['abi3_reference_build']
        a.hashes(ref['sources'])
        assert a.bind(R/'update/evidence/abi3_identity_reference.dll') == ref['dll_sha256']
        assert len(d['cases']) == len({c['name'] for c in d['cases']}) == 20
        for c in d['cases']:
            if 'source_sha256' in c:
                assert a.bind(path(c['source'])) == c['source_sha256']
            else:
                assert c['name'] in {'rgb_ramp','seeded_random','black','white'}, 'unbound non-synthetic identity source'
            assert len(c['output_int8']) == len(c['embedding_q15']) == 128
            assert hashlib.sha256(bytes(x & 255 for x in c['output_int8'])).hexdigest() == c['output_int8_sha256']
            assert hashlib.sha256(struct.pack('<128h', *c['embedding_q15'])).hexdigest() == c['embedding_sha256']
            assert c['abi5_identity_path_matches'] is True
            r = c['reference']
            assert r['status'] == 'BIT_EXACT_C_VS_INDEPENDENT_INTEGER_REFERENCE' and r['layers'] == 97
            assert len(r['golden']) == 97 and [g['op'] for g in r['golden']] == list(range(1,98))
            assert all(re.fullmatch('[0-9a-f]{64}', g['sha256']) for g in r['golden'])
        assert d['negative_validation'][:3] == ['ABI5 accepted', 'old ABI4 rejected', 'bare ABI3 rejected']
        assert len(d['negative_validation']) == 20 and all(x['rejected'] is True for x in d['negative_validation'][3:])
        return dict(images=20, independent_layers_per_image=97, negative_cases=17)
    a.check('independent_identity_20_images_97_layers', identity)

    def wire():
        d = a.read('tests/ai_model_wire.json')
        assert d['passed'] is True and d['model_sha256'] == MODEL
        assert d['native_build'] == a.read('ai_model/native_build.json')
        assert d['roi_pillow_exact_images'] == len(d['roi_output_hashes']) == 260
        assert all(re.fullmatch('[0-9a-f]{64}', v) for v in d['roi_output_hashes'])
        assert len(d['cases']) >= 12 and len({c['name'] for c in d['cases']}) == len(d['cases'])
        # .npy container hashes are bound separately by RTL fixture manifests; pixel
        # hashes here bind the oracle's actual input, not the NumPy file header.
        import numpy as np
        for c in d['cases']:
            p = R/'ai_model'/('wire_'+c['name']+'.npy')
            a.bind(p)
            pixels = np.load(p, allow_pickle=False)
            assert pixels.shape == (90,160,3) and pixels.dtype == np.uint8
            assert hashlib.sha256(pixels.tobytes()).hexdigest() == c['wire_sha256']
            assert c['code'] == 0 and len(c['words']) == 32 and c['words'][0] == 0x31424642
        a.bind(R/'update/validate_wire.py')
        return dict(pillow_byte_exact_images=260, wire_cases=len(d['cases']))
    a.check('actual_wire_pipeline_and_Pillow_260', wire)

    def rootchecks():
        d = a.read('tests/root_checks/summary.json')
        assert d['passed'] is True
        expected = {'shared_flash_layout','flash_compile','flash_memory_mock','host_flash_unit','uart_transport_unit','result_protocol_unit'}
        assert len(d['tests']) == 6 and {t['name'] for t in d['tests']} == expected
        assert all(t['passed'] is True for t in d['tests'])
        a.hashes(d['sources'])
        assert any(str(k).replace('\\','/').endswith('test_uart_recovery.py') for k in d['sources']), 'UART test source not hash-bound'
        return dict(tests=6)
    a.check('flash_host_protocol_UART_root_checks', rootchecks)

    def hardware():
        d = a.read('tests/hardware/summary.json')
        assert d['passed'] is True and len(d['tests']) == 2 and all(x['passed'] is True for x in d['tests'])
        a.hashes(d['sources_sha256'])
        return dict(tests=[x['name'] for x in d['tests']], scope=d['scope'])
    a.check('GPIO_SPI_locked_MMIO_and_real_RV32', hardware)

    def joint(timeout=False):
        folder = R/'tests'/('production_joint_L07_timeout_r2' if timeout else 'production_joint_L07_r2')
        d = a.read(folder/'summary.json')
        assert d['passed'] is True
        a.hashes(d['source_sha256'])
        m = a.read(folder/'input_manifest.json')
        a.hashes(m['sources'])
        assert m['production_firmware']['firmware_hex_sha256'] == a.bind(folder/'firmware.hex') == FW
        assert a.bind(folder/'simulation.exe') == d['executable_sha256']
        result = a.read(folder/'result.json')
        assert all(d[k] == v for k,v in result.items()), 'raw result differs from summary'
        packet(bytes.fromhex(d['result_hex']))
        if timeout:
            assert d['real_deadline_pass'] is True and d['cnn_starts'] == 1
            assert 1400000000 <= d['inference_cycles'] < 1500000000
            p = bytes.fromhex(d['result_hex'])
            assert p[4:8] == bytes([6,0,0,1]) and not any(p[12:28])
        else:
            for k in ('replay_duplicate_pass','same_id_crc_conflict_pass','stale_host_image_pass','reset_absent_flash_pass','corrupted_model_pass'):
                assert d[k] is True, k
            assert d['cnn_starts'] == 178 and 0 < d['inference_cycles'] < 1500000000
            assert d['ddr_reads'] > 0 and d['ddr_writes'] > 0
        return {k:d[k] for k in ('cycles','inference_cycles','cnn_starts','scope')}
    a.check('production_joint_L07_r2_real_GPIO_CNN', joint)
    a.check('production_joint_L07_timeout_r2_real_deadline', lambda: joint(True))

    def flash():
        folder = R/'tests/flash_boot_L07_r2'
        d = a.read(folder/'summary.json')
        assert d['passed'] is True and d['firmware_hex_sha256'] == FW and d['model_sha256'] == MODEL
        a.hashes(d['source_sha256'])
        m = a.read(folder/'input_manifest.json')
        a.hashes(m['sources'])
        assert m['production_firmware']['firmware_hex_sha256'] == FW
        assert m['reused_rtl_manifest_sha256'] == a.bind(R/'tests/production_joint_L07_r2/input_manifest.json')
        assert a.bind(folder/'flash_boot_simulation.exe') == d['executable_sha256']
        assert len(d['cases']) == 4 and {c['scenario'] for c in d['cases']} == {'valid','bad_header','bad_payload','unknown'}
        for c in d['cases']:
            assert c['passed'] is True and c['no_spi_writes'] is True
            assert c['model_ready'] == (c['scenario'] == 'valid')
            assert a.read(folder/(c['scenario']+'.json')) == c
        return dict(cases=4, no_flash_writes=True)
    a.check('flash_boot_L07_r2_success_corruption_unknown_JEDEC', flash)

    def raw_output():
        d = a.read(args.raw_summary)
        assert d['status'] == 'PASS' and d['passed'] is True and d['raw128_pass'] is True
        a.hashes(d['inputs_sha256']); a.hashes(d['production_r2_source_sha256'])
        folder = path(args.raw_summary).parent
        assert a.bind(folder/'simulation.exe') == d['executable_sha256']
        original = a.read(folder/'result.json')
        assert original['scope'] == 'PRODUCTION_MAIN_REAL_GPIO_CNN_CACHE_ARBITER_BEHAVIORAL_DDR'
        assert d['scope'] == 'Actual RV32 main + real CNN + GPIO, behavioral DDR raw INT8 check'
        assert all(d[k] == v for k,v in original.items() if k != 'scope'), 'raw embedding result differs from summary'
        actual = bytes.fromhex(d['raw128_hex'])
        expected = R/'update/evidence/wire_registered_ai_test_center_expected_output128.bin'
        assert len(actual) == 128 and actual == expected.read_bytes()
        assert hashlib.sha256(actual).hexdigest() == a.bind(expected) == d['actual128_sha256']
        independent = a.read('update/evidence/identity_validation.json')
        case = next(c for c in independent['cases'] if c['name'] == 'wire_registered_ai_test_center')
        assert case['output_int8_sha256'] == d['actual128_sha256']
        assert d['cnn_starts'] == 178 and d['output_tensor']['shape'] == [1,1,128]
        assert d['output_tensor']['strides_hwc'] == [128,128,1]
        assert d['raw128_ddr_relative_offset'] == d['output_tensor']['ddr_relative_offset']
        return dict(raw_int8_bytes=128,sha256=d['actual128_sha256'],cnn_starts=178)
    a.check('actual_hardware_CNN_raw128_vs_independent_identity', raw_output)

    def inherited_video():
        d = a.read('video/validation_summary.json')
        assert d['passed'] is True and d['build_tag'] == 'L06_v4_r4'
        historical = {k:v for k,v in d['sources'].items() if k.startswith('extracted/fpga2/firmware/')}
        for n,digest in historical.items():
            frozen = R/'builds/ai_L06_ai_r5/inputs/firmware'/Path(n).name
            assert a.bind(frozen) == digest, 'missing historical cross-end firmware: '+n
        current = {k:v for k,v in d['sources'].items() if k not in historical}
        a.hashes(current); a.hashes(d['evidence_hashes'])
        # Old cross-end checks bind the frozen L06 firmware, while L07 has
        # separate current protocol, GPIO and production joint checks above.
        original_sources = d['sources']
        d['sources'] = current
        inherited_gates = tuple(n for n in legacy.VIDEO_GATES if n != 'cross_end_protocol_review')
        a.gates(d, inherited_gates)
        cross = a.read('video/tests/results/cross_end_review/summary.json')
        assert cross['passed'] is True and len(cross['commands']) == 4
        for n,digest in cross['sources'].items():
            normalized = n.replace('\\','/')
            if normalized in historical:
                assert a.bind(R/'builds/ai_L06_ai_r5/inputs/firmware'/Path(normalized).name) == digest
            else:
                assert a.bind(path(n)) == digest
        d['sources'] = original_sources
        f = a.read('video/builds/video_L06_v4_r4/source_manifest.json')
        assert isinstance(f,list) and len(f) >= 250
        for item in f:
            assert a.bind(path(item['Path'])) == item['SHA256'].lower(), 'video build input changed: '+item['Path']
        constraints = a.read('video/integration/video_preparation.json')['OriginalConstraints']
        assert len(constraints) == 5
        for c in constraints:
            assert a.bind(path(c['Path'], R/'video/integration/video_source')) == c['SHA256'].lower() == c['BaselineSHA256'].lower()
        raw = legacy.routed_timing(a, R/'video/builds/video_L06_v4_r4/phy_1/final_timing.rpt')
        for b in d['bits']:
            p = path(b['path'])
            assert a.bind(p) == b['sha256'].lower() and p.stat().st_size == b['bytes']
        p = R/'rollback/L06/bits/VIDEO_L06.bit'
        assert a.bind(p) == VIDEO_BIT
        artifacts.append(dict(role='VIDEO', path=p.relative_to(R).as_posix(), bytes=p.stat().st_size, sha256=VIDEO_BIT, inherited=True))
        return dict(inherited=True, build='L06_v4_r4', frozen_source_files=len(f), constraints=5, timing=raw)
    a.check('inherited_L06_video_bit_sources_constraints_regression', inherited_video, True)

    def video_current():
        d = a.read('video/integration/results/apps_L07_r1/summary.json')
        assert d['Result'] == 'PASS' and d['ExitCode'] == 0 and d['InputsUnchanged'] is True
        a.hashes(d['Inputs'])
        old = a.read('video/integration/results/apps_L06_v4_r2/summary.json')
        assert d['Count'] == len(d['Passes']) == len(set(d['Passes'])) == 27
        assert set(d['Passes']) == set(old['Passes'])
        return dict(inherited=False, cases=d['Count'], tests=d['Passes'])
    a.check('current_video_apps_L07_r1_Icarus_27', video_current)

    def questa():
        d = a.read(args.questa_summary)
        hashes = d.get('Inputs', d.get('sources', d.get('source_sha256', {})))
        a.hashes(hashes)
        assert any('20261028_dual_board_model_L07' in str(x) or not PureWindowsPath(str(x)).is_absolute() for x in hashes), 'historical-only Questa evidence'
        attempted = d.get('attempted', bool(d.get('Commands', d.get('Command', d.get('commands')))))
        assert attempted is True, 'Questa was not launched'
        complete = d.get('completed', d.get('Result') == 'PASS')
        if complete:
            assert d.get('passed', d.get('Result') == 'PASS') is True
            runs = d['Runs']
            names = [r['Test'] for r in runs]
            assert d['InputsUnchanged'] is True
            assert d['Count'] == len(runs) == len(set(names)) == 20
            assert all(r['Result'] == 'PASS' for r in runs)
            icarus = a.read('video/integration/results/apps_L07_r1/summary.json')
            assert set(names) <= set(icarus['Passes'])
            assert len(d['Commands']) == 22
            return dict(attempted=True, completed=True, full_second_simulator_regression_completed=False, cases=20, tests=names)
        logs = d.get('logs', d.get('log_files', []))
        assert logs, 'failed Questa attempt has no log evidence'
        text = ''
        for item in logs:
            p = path(item); a.bind(p); text += p.read_text(errors='replace')
        assert re.search(r'(?i)(unable to checkout.*licen[cs]e|license checkout failed|no valid.*licen[cs]e|unable to obtain.*licen[cs]e|licen[cs]e.*(not available|not found|expired)|vsim-3170)', text), 'failure is not an identified license limitation'
        limitations.append('Current Questa launch could not obtain a license; second-simulator execution is NOT passed or completed.')
        return dict(attempted=True, completed=False, passed=False, accepted_license_limitation=True, full_second_simulator_regression_completed=False)
    a.check('current_Questa_attempt_or_explicit_license_limit', questa)

    def td():
        b = R/BUILD
        m = a.read(b/'input_manifest.json'); a.hashes(m['sources'], b/'inputs')
        assert m['bram_kib'] == 32 and m['cnn_capacity']['model_sha256'] == MODEL
        assert m['cnn_capacity']['model_max_k'] == 1152 <= m['cnn_capacity']['rtl_max_k']
        origin = a.read(b/'origin_manifest.json')
        assert origin['passed'] is True and origin['input_manifest_sha256'] == a.bind(b/'input_manifest.json')
        a.hashes(origin['origin_sources'], R/'extracted/fpga2')
        assert origin['origin_sources'] == m['origin_sources']
        assert a.bind(b/'inputs/build/core/firmware.hex') == FW
        frozen = a.read(b/'inputs/build/core/build.json')
        assert frozen['firmware_hex_sha256'] == FW
        a.hashes(frozen['sources'], R/'extracted/fpga2/firmware')
        a.hashes(frozen['sources'], b/'inputs/firmware')
        report = a.read(b/'sta_signoff.json')
        metrics = legacy.timing(report); raw = legacy.routed_timing(a,b/'phy_1/final_timing.rpt')
        assert all(metrics[k] == raw[k] for k in metrics), 'raw STA differs from signoff JSON'
        strip = lambda t: re.sub(r'^Generated\s*:.*$', '', t, flags=re.M)
        exported = b/'phy_1/camera_to_dsi_display_pr.timing'; a.bind(exported)
        assert strip((b/'phy_1/final_timing.rpt').read_text()) == strip(exported.read_text())
        old = R/'builds/ai_L06_ai_r5/inputs'
        constraints = ['fpga/xt_vision/td_project/camera_to_dsi_display.sdc','fpga/xt_vision/user_source/constraints_source/pin.adc','fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc','fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc']
        for n in constraints:
            assert a.bind(b/'inputs'/n) == a.bind(old/n), 'original AI constraint changed: '+n
        adc = b/'inputs'/constraints[1]
        matches = re.findall(r'set_pin_assignment\s+\{\s*(\S+)\s*\}\s*\{[^}]*LOCATION\s*=\s*(\S+?);', adc.read_text())
        pins = dict(matches)
        assert len(matches) == len(pins) and len(set(pins.values())) == len(pins)
        assert all(pins.get(k) == v for k,v in m['physical_pins'].items())
        text = (b/'audit/console.log').read_text(errors='replace'); a.bind(b/'audit/console.log')
        for label in ['REQ','ACK','HOST_UART','CALIB','GPIO_REQ']+['GPIO_DATA'+str(i) for i in range(8)]:
            assert re.search('COUNT_'+label+'_1=1',text) and re.search('COUNT_'+label+'_2=1',text), 'missing CDC stages '+label
            p = b/'audit'/(label+'.timing'); a.bind(p)
            assert 'Slack' in p.read_text(errors='replace') and 'No path' not in p.read_text(errors='replace')
        review = a.read('update/evidence/TD_L07_ai_r3_delta.json')
        assert review['passed'] is True and review['build'] == 'L07_ai_r3' and review['baseline'] == 'L06_ai_r5'
        assert len(review['logs']) == 2 and len(review['constraints']) == 4
        now = {}
        for entry in review['logs']:
            rel = entry['log']
            assert rel in {'syn_1/console.log','phy_1/console.log'}
            current_log, baseline_log = b/rel, R/'builds/ai_L06_ai_r5'/rel
            assert a.bind(current_log) == entry['current_sha256']
            assert a.bind(baseline_log) == entry['baseline_sha256']
            extract = lambda p: [line.strip() for line in p.read_text(errors='replace').splitlines() if re.search(r'WARNING:',line)]
            current_lines, baseline_lines = extract(current_log), extract(baseline_log)
            assert collections.Counter(current_lines) == collections.Counter(baseline_lines), 'new or changed TD warning'
            assert collections.Counter(current_lines) == collections.Counter(entry['warnings'])
            assert len(current_lines) == entry['count'] and entry['new_warnings'] == entry['removed_warnings'] == []
            now[rel] = len(current_lines)
        for entry in review['constraints']:
            assert entry['unchanged'] is True
            assert a.bind(b/'inputs'/entry['path']) == a.bind(old/entry['path']) == entry['sha256']
        bit = b/'phy_1/camera_to_dsi_display.bit'
        assert a.bind(bit) == report['bit_sha256'] and bit.stat().st_size > 100000
        assert path(report['bit']) == bit.resolve()
        artifacts.append(dict(role='AI',path=bit.relative_to(R).as_posix(), bytes=bit.stat().st_size,sha256=sha(bit),inherited=False))
        return dict(build='L07_ai_r3',timing=metrics,pins=len(pins),warnings=now)
    a.check('final_TD_L07_ai_r3_origins_pins_CDC_constraints_warnings_bit',td)

    def rollback():
        folder = R/'rollback/L06'
        copied = a.read(folder/'manifest_L07_copy.json')
        original = a.read(folder/'manifest.json')
        assert copied['status'] == 'UNCHANGED_L06_ROLLBACK_FILES' and copied['model_abi'] == 4
        listed = {x['file']:x for x in original['artifacts']}
        for item in copied['files']:
            p = folder/item['file']
            assert a.bind(p) == item['sha256'] and p.stat().st_size == item['bytes']
            if item['file'] in listed:
                assert listed[item['file']]['sha256'] == item['sha256']
        assert {'bits/VIDEO_L06.bit','bits/AI_L06.bit','model/model.bfb','host/model_flash.py','config/flash_partition.json'} <= {x['file'] for x in copied['files']}
        return dict(files=len(copied['files']), downgrade_board_validated=False)
    a.check('preserved_L06_rollback_integrity_only', rollback, True)

    passed = all(c['passed'] for c in a.checks)
    result = dict(status='OFFLINE_L07_PAIRED_CANDIDATE_PENDING_BOARD' if passed else 'INCOMPLETE_DO_NOT_PROGRAM', qualified_for_test_bit_delivery=passed, board_verified=False,
        generated_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(), firmware_hex_sha256=FW,model_sha256=MODEL,build=BUILD,
        checks=a.checks,artifacts=artifacts if passed else [],evidence_hashes=a.evidence,qualifier_sha256=sha(Path(__file__)),limitations=limitations)
    out=R/'qualification';out.mkdir(exist_ok=True)
    (out/'L07_summary.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    for c in a.checks: print(('PASS ' if c['passed'] else 'FAIL ')+c['name']+': '+str(c['detail']))
    print(result['status'])
    return 0 if passed else 1

if __name__ == '__main__':
    raise SystemExit(main())
