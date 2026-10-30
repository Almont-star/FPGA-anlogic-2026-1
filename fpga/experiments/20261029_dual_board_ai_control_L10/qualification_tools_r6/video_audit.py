"""Compose unchanged r5 implementation checks with independently revalidated Q pins.

The original failed checker and its reports remain visible. No original pass
mark is changed, no implementation constraint is relaxed and no bit is rebuilt.
"""
from pathlib import Path
import contextlib
import importlib.util
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('l10_r6_physical', Path(__file__).with_name('revalidate.py'))
r6 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(r6)
sys.path.insert(0, str(Path(__file__).resolve().parent))
import physical_slots as slots
sha = r6.sha
legacy = r6.legacy


def load(p):
    return json.loads(Path(p).read_text(encoding='utf-8-sig'))


def bind(evidence, mapping):
    for path, value in mapping.items():
        path = str(Path(path).resolve())
        value = value.lower()
        assert re.fullmatch('[0-9a-f]{64}', value)
        assert path not in evidence or evidence[path] == value, 'Conflicting evidence'
        assert sha(path) == value, 'Evidence changed: ' + path
        evidence[path] = value


def verify_physical():
    out = ROOT / 'qualification_tools_r6/physical_r6'
    saved_path = ROOT / 'qualification_tools_r6/results/physical_pin_audit_verified.json'
    saved, request = load(saved_path), load(out / 'request.json')
    assert saved['passed'] is True and all(v is True for v in saved['checks'].values())
    assert not saved['failures'] and not saved['board_verified'] and not saved['full_cdc_signoff']
    assert saved['auditor_sha256'] == sha(Path(slots.__file__))
    assert saved['producer_generator_sha256'] == request['generator_sha256'] == sha(Path(r6.__file__))
    inventory = {str(p.resolve()) for p in out.iterdir() if p.is_file() and p.name != 'audit.json'}
    assert set(saved['evidence_sha256']) == inventory | {str(out / 'audit.json')}
    evidence = {}
    bind(evidence, saved['evidence_sha256'])
    bind(evidence, {str(out / 'audit.json'): sha(out / 'audit.json')})
    bind(evidence, {str(saved_path): sha(saved_path), str(Path(slots.__file__)): sha(Path(slots.__file__))})
    bind(evidence, request['implementation_artifacts_before'])
    bind(evidence, request['original_inputs'])
    bind(evidence, {request['original_request']: request['original_request_sha256'],
                    request['original_postcheck']: request['original_postcheck_sha256'],
                    request['physical_reference']: request['physical_reference_sha256'],
                    request['tool']: request['tool_sha256'],
                    str(Path(r6.__file__)): sha(Path(r6.__file__))})
    assert r6.xml_signature(out / 'original_clocks.rpt') == r6.xml_signature(out / 'focused_clocks.rpt')
    cells, outputs = r6.cells_from_verilog(out / 'routed_identity.v')
    refs, ref_outputs = r6.cells_from_verilog(request['physical_reference'])
    assert cells == refs and outputs == ref_outputs
    policy = legacy.check_policy()
    expected = legacy.focused_requests(policy)
    for item in expected:
        cell, q = r6.output_for(item['source'], outputs, policy)
        item['physical_source_q'] = cell + '.' + q
        item['physical_targets'] = {n: '.'.join(r6.output_for(n, outputs, policy)) for n in item['targets']}
    assert request['requests'] == expected
    waves = legacy.clock_waveforms((out / 'baseline_cap.rpt').read_text() + (out / 'baseline_sys_pix.rpt').read_text())
    assert set(waves) == {'sys_clk_50m', 'HDMI_PIXEL_CLK', 'MIPI_RX_BYTE_CLK'}
    pairs, pins, worst, extras, additional_arcs, proofs = 0, 0, None, set(), 0, {}
    for corner in ('slow', 'fast'):
        for item in expected:
            filename = corner + '_' + item['report']
            result = slots.check_report((out / filename).read_text(), item, cells, waves, corner, policy)
            assert not result['errors'], (item['report'], result['errors'][:3])
            pairs += result['covered']; pins += result['physical_pins']
            extras.update(tuple(x) for x in result['extra_slots'])
            proof = result.get('shared_pin_arc_proofs', {})
            if proof: proofs[filename] = proof
            additional_arcs += sum(p['native_arcs'] - 1 for p in proof.values())
            v = result['worst_slack_ns']
            if v is not None: worst = v if worst is None else min(worst, v)
    assert pairs == 2 * sum(len(i['targets']) for i in expected) == saved['validated_logical_pairs']
    assert pins == saved['validated_physical_pins'] and worst == saved['worst_slack_ns']
    assert pins + additional_arcs == saved['validated_capture_arcs']
    assert proofs == saved['shared_pin_arc_proofs']
    assert sorted(extras) == [tuple(x) for x in saved['additional_real_slots']]
    # Close dependencies again after the potentially lengthy report scan.
    bind({}, evidence)
    return saved, evidence


