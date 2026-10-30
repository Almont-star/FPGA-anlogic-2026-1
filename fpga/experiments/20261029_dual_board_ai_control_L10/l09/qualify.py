"""Fail-closed offline SRAM-candidate qualification, never physical speed acceptance."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
MODEL = 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66'
BUILD = ROOT / 'builds/ai_L09_fused_r1'
SYSTEM = ROOT / 'tests/l09/L09_system_r1'
WORK = SYSTEM / 'w'
checks, details, evidence = {}, {}, {}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def path(name, base=ROOT):
    name = Path(name)
    return name if name.is_absolute() else base / name


def match(mapping, base=ROOT):
    return bool(mapping) and all(path(p, base).is_file() and sha(path(p, base)) == digest.lower()
                                 for p, digest in mapping.items())


def record(name):
    p = path(name)
    data = load(p)
    evidence[str(name)] = sha(p)
    return data


def gate(name, action):
    try:
        checks[name] = bool(action())
    except (OSError, ValueError, TypeError, KeyError, AttributeError, AssertionError) as error:
        checks[name] = False
        details[name] = str(error)


def baseline():
    data = record('BASELINE_L08.json')
    base = Path(data['baseline'])
    changed = [p for p, item in data['files'].items()
               if not (base / p).is_file() or sha(base / p) != item['sha256']]
    details['L08_changed_files'] = changed
    inventory = {p.relative_to(base).as_posix() for p in base.rglob('*')
                 if p.is_file() and '__pycache__' not in p.parts}
    details['L08_added_files'] = sorted(inventory - set(data['files']))
    return (not changed and inventory == set(data['files']) and len(data['files']) >= 1700
            and sha(ROOT / 'ai_model/model.bfb') == MODEL)


def protected_sources():
    data = load(ROOT / 'BASELINE_L08.json')
    changed = [p for p in data['copied_files']
               if p.startswith(('extracted/fpga2/firmware/', 'extracted/fpga2/fpga/',
                                'extracted/fpga2/third_party/', 'video/'))
               and (not (ROOT / p).is_file() or sha(ROOT / p) != data['files'][p]['sha256'])]
    details['production_source_changes'] = changed
    allowed = {'extracted/fpga2/firmware/pipeline.c',
               'extracted/fpga2/firmware/l08_preprocess.c'}
    return set(changed) == allowed


def firmware():
    data = record('ai_model/build/build.json')
    stack = record('ai_model/build/stack_audit.json')
    details['firmware'] = {k: data[k] for k in ('binary_bytes', 'firmware_bss_bytes',
        'reserved_stack_bytes', 'conservative_stack_bound', 'fused_preprocess')}
    return (data['abi'] == 5 and data['fused_preprocess'] is True and data['bram_words'] == 8192
            and data['reserved_stack_bytes'] == 8192 and data['firmware_bss_bytes'] < 0x6000
            and data['binary_bytes'] < 0x6000 and match(data['sources'], ROOT / 'extracted/fpga2/firmware')
            and match(data['build_inputs'])
            and sha(ROOT / 'ai_model/build/firmware.hex') == data['firmware_hex_sha256']
            and sha(ROOT / 'ai_model/build/stack_audit.json') == data['stack_audit_sha256']
            and stack['status'] == 'PASS_CONSERVATIVE_STATIC_BOUND'
            and stack['main_worst_case_bytes'] == data['conservative_stack_bound'] <= 8192
            and stack['elf_sha256'] == sha(ROOT / 'ai_model/build/firmware.elf')
            and stack['firmware_bin_sha256'] == sha(ROOT / 'ai_model/build/firmware.bin'))


def math():
    data = record('tests/l09/math.json')
    return (data['passed'] and data['status'] == 'PASS' and data['exhaustive_quantize_cases'] == 256
            and data['exhaustive_sum_cases'] == 1021 and match(data['source_sha256'])
            and match(data['baseline_source_sha256']) and match(data['candidate_source_sha256']))


def numerical():
    data = record('tests/l09/numerical.json')
    compiled = {x['name']: x['cases'] for x in data['compiled_math_cases']}
    return (data['passed'] and data['status'] == 'PASS' and data['inputs_unchanged']
            and data['input_sha256_before'] == data['input_sha256_after']
            and match(data['input_sha256_after']) and len(data['detector_cases']) == 312
            and len(data['pipeline_cases']) == 12 and len(data['diagnostic384_cases']) == 6
            and compiled.get('uint8_values') == 256 and compiled.get('four_pixel_sums') == 1021
            and data['compared_result_words'] == list(range(32))
            and not data['excluded_timing_word_indices'] and not data['serial_opened'])


def host():
    data = record('tests/l09/host_performance.json')
    return (data['status'] == 'PASS' and data['tests'] >= 20 and not data['failures']
            and not data['errors'] and not data['serial_opened'] and match(data['source_sha256']))


def system():
    data = record('tests/l09/system_regressions.json')
    frozen = record('tests/l09/L09_system_r1/input_manifest.json')
    executions = data['executions']
    artifacts = data['artifacts']
    driver = 'l09/run_regressions.py'
    original_driver = '31cea997bcf3a1b1c12476dfbf91ac3f05f07b9ccb53fb9ef147a1f033890e9a'
    retry_driver = 'cede5d4728bf7af1a84757e0e075a7fbc88f1c2f61897e6d9b1acc8f78a7101f'
    driver_ok = (frozen['source_sha256'][driver] == original_driver
                 and sha(ROOT / driver) == retry_driver
                 and all(x['driver']['path'] == driver and x['driver']['sha256'] == retry_driver
                         for x in executions))
    details['diagnostic_driver_revision'] = {
        'original_sha256': original_driver, 'executed_retry_sha256': retry_driver,
        'reason': 'Reviewed retry-only orchestration change after sandbox GCC launch failure; frozen validators, firmware and DLLs unchanged.'}
    archives = sorted((SYSTEM / 'failed_attempts').glob('*/archive.json'))
    archive_ok = bool(archives)
    for item in archives:
        archived = record(str(item))
        archive_ok = archive_ok and all(sha(ROOT / p['path']) == p['sha256'] for p in archived['preserved'])
    details['preserved_failed_attempts'] = [str(p.relative_to(ROOT)) for p in archives]
    details['system_executions'] = [{k: x.get(k) for k in ('stage', 'status', 'exitcode', 'wall_seconds')}
                                     for x in executions]
    return (data['status'] == 'PASS' and data['passed'] and match(data['source_sha256'])
            and driver_ok and archive_ok
            and match({p: h for p, h in frozen['source_sha256'].items() if p != driver})
            and match(frozen['frozen_sha256'], SYSTEM)
            and match(frozen['external_inputs']) and len(executions) >= 5
            and {'identity', 'wire', 'joint', 'timeout', 'flash'} <= {x['stage'] for x in executions}
            and all(x['status'] == 'PASS' and x['exitcode'] == 0 for x in executions)
            and all(sha(ROOT / x['input_manifest']['path']) == x['input_manifest']['sha256']
                    and sha(ROOT / x['log']['path']) == x['log']['sha256'] for x in executions)
            and all(sha(ROOT / x['path']) == x['sha256'] for x in artifacts)
            and data['firmware']['sha256'] == sha(ROOT / 'ai_model/build/firmware.hex'))


def identity_wire():
    identity = record(str(WORK / 'update/evidence/identity_validation.json'))
    wire = record('tests/ai_model_wire.json')
    return (identity['status'] == 'PASS' and not identity['validation_failures']
            and len(identity['cases']) == len(identity['negative_validation']) == 20
            and all(x['reference']['layers'] == 97 and x['abi5_identity_path_matches']
                    for x in identity['cases'])
            and identity['integrated_bundle_sha256'] == MODEL and match(identity['inputs'], WORK)
            and wire['passed'] and wire['roi_pillow_exact_images'] == 260 and len(wire['cases']) == 12
            and wire['model_sha256'] == MODEL
            and sha(ROOT / 'tests/ai_model_wire.json') == sha(WORK / 'tests/ai_model_wire.json')
            and wire['native_build']['dll_sha256'] == sha(ROOT / 'ai_model/l08_fused.dll'))


def joint(timeout=False):
    tag = 'L09_timeout_r1' if timeout else 'L09_fused_r1'
    folder = WORK / ('tests/production_joint_' + tag)
    data = record(str(folder / 'summary.json'))
    ok = (data['passed'] and match(data['source_sha256'], WORK)
          and sha(folder / 'firmware.hex') == sha(ROOT / 'ai_model/build/firmware.hex'))
    if timeout:
        return ok and data['real_deadline_pass'] and data['inference_cycles'] >= 1400000000
    profile = record('tests/l09/L09_system_r1/joint_profile.json')
    return (ok and data['cnn_starts'] == 178 and all(data[x] for x in ('replay_duplicate_pass',
        'same_id_crc_conflict_pass', 'stale_host_image_pass', 'reset_absent_flash_pass', 'corrupted_model_pass'))
        and profile['passed'] and profile['fused'] and len(profile['rv32_input_crc32']) == 2)


def flash():
    data = record(str(WORK / 'tests/flash_boot_L09_fused_r1/summary.json'))
    return (data['passed'] and len(data['cases']) == 4
            and all(x['passed'] and x['no_spi_writes'] for x in data['cases'])
            and match(data['source_sha256'], WORK) and data['model_sha256'] == MODEL
            and data['firmware_hex_sha256'] == sha(ROOT / 'ai_model/build/firmware.hex'))


def routed_ai():
    data = record('builds/ai_L09_fused_r1/sta_signoff.json')
    frozen = record('builds/ai_L09_fused_r1/input_manifest.json')
    details['timing'] = {k: data[k] for k in ('setup_ns', 'hold_ns', 'coverage_percent',
                                            'TNS_ns', 'violation_endpoints', 'corners')}
    return (data['passed'] and data['board_accepted'] is False and data['setup_ns'] >= .100
            and data['hold_ns'] >= .020 and data['coverage_percent'] >= 95
            and data['TNS_ns'] == data['violation_endpoints'] == 0
            and set(data['corners']) == {'Slow', 'Fast'} and sha(data['bit']) == data['bit_sha256']
            and match(frozen['origin_sources'], ROOT / 'extracted/fpga2')
            and match(frozen['sources'], BUILD / 'inputs')
            and sha(BUILD / 'inputs/build/core/firmware.hex') == sha(ROOT / 'ai_model/build/firmware.hex'))


def build_review():
    data = record('tests/l09/build_review.json')
    details['resources'] = data['candidate']['resources']
    return (data['resources_within_capacity'] and len(data['candidate']['resources']) == 7
            and match(data['source_sha256']) and data['script_sha256'] == sha(ROOT / 'l09/build_report.py'))


def simulation_profile():
    data = record('tests/l09/rtl_profile_comparison.json')
    return (data['samples_per_variant'] == 1 and not data['physical_speedup_qualified']
            and match(data['source_sha256']) and data['candidate']['record']['fused']
            and not data['candidate']['record']['fault'])


def reuse_video():
    base = Path(load(ROOT / 'BASELINE_L08.json')['baseline'])
    manifest_path = base / 'deliveries/L08_candidate_20261029/manifest.json'
    manifest = record(str(manifest_path))
    bits = {}
    for name in ('AI_L08.bit', 'VIDEO_L08.bit', 'VIDEO_L08_compress.bit'):
        relative = 'bits/' + name
        p = manifest_path.parent / relative
        bits[name] = {'path': str(p), 'sha256': sha(p), 'bytes': p.stat().st_size}
        assert bits[name]['sha256'] == manifest['files'][relative]['sha256']
    details['rollback_and_reused_video_bits'] = bits
    return manifest['model_sha256'] == MODEL and not manifest['model_flash_rewrite_required']


def main():
    for name, action in [('L08_immutable', baseline), ('hardware_and_video_unchanged', protected_sources),
                         ('firmware_32K_8K_stack', firmware), ('exhaustive_integer_math', math),
                         ('frozen_L08_full_numerical_equivalence', numerical), ('host_software_ABA_tests', host),
                         ('fresh_system_execution_and_sources', system), ('identity_layers_and_wire', identity_wire),
                         ('real_GPIO_CPU_CNN_and_input_CRC', joint), ('real_timeout', lambda: joint(True)),
                         ('SPI_boot_no_writes', flash), ('AI_routed_STA_CDC_and_bit', routed_ai),
                         ('resources_and_warning_review', build_review), ('fixed_input_simulated_profile', simulation_profile),
                         ('L08_rollback_and_video_hashes', reuse_video)]:
        gate(name, action)
    anchors = [ROOT / name for name in (
        'host/performance.py', 'host/model_flash.py', 'config/flash_partition.json',
        'ai_model/build/firmware.hex', 'ai_model/model.bfb', 'ai_model/l06_native.dll',
        'ai_model/l08_fused.dll', 'builds/ai_L09_fused_r1/phy_1/camera_to_dsi_display.bit')]
    for item in details.get('rollback_and_reused_video_bits', {}).values():
        anchors.append(Path(item['path']))
    anchors.extend((ROOT / 'extracted/fpga2/firmware').glob('*.[ch]'))
    report = {'schema': 1, 'candidate': 'L09_FUSED_ROWS_SRAM_TEST_ONLY',
              'generated_utc': datetime.now(timezone.utc).isoformat(),
              'offline_qualified_for_sram_test': all(checks.values()), 'checks': checks, 'details': details,
              'selected_variant': 'fused_rows', 'model_sha256': MODEL, 'model_abi': 5,
              'model_flash_rewrite_required': False, 'model_flash_written': False,
              'video': 'UNCHANGED_REUSE_L08', 'physical_speedup_qualified': False,
              'final_release_qualified': False, 'L09_actual_programming': 'NOT_PERFORMED',
              'physical_ABA_30_samples_per_scene': 'NOT_RUN', 'physical_10min_acceptance': 'NOT_RUN',
              'full_physical_CDC_MTBF_signoff': False,
              'limitations': ['Offline qualification only permits a controlled SRAM test.',
                              'Single initial board sample is L08, not L09 speed evidence.',
                              'Behavioral DDR/SPI and native math are not physical board proof.',
                              'Inherited timing warnings/coverage gaps remain; not warning-free.'],
              'evidence_sha256': evidence,
              'qualified_artifact_sha256': {str(p): sha(p) for p in anchors if p.is_file()},
              'auditor_sha256': sha(Path(__file__))}
    output = ROOT / 'qualification/L09_summary.json'
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    for name, passed in checks.items():
        print(('PASS ' if passed else 'FAIL ') + name +
              (': ' + details[name] if isinstance(details.get(name), str) else ''))
    print(output)
    return 0 if all(checks.values()) else 1


if __name__ == '__main__':
    raise SystemExit(main())
