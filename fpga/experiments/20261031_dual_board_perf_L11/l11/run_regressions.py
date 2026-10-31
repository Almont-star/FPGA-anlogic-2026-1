"""Fresh L11 regressions in a frozen workspace; no TD, serial or board access.

prepare only inspects inputs. run requires the explicit --stable-inputs gate.
The unchanged identity/wire validators run first; joint/timeout follow in
parallel, and SPI boot reuses the freshly generated joint RTL.
"""
from pathlib import Path
import argparse
import concurrent.futures
import ctypes as C
import datetime as dt
import hashlib
import json
import os
import re
import runpy
import shutil
import struct
import subprocess
import sys
import time
import zlib

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'tests/l11'
RUN = OUT / 'L11_system_r1'
WORK = RUN / 'w'
SUMMARY = OUT / 'system_regressions.json'
FW_HASH = '78af0c2f46c4f78eceddc0749f91f1765006289adb5fe2cf615f0eebc7b0228c'
JOINT = 'L11_rows_r1'
TIMEOUT = 'L11_timeout_r1'
GCC = Path('C:/Program Files/mingw64/bin/gcc.exe')
ZIG = Path('C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe')
VT = ROOT.parent / '20261025_dual_board_full_L06/extracted/fpga2/build/validation_tools/verilator_5_040/ucrt64'
RTL_NAMES = ['bface_soc.v', 'bf_uart.v', 'bf_cache.v', 'bf_line_arbiter.v',
             'bf_cnn_accel.v', 'bf_requant_pipe.v', 'bf_accel_mem.v', 'l06_link.v',
             'l06_gpio_byte_rx.v', 'image_frame_rx.v', 'l06_spi.v']