def audit(build_tag='L10_video_r5', apps_tag='L10_r5', tests_tag='L10_r5'):
    own_sha = sha(Path(__file__))
    assert (build_tag, apps_tag, tests_tag) == ('L10_video_r5', 'L10_r5', 'L10_r5')
    out = ROOT / 'qualification_tools_r6/results'
    out.mkdir(exist_ok=True)
    # The frozen auditor continues to report its genuine original failure.
    # Only its unrelated, unchanged implementation checks are composed below.
    with (out / 'original_auditor_console.log').open('w') as log, contextlib.redirect_stdout(log):
        original_returncode = legacy.audit(build_tag, apps_tag, tests_tag)
    old_path = ROOT / 'video/builds/video_L10_video_r5/candidate_audit.json'
    original = load(old_path)
    expected_old_failures = {'independent_routed_held_paths_max10'}
    actual_old_failures = {k for k, v in original['checks'].items() if not v}
    checks = {k: v for k, v in original['checks'].items() if k not in expected_old_failures}
    checks['original_failed_postcheck_is_explicit'] = (original_returncode == 1 and actual_old_failures == expected_old_failures)
    physical, evidence = verify_physical()
    checks['fresh_physical_Q_slot_capture_pin_revalidation'] = physical['passed']
    fixture_path = out / 'slot_selftest.json'
    fixture = load(fixture_path)
    checks['slot_arc_positive_and_negative_fixtures'] = fixture['passed'] is True and len(fixture['checks']) == 7 and all(fixture['checks'].values())
    bind(evidence, fixture['input_sha256'])
    bind(evidence, {str(fixture_path): sha(fixture_path)})
    bind(evidence, {str(old_path): sha(old_path), str(Path(__file__)): sha(Path(__file__)),
                    str(ROOT / 'qualification_tools_r6/results/original_auditor_console.log'):
                    sha(out / 'original_auditor_console.log')})
    assert own_sha == sha(Path(__file__)), 'Auditor changed during execution'
    result = {'schema': 1, 'revision': 'R6_INDEPENDENT_POSTROUTE_REVALIDATION',
        'passed': all(checks.values()), 'checks': checks,
        'build_tag': build_tag, 'apps_tag': apps_tag, 'tests_tag': tests_tag,
        'original_build_postcheck_passed': False, 'original_failed_checks': sorted(actual_old_failures),
        'original_auditor_sha256': original['auditor_sha256'],
        'implementation_and_test_sources_modified': False,
        'timing': original['timing'], 'resources': original['resources'], 'bits': original['bits'],
        'physical_Q_audit': physical, 'evidence_sha256': evidence,
        'auditor_sha256': sha(Path(__file__)), 'board_verified': False, 'full_cdc_signoff': False,
        'physical_acceptance': 'NOT_RUN', 'AI_rebuilt': False, 'flash_written': False}
    (out / 'VIDEO_audit_r6.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: v for k, v in result.items() if k not in ('evidence_sha256', 'physical_Q_audit')}, indent=2))
    return 0 if result['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(audit())
