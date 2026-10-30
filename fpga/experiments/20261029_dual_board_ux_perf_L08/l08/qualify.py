"""Fail-closed L08 evidence audit. Offline qualification is not board acceptance."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
MODEL = 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66'
ALLOWED = set('''extracted/fpga2/firmware/main.c
extracted/fpga2/firmware/pipeline.c
ai_model/audit_stack.py
ai_model/build_firmware.py
ai_model/build_native.py
ai_model/native_build.json
video/validation_summary.json
video/integration/build_frozen_video.ps1
video/integration/video_image.sdc
video/rtl/cnn_result_rx.v
video/rtl/cnn_roi_overlay.v
video/rtl/image_frame_tx.v
video/scripts/audit_candidate.py
video/scripts/run_video_protocol.py
video/scripts/video_cdc_policy.json
video/tests/tb_video_overlay_v4.v
video/tests/tb_video_result_v4.v
video/tests/tb_video_transaction_v4.v
video/integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v
tests/ai_model_wire.json
tests/hardware/l06_production_joint.cpp'''.splitlines())

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def load(p):
    return json.loads(Path(p).read_text(encoding='utf-8-sig'))

def resolve(p, base=ROOT):
    p = Path(p)
    return p if p.is_absolute() else base / p

def match(mapping, base=ROOT):
    return bool(mapping) and all(resolve(p, base).is_file() and sha(resolve(p, base)) == digest.lower()
                                 for p, digest in mapping.items())

checks, details, evidence = {}, {}, {}
def gate(name, fn):
    try:
        checks[name] = bool(fn())
    except (OSError, KeyError, ValueError, TypeError) as error:
        checks[name] = False
        details[name] = str(error)

def record(path):
    p = resolve(path)
    data = load(p)
    evidence[path] = sha(p)
    return data

def baseline():
    d = record('BASELINE_L07.json')
    base = Path(d['baseline'])
    changed = [p for p, h in d['copied_files'].items() if not (ROOT/p).is_file() or sha(ROOT/p) != h]
    details['baseline_changed_files'] = changed
    return (match(d['copied_files'], base) and set(changed) <= ALLOWED
            and sha(ROOT/'ai_model/model.bfb') == d['model_sha256'] == MODEL)

def firmware():
    d = record('ai_model/build/build.json')
    stack = record('ai_model/build/stack_audit.json')
    return (d['abi'] == 5 and d['fused_preprocess'] is False and d['bram_words'] == 8192
            and d['reserved_stack_bytes'] == 8192 and d['firmware_bss_bytes'] <= 24576
            and d['binary_bytes'] <= 24576 and match(d['sources'], ROOT/'extracted/fpga2/firmware')
            and match(d['build_inputs']) and sha(ROOT/'ai_model/build/firmware.hex') == d['firmware_hex_sha256']
            and sha(ROOT/'ai_model/build/stack_audit.json') == d['stack_audit_sha256']
            and stack['status'] == 'PASS_CONSERVATIVE_STATIC_BOUND'
            and stack['main_worst_case_bytes'] == d['conservative_stack_bound'] <= 8192
            and stack['elf_sha256'] == sha(ROOT/'ai_model/build/firmware.elf')
            and stack['firmware_bin_sha256'] == sha(ROOT/'ai_model/build/firmware.bin'))

def numerical():
    d = record('tests/l08/numerical.json')
    return (d['passed'] and len(d['detector_cases']) == 312 and len(d['pipeline_cases']) == 12
            and d['model_sha256'] == MODEL and match(d['source_sha256'])
            and match(d['dll_sha256'], ROOT/'ai_model')
            and sha(d['baseline_golden']) == d['baseline_golden_sha256'])

def wire():
    d = record('tests/ai_model_wire.json')
    return (d['passed'] and d['roi_pillow_exact_images'] == 260 and len(d['cases']) == 12
            and d['model_sha256'] == MODEL and match(d['native_build']['sources'])
            and d['native_build']['dll_sha256'] == sha(ROOT/'ai_model/l06_native.dll'))

def identity():
    d = record('update/evidence/identity_validation.json')
    return (d['status'] == 'PASS' and not d['validation_failures'] and len(d['negative_validation']) == 20
            and len(d['cases']) == 20 and all(x['reference']['layers'] == 97 for x in d['cases'])
            and d['integrated_bundle_sha256'] == MODEL and match(d['inputs'])
            and all(sha(ROOT/x['source']) == x['source_sha256'] for x in d['cases'] if 'source_sha256' in x)
            and match(d['abi3_reference_build']['sources'])
            and sha(ROOT/'update/evidence/abi3_identity_reference.dll') == d['abi3_reference_build']['dll_sha256'])

def joint(timeout=False):
    tag = 'timeout_r1' if timeout else 'reference_r2'
    prefix = 'tests/production_joint_L08_' + tag
    d = record(prefix+'/summary.json')
    ok = d['passed'] and match(d['source_sha256'])
    ok = ok and sha(ROOT/prefix/'firmware.hex') == sha(ROOT/'ai_model/build/firmware.hex')
    if timeout:
        return ok and d['real_deadline_pass'] and d['inference_cycles'] >= 1400000000
    return (ok and d['cnn_starts'] == 178 and all(d[k] for k in ('replay_duplicate_pass',
            'same_id_crc_conflict_pass','stale_host_image_pass','reset_absent_flash_pass','corrupted_model_pass')))

def flash():
    d = record('tests/flash_boot_L08_reference_r2/summary.json')
    return (d['passed'] and len(d['cases']) == 4 and all(x['passed'] and x['no_spi_writes'] for x in d['cases'])
            and match(d['source_sha256']) and d['model_sha256'] == MODEL
            and d['firmware_hex_sha256'] == sha(ROOT/'ai_model/build/firmware.hex'))

def host():
    d = record('tests/l08/host_performance.json')
    p = record('tests/l08/rtl_reference_profile.json')
    return (d['status'] == 'PASS' and d['tests'] >= 7 and not d['failures'] and not d['errors']
            and not d['serial_opened'] and match(d['source_sha256']) and match(p['source_sha256'])
            and p['record']['complete'] and not p['record']['fused'] and not p['record']['fault'])

def build_review():
    d = record('tests/l08/build_review.json')
    details['resources'] = {k:v['resources'] for k,v in d['boards'].items()}
    return (d['resources_within_capacity'] and match(d['source_sha256'])
            and d['script_sha256'] == sha(ROOT/'l08/build_report.py')
            and all(len(b['resources']) == 7 for b in d['boards'].values()))

def ai():
    base = ROOT/'builds/ai_L08_ai_r1'
    d = record('builds/ai_L08_ai_r1/sta_signoff.json')
    m = record('builds/ai_L08_ai_r1/input_manifest.json')
    details['ai_timing'] = {k:d[k] for k in ('setup_ns','hold_ns','coverage_percent','TNS_ns','violation_endpoints','corners','CDC')}
    return (d['passed'] and d['board_accepted'] is False and d['setup_ns'] >= .100 and d['hold_ns'] >= .020
            and d['coverage_percent'] >= 95 and d['TNS_ns'] == d['violation_endpoints'] == 0
            and set(d['corners']) == {'Slow','Fast'} and sha(d['bit']) == d['bit_sha256']
            and match(m['origin_sources'], ROOT/'extracted/fpga2') and match(m['sources'], base/'inputs')
            and sha(base/'inputs/build/core/firmware.hex') == sha(ROOT/'ai_model/build/firmware.hex'))

def video():
    d = record('video/builds/video_L08_video_r3/candidate_audit.json')
    pointer = record('video/validation_summary.json')
    details['video_timing'] = d['timing']
    return (pointer['candidate'] == 'L08' and pointer['passed'] and not pointer['board_verified']
            and pointer['audit_sha256'] == sha(ROOT/pointer['audit'])
            and d['passed'] and all(d['checks'].values()) and not d['board_verified']
            and d['auditor_sha256'].lower() == sha(ROOT/'video/scripts/audit_candidate.py')
            and all(sha(ROOT/'video'/b['path']) == b['sha256'].lower() for b in d['bits']))

def video_sources():
    base = ROOT/'video/builds/video_L08_video_r3'
    m = record('video/builds/video_L08_video_r3/source_manifest.json')
    after = record('video/builds/video_L08_video_r3/source_after.json')
    p = record('video/tests/results/protocol_v4/summary.json')
    a = record('video/integration/results/apps_L08_r3/summary.json')
    e = record('video/tests/results/summary.json')
    ep = record('video/tests/results/source_provenance.json')
    return (all(sha(x['Path']) == x['SHA256'].lower() for x in m) and after['InputsUnchanged']
            and p['passed'] and len(p['tests']) == 6 and p['inputs_unchanged'] and match(p['inputs'])
            and a['Result'] == 'PASS' and a['Count'] == 27 and a['InputsUnchanged'] and match(a['Inputs'])
            and len(e) == 9 and all(x['passed'] for x in e) and match(ep['sources'], ROOT/'video'))

for name, fn in [('L07_immutable_and_allowed_scope',baseline), ('firmware_reference_stack',firmware),
                 ('preprocess_and_full_pipeline_exact',numerical),('roi_wire_regression',wire),
                 ('identity_20x97_and_negative_tests',identity),('real_GPIO_CPU_CNN_joint',joint),
                 ('real_CNN_deadline',lambda:joint(True)),('SPI_flash_boot_no_writes',flash),
                 ('host_profile_decoder',host),('routed_resources_and_warning_review',build_review),('AI_own_build_STA_sources',ai),
                 ('video_own_build_STA_CDC',video),('video_current_regressions_sources',video_sources)]:
    gate(name, fn)

fallback = record('tests/l08/fused_target_build.json')
gate('fused_disabled_fail_closed',lambda: fallback['status'] == 'NOT_QUALIFIED' and fallback['default_path'] == 'reference')
rollback = Path(load(ROOT/'BASELINE_L07.json')['baseline'])/'deliveries/L07_full_candidate_20261028_r2/bits'
rollback_bits = {p.name:{'path':str(p),'sha256':sha(p),'bytes':p.stat().st_size} for p in rollback.glob('*.bit')}
gate('rollback_three_original_bits_present',lambda:len(rollback_bits) == 3)
report = {'schema':1,'candidate':'L08','generated_utc':datetime.now(timezone.utc).isoformat(),
          'qualified_for_test_bit_delivery':all(checks.values()),'checks':checks,'details':details,
          'model_sha256':MODEL,'selected_compute_path':'reference','fused_optimization':'NOT_QUALIFIED_RV32_LINK_STACK_OVERLAP',
          'board_verified':False,'actual_programming':'NOT_PERFORMED','model_flash_written':False,
          'physical_benchmark_30_samples':'NOT_RUN','cold_start_measurement':'NOT_RUN',
          'physical_10min_acceptance':'NOT_RUN','full_physical_CDC_MTBF_signoff':False,
          'limitations':['Behavioral DDR/SPI are not physical controller or board proof.',
                         'STA coverage is below 100%; inherited asynchronous groups retained.',
                         'Exact synchronizer and mailbox object audits are not MTBF proof.',
                         'One simulated timing record is not a physical median/P95 or a speedup.'],
          'rollback_bits':rollback_bits,'evidence_sha256':evidence,
          'auditor_sha256':sha(Path(__file__))}
out = ROOT/'qualification/L08_summary.json';out.parent.mkdir(exist_ok=True)
out.write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
for name, passed in checks.items(): print(('PASS ' if passed else 'FAIL ')+name+(' : '+details[name] if name in details and isinstance(details[name],str) else ''))
print(out)
sys.exit(0 if all(checks.values()) else 1)