def utc():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def read(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_suffix(path.suffix + '.tmp')
    temp.write_text(json.dumps(value, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    temp.replace(path)


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def relative(path):
    return Path(path).resolve().relative_to(ROOT).as_posix()


def local(base, name):
    path = (base / name.replace('\\', '/')).resolve()
    require(path.is_relative_to(base.resolve()), 'manifest path escapes root: ' + name)
    return path


def check_bindings(base, bindings):
    for name, digest in bindings.items():
        require(sha(local(base, name)) == digest, 'input drift: ' + str(base / name))


def artifact(path):
    return {'path': relative(path), 'sha256': sha(path)}


def inputs():
    files = set()
    for folder in ('extracted/fpga2/firmware', 'incoming/fpga2/firmware'):
        files.update(p for p in (ROOT / folder).iterdir() if p.is_file())
    files.update(ROOT / 'extracted/fpga2/fpga/rtl' / n for n in RTL_NAMES)
    files.add(ROOT / 'extracted/fpga2/third_party/picorv32/picorv32.v')
    for pattern in ('ai_model/wire_*.npy', 'extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors/*.png'):
        files.update(ROOT.glob(pattern))
    names = ['update/validate_identity.py', 'update/validate_wire.py',
             'scripts/run_production_joint.py', 'scripts/run_flash_boot.py',
             'tests/hardware/l06_joint_top.template.v', 'tests/hardware/l06_production_joint.cpp',
             'tests/hardware/l06_production_timeout.cpp', 'tests/hardware/l06_flash_boot.cpp',
             'host/result_protocol.py', 'config/flash_partition.json',
             'extracted/fpga2/tools/model_pack.py', 'ai_model/native_cnn.c',
             'ai_model/native_entry.c', 'ai_model/identity.qnet', 'ai_model/model.bfb',
             'incoming/fpga2/deploy/model.bfb', 'ai_model/build/firmware.hex',
             'ai_model/build/build.json', 'ai_model/build/firmware.elf',
             'ai_model/build/firmware.bin', 'ai_model/build/stack_audit.json',
             'ai_model/l06_native.dll', 'ai_model/l08_fused.dll',
             'ai_model/native_build.json', 'ai_model/native_fused_build.json',
             'l11/run_regressions.py', 'host/network_performance.py', 'host/performance.py', 'host/model_flash.py']
    files.update(ROOT / n for n in names)
    meta = read(ROOT / 'ai_model/build/build.json')
    files.update(local(ROOT, n) for n in meta.get('build_inputs', {}))
    for name in ('native_build.json', 'native_fused_build.json'):
        files.update(local(ROOT, n) for n in read(ROOT / 'ai_model' / name)['sources'])
    return sorted(files)


def verify_builds():
    fw = read(ROOT / 'ai_model/build/build.json')
    require(fw['fused_preprocess'] is True, 'L09 firmware must select fused=true')
    require(sha(ROOT / 'ai_model/build/firmware.hex') == fw['firmware_hex_sha256'] == FW_HASH,
            'firmware is not the user-frozen L09 artifact')
    check_bindings(ROOT / 'extracted/fpga2/firmware', fw['sources'])
    check_bindings(ROOT, fw.get('build_inputs', {}))
    require(fw['firmware_bss_bytes'] < 24576 and fw['reserved_stack_bytes'] == 8192,
            'firmware memory/stack limits')
    require(sha(ROOT / 'ai_model/build/stack_audit.json') == fw['stack_audit_sha256'], 'stack report hash')
    stack = read(ROOT / 'ai_model/build/stack_audit.json')
    require(stack['elf_sha256'] == sha(ROOT / 'ai_model/build/firmware.elf'), 'ELF hash')
    require(stack['firmware_bin_sha256'] == sha(ROOT / 'ai_model/build/firmware.bin'), 'binary hash')
    for name, dll, fused in [('native_build.json', 'l06_native.dll', False),
                             ('native_fused_build.json', 'l08_fused.dll', True)]:
        native = read(ROOT / 'ai_model' / name)
        check_bindings(ROOT, native['sources'])
        require(native['dll_sha256'] == sha(ROOT / 'ai_model' / dll), 'stale DLL ' + dll)
        require('-DL08_FUSED_PREPROCESS=' + str(int(fused)) in native['command'], 'native fusion option')
    return fw


def freeze():
    require(not RUN.exists(), 'fresh run directory already exists; no resume or inherited PASS')
    for directory in (ROOT / ('tests/production_joint_' + JOINT),
                      ROOT / ('tests/production_joint_' + TIMEOUT), ROOT / ('tests/flash_boot_' + JOINT)):
        require(not directory.exists(), 'fresh output tag already exists: ' + str(directory))
    fw = verify_builds()
    source = {relative(p): sha(p) for p in inputs()}
    WORK.mkdir(parents=True)
    for name in source:
        dest = WORK / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / name, dest)
    # Validators hardcode l06_native.dll. In this private workspace that alias
    # points to the selected fused DLL; the reference keeps a distinct name.
    shutil.copy2(WORK / 'ai_model/l06_native.dll', WORK / 'ai_model/l09_reference.dll')
    shutil.copy2(WORK / 'ai_model/l08_fused.dll', WORK / 'ai_model/l06_native.dll')
    shutil.copy2(WORK / 'ai_model/native_fused_build.json', WORK / 'ai_model/native_build.json')
    legacy = ROOT.parent / '20261025_dual_board_full_L06/ai_model/model.bfb'
    legacy_copy = RUN / '20261025_dual_board_full_L06/ai_model/model.bfb'
    legacy_copy.parent.mkdir(parents=True)
    shutil.copy2(legacy, legacy_copy)
    golden = ROOT.parent / '20261029_dual_board_ux_perf_L08/tests/ai_model_wire.json'
    shutil.copy2(golden, RUN / 'golden_wire_L08.json')
    check_bindings(ROOT, source)
    frozen = {p.relative_to(RUN).as_posix(): sha(p) for p in WORK.rglob('*') if p.is_file()}
    frozen.update({p.relative_to(RUN).as_posix(): sha(p) for p in (legacy_copy, RUN / 'golden_wire_L08.json')})
    record = {'schema': 1, 'created_utc': utc(), 'source_sha256': source,
              'frozen_sha256': frozen, 'firmware_sha256': FW_HASH, 'fused': True,
              'external_inputs': {str(legacy): sha(legacy), str(golden): sha(golden)},
              'dll_alias': {'ai_model/l06_native.dll': 'selected ai_model/l08_fused.dll',
                            'ai_model/l09_reference.dll': 'original ai_model/l06_native.dll'},
              'firmware': fw}
    write(RUN / 'input_manifest.json', record)
    return record


def stable(manifest):
    check_bindings(RUN, manifest['frozen_sha256'])
    # The orchestrator may gain an explicit diagnostic retry; the frozen copy
    # remains unchanged and each execution binds the actual driver revision.
    check_bindings(ROOT, {n: h for n, h in manifest['source_sha256'].items()
                          if n != 'l11/run_regressions.py'})


def execute(name, command, manifest, timeout=14400):
    stable(manifest)
    start = utc()
    clock = time.monotonic()
    log = RUN / (name + '.log')
    record = {'stage': name, 'command': list(map(str, command)), 'started_utc': start,
              'exitcode': None, 'status': 'RUNNING', 'input_manifest': artifact(RUN / 'input_manifest.json'),
              'driver': artifact(Path(__file__))}
    path = RUN / (name + '_execution.json')
    write(path, record)
    print('START ' + name + ' ' + start, flush=True)
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    try:
        with log.open('w', encoding='utf-8') as stream:
            result = subprocess.run(record['command'], cwd=WORK, env=env, stdout=stream,
                                    stderr=subprocess.STDOUT, timeout=timeout)
        record['exitcode'] = result.returncode
        stable(manifest)
        require(result.returncode == 0, name + ' failed; see ' + str(log))
        record['status'] = 'PASS'
    except Exception as error:
        record['status'] = 'FAIL'
        record['error'] = str(error)
        raise
    finally:
        record.update(finished_utc=utc(), wall_seconds=time.monotonic() - clock, log=artifact(log))
        write(path, record)
        print('END ' + name + ' ' + record['status'], flush=True)
    return record


def legacy_command(script, args):
    # No source edits: override only tool locations in the legacy main globals.
    bootstrap = ('import pathlib,runpy,sys; p=sys.argv[1]; a=sys.argv[2:]; '
                 'n=runpy.run_path(p); g=n["main"].__globals__; '
                 'v=pathlib.Path(' + repr(str(VT)) + '); '
                 'g.update(VT=v,VH=v/"share/verilator/include",ZIG=pathlib.Path(' + repr(str(ZIG)) + ')); '
                 'sys.argv=[p]+a; n["main"]()')
    return [sys.executable, '-B', '-c', bootstrap, str(WORK / script), *args]


def input_crc_checks():
    import numpy as np
    reference = C.CDLL(str(WORK / 'ai_model/l09_reference.dll'))
    fused = C.CDLL(str(WORK / 'ai_model/l06_native.dll'))
    for lib in (reference, fused):
        for name in ('l06_letterbox', 'l08_detector_reference', 'l08_detector_input', 'l07_fixed_roi'):
            getattr(lib, name).argtypes = [C.c_void_p, C.c_void_p]
    cases = []
    rng = np.random.default_rng(20261029)
    wires = []
    for i in range(300):
        wire = rng.integers(0, 256, (90, 160, 3), dtype=np.uint8)
        if i == 0: wire.fill(0)
        if i == 1: wire.fill(255)
        if i == 2: wire = ((np.indices(wire.shape).sum(axis=0) % 2) * 255).astype('uint8')
        if i == 3: wire = np.broadcast_to(np.arange(160, dtype='uint8')[None, :, None], wire.shape).copy()
        if i == 4:
            wire.fill(0); wire[0] = 255; wire[-1] = 255; wire[:, 0] = 255; wire[:, -1] = 255
        wires.append(('synthetic_' + str(i), wire))
    wires.extend((p.stem[5:], np.ascontiguousarray(np.load(p), dtype='uint8'))
                 for p in sorted((WORK / 'ai_model').glob('wire_*.npy')))
    for name, wire in wires:
        frame = np.empty((384, 384, 3), 'uint8')
        a = np.empty((192, 192, 3), 'int8'); b = np.empty_like(a)
        reference.l06_letterbox(wire.ctypes.data, frame.ctypes.data)
        reference.l08_detector_reference(frame.ctypes.data, a.ctypes.data)
        fused.l08_detector_input(wire.ctypes.data, b.ctypes.data)
        require(np.array_equal(a, b), 'detector input bytes differ: ' + name)
        crop = np.empty((112, 112, 3), 'uint8')
        fused.l07_fixed_roi(wire.ctypes.data, crop.ctypes.data)
        q = crop.astype('int16') - 127 - (crop.astype('int16') >> 7)
        cases.append({'name': name, 'wire_crc32': zlib.crc32(wire.tobytes()),
                      'detector_input_crc32': zlib.crc32(b.tobytes()),
                      'detector_input_sha256': hashlib.sha256(b.tobytes()).hexdigest(),
                      'identity_input_crc32': zlib.crc32(q.astype('int8').tobytes())})
    require(len(cases) == 312, 'expected 300 synthetic + 12 wire inputs')
    write(RUN / 'preprocess_inputs.json', {'passed': True, 'cases': cases,
          'compared_bytes': 312 * 192 * 192 * 3,
          'scope': 'reference versus fused byte equality, with CRC32 for RTL input comparison'})


def numerical(manifest):
    execute('identity', [sys.executable, '-B', str(WORK / 'update/validate_identity.py'), '--gcc', str(GCC)], manifest)
    identity = read(WORK / 'update/evidence/identity_validation.json')
    require(identity['status'] == 'PASS' and not identity['validation_failures'], 'identity validation')
    require(len(identity['cases']) == 20 and len(identity['negative_validation']) == 20, 'identity coverage')
    require(all(x['reference']['layers'] == 97 and x['abi5_identity_path_matches'] for x in identity['cases']), '20x97 layers')
    require(all(x['rejected'] for x in identity['negative_validation'] if isinstance(x, dict)), 'negative validation accepted')
    execute('wire', [sys.executable, '-B', str(WORK / 'update/validate_wire.py')], manifest)
    wire_path = WORK / 'tests/ai_model_wire.json'
    wire = read(wire_path); golden = read(RUN / 'golden_wire_L08.json')
    require(wire['passed'] and wire['roi_pillow_exact_images'] == 260 and len(wire['cases']) == 12, 'wire coverage')
    require(wire['model_sha256'] == golden['model_sha256'], 'model changed')
    require(wire['roi_output_hashes'] == golden['roi_output_hashes'], 'ROI bytes changed')
    old = {x['name']: x for x in golden['cases']}
    for case in wire['cases']:
        expected = old[case['name']]
        require(case['code'] == expected['code'] and case['embedding'] == expected['embedding'], 'wire embedding ' + case['name'])
        require(case['wire_sha256'] == expected['wire_sha256'], 'wire input ' + case['name'])
        require(all(x == y for i, (x, y) in enumerate(zip(case['words'], expected['words'])) if i not in (21, 22)),
                'non-timing BFResult bytes changed: ' + case['name'])
    started = utc(); clock = time.monotonic()
    input_crc_checks()
    stable(manifest)
    # Publish exactly once. Joint/timeout then read an immutable wire report.
    shutil.copy2(wire_path, ROOT / 'tests/ai_model_wire.json')
    frozen = {relative(p): sha(p) for p in (wire_path, ROOT / 'tests/ai_model_wire.json',
              WORK / 'update/evidence/identity_validation.json', RUN / 'preprocess_inputs.json')}
    write(RUN / 'numerical_inputs.json', {'passed': True, 'source_sha256': frozen,
          'started_utc': started, 'finished_utc': utc(), 'crc_wall_seconds': time.monotonic() - clock,
          'selected_native_fused': True, 'non_timing_words_equal_L08': True})


def check_numerical():
    record = read(RUN / 'numerical_inputs.json')
    require(record['passed'], 'numerical prerequisites missing')
    check_bindings(ROOT, record['source_sha256'])


def profile_check(folder, manifest):
    path = folder / 'result.json.profile.bin'
    raw = path.read_bytes(); require(len(raw) == 80, 'LPF1 size')
    words = struct.unpack('<20I', raw)
    require(words[:3] == (0x3146504c, 1, 80), 'LPF1 header')
    require(words[3] == 5 and bool(words[3] & 4) == manifest['firmware']['fused_preprocess'],
            'LPF1 must be complete, successful and fused=true, matching build metadata')
    require(words[4] == 0x12345678 and words[6] == 50000000 and words[7] == 1 and words[18:] == (0, 0), 'LPF1 fields')
    require(sum(words[8:15]) <= words[15] + (words[16] << 32), 'LPF1 cycle totals')
    result = read(folder / 'result.json'); packet = bytes.fromhex(result['result_hex'])
    require(words[5] == packet[4], 'profile/result state')
    selected = next(x for x in read(RUN / 'preprocess_inputs.json')['cases'] if x['name'] == 'registered_ai_test_center')
    log = (folder / 'run.log').read_text()
    captures = dict((name, int(crc)) for name, crc in re.findall(r'L09_INPUT_CRC (detector|identity) (\d+) bytes=\d+', log))
    require(captures.get('detector') == selected['detector_input_crc32'], 'RV32 detector input CRC')
    require(captures.get('identity') == selected['identity_input_crc32'], 'RV32 identity input CRC')
    require(struct.unpack_from('<I', packet, 32)[0] == selected['wire_crc32'], 'wire packet input CRC')
    report = {'passed': True, 'raw_hex': raw.hex(), 'words': list(words), 'fused': True,
              'firmware_sha256': FW_HASH, 'rv32_input_crc32': captures,
              'expected_inputs': selected, 'raw_profile': artifact(path)}
    sys.path.insert(0,str(WORK/'host'))
    import network_performance
    network_path=folder/'result.json.network.bin'
    network=network_performance.decode(network_path.read_bytes())
    require(network is not None and network['profile']['raw_hex']==raw.hex(),'atomic network/LPF1 binding')
    require('L11 NETWORK PROFILE PASS' in log,'new CPU-level profile checks missing')
    report['network_extension']=network
    report['network_raw']=artifact(network_path)
    write(RUN / 'joint_profile.json', report)


def simulate(name, tag, manifest, timeout_test=False):
    check_numerical()
    args = ['--tag', tag, '--timeout', '14400']
    if timeout_test: args.append('--timeout-test')
    execute(name, legacy_command('scripts/run_production_joint.py', args), manifest, 18000)
    check_numerical()
    folder = WORK / ('tests/production_joint_' + tag)
    result = read(folder / 'summary.json')
    require(result['passed'] is True, name + ' missing PASS')
    check_bindings(WORK, result['source_sha256'])
    if timeout_test:
        require(result['real_deadline_pass'] and result['cnn_starts'] == 1 and result['inference_cycles'] >= 1400000000, 'real timeout')
    else:
        require(all(result[x] for x in ('replay_duplicate_pass', 'same_id_crc_conflict_pass', 'stale_host_image_pass',
                                       'reset_absent_flash_pass', 'corrupted_model_pass')), 'joint coverage')
        require(result['cnn_starts'] == 178, 'expected 81+97 hardware CNN starts')
        profile_check(folder, manifest)
    publish = ROOT / ('tests/production_joint_' + tag)
    shutil.copytree(folder, publish)
    return folder


def simulations(manifest):
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        joint = pool.submit(simulate, 'joint', JOINT, manifest)
        timeout = pool.submit(simulate, 'timeout', TIMEOUT, manifest, True)
        folder = joint.result()
        check_numerical()
        execute('flash', legacy_command('scripts/run_flash_boot.py', ['--tag', JOINT, '--rtl-dir', str(folder), '--timeout', '14400']), manifest, 20000)
        result = read(WORK / ('tests/flash_boot_' + JOINT + '/summary.json'))
        require(result['passed'] and len(result['cases']) == 4, 'SPI four cases')
        require({x['scenario'] for x in result['cases']} == {'valid', 'bad_header', 'bad_payload', 'unknown'}, 'SPI scenarios')
        require(all(x['passed'] and x['no_spi_writes'] for x in result['cases']), 'SPI writes or failure')
        check_bindings(WORK, result['source_sha256'])
        shutil.copytree(WORK / ('tests/flash_boot_' + JOINT), ROOT / ('tests/flash_boot_' + JOINT))
        timeout.result()


def summary(status, manifest=None, error=None):
    stages = [read(p) for p in sorted(RUN.glob('*_execution.json'))] if RUN.exists() else []
    reports = [p for p in [RUN / 'input_manifest.json', RUN / 'numerical_inputs.json',
               RUN / 'preprocess_inputs.json', RUN / 'joint_profile.json',
               WORK / 'update/evidence/identity_validation.json', WORK / 'tests/ai_model_wire.json',
               WORK / ('tests/production_joint_' + JOINT + '/summary.json'),
               WORK / ('tests/production_joint_' + TIMEOUT + '/summary.json'),
               WORK / ('tests/flash_boot_' + JOINT + '/summary.json')] if p.is_file()]
    value = {'schema': 1, 'status': status, 'passed': status == 'PASS', 'updated_utc': utc(),
             'tags': {'joint': JOINT, 'timeout': TIMEOUT, 'flash': JOINT},
             'firmware': {'path': 'ai_model/build/firmware.hex', 'sha256': FW_HASH, 'fused': True},
             'source_sha256': {**manifest['source_sha256'], 'l11/run_regressions.py': sha(Path(__file__))} if manifest else {},
             'executions': stages, 'artifacts': [artifact(p) for p in reports],
             'limitations': ['Behavioral DDR/SPI, no physical board, serial or TD execution.',
                             'Not camera accuracy, physical DDR timing or 30-sample performance qualification.',
                             'Identity/wire used a frozen private workspace; selected fused DLL is aliased there only.']}
    if error: value['error'] = str(error)
    write(SUMMARY, value)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stage', choices=('prepare', 'run', 'numerical', 'simulations', 'status'), nargs='?', default='prepare')
    parser.add_argument('--stable-inputs', action='store_true', help='Only after the user final firmware/DLL stable signal')
    parser.add_argument('--retry-failed', action='store_true', help='Archive a failed numerical attempt; reuse unchanged frozen inputs only before simulations')
    args = parser.parse_args()
    if args.stage == 'status':
        print(json.dumps(read(SUMMARY), indent=2)); return
    if args.stage == 'prepare':
        findings = []
        try: verify_builds()
        except Exception as error: findings.append(str(error))
        report = {'status': 'PREPARED_NOT_RUN', 'passed': False, 'created_utc': utc(),
                  'tags': {'joint': JOINT, 'timeout': TIMEOUT, 'flash': JOINT},
                  'findings': findings, 'runner': artifact(Path(__file__)),
                  'harness_changes': ['First detector/identity CNN start records actual DDR input CRC32.',
                                      'Joint rejects LPF1 fused=false. Driver independently checks against build metadata.'],
                  'execution_order': ['identity 20x97 + 20 validation cases', 'wire 260 ROI + 12 full pipeline',
                                      'freeze wire report', 'joint and timeout in parallel', 'SPI four cases after joint'],
                  'tools': {str(p): p.is_file() for p in (GCC, ZIG, VT / 'bin/verilator_bin.exe')}}
        write(OUT / 'runner_preparation.json', report)
        print(json.dumps(report, indent=2)); return
    require(args.stable_inputs, 'Explicit --stable-inputs required; prepare never runs regressions')
    manifest = None
    try:
        if args.retry_failed:
            require(args.stage in ('run', 'numerical'), 'retry only supports numerical prerequisites')
            require(read(SUMMARY)['status'] == 'FAIL', 'retry requires a recorded failure')
            require(not list((WORK / 'tests').glob('production_joint_*')), 'retry forbidden after joint/timeout outputs exist')
            require(not (RUN / 'numerical_inputs.json').exists(), 'completed wire report must not be rewritten')
            manifest = read(RUN / 'input_manifest.json')
            stable(manifest)
            archive = RUN / 'failed_attempts' / dt.datetime.now(dt.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
            archive.mkdir(parents=True)
            prior = [SUMMARY, *RUN.glob('*_execution.json'), *RUN.glob('*.log')]
            for path in prior:
                shutil.copy2(path, archive / path.name)
            write(archive / 'archive.json', {'reason': 'Explicit diagnostic retry; prior Windows GCC launch failed',
                  'preserved': [artifact(archive / p.name) for p in prior],
                  'frozen_input_manifest': artifact(RUN / 'input_manifest.json'),
                  'retry_driver': artifact(Path(__file__))})
        else:
            manifest = freeze() if args.stage in ('run', 'numerical') else read(RUN / 'input_manifest.json')
        summary('RUNNING', manifest)
        if args.stage in ('run', 'numerical'):
            numerical(manifest)
            summary('NUMERICAL_PASS_SIMULATIONS_PENDING', manifest)
        if args.stage in ('run', 'simulations'):
            simulations(manifest)
            stable(manifest); check_numerical()
            summary('PASS', manifest)
    except Exception as error:
        summary('FAIL', manifest, error)
        raise


if __name__ == '__main__':
    main()
