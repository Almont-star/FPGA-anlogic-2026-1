"""Resolve native timing arc multiplicity inside a two-register physical slice.

An input such as `id` can feed both LUT/FF slots. TD prints two capture
arcs with the same external pin name. Accept that only when the routed
configuration proves two active dependent FFs; a third arc is an error.
The frozen producer/checker and its failed report are not overwritten.
"""
from pathlib import Path
import collections
import json
import re
import revalidate as producer


def check_report(text, request, cells, waves, corner, policy):
    result = producer.check_report(text, request, cells, waves, corner, policy)
    duplicate_prefix = 'Duplicate physical capture pin: '
    duplicates = [e[len(duplicate_prefix):] for e in result['errors'] if e.startswith(duplicate_prefix)]
    other = [e for e in result['errors'] if not e.startswith(duplicate_prefix)]
    if other or not duplicates:
        return result
    expected = {tuple(v.rsplit('.', 1)) for v in request['physical_targets'].values()}
    counts = collections.Counter()
    for b in re.split(r'(?m)(?=^Slack\s*:)', text)[1:]:
        if not re.search(r'^Check Type\s*:\s*setup\s*$', b, re.M):
            continue
        t = re.search(r'^End Point\s*:\s*(\S+).*?clock (\S+)', b, re.M)
        if not t or (request['kind'] == 'control_fanout' and t[2] != 'HDMI_PIXEL_CLK'):
            continue
        cell, pin = t[1].rsplit('.', 1)
        slots = {(cell, q) for q in producer.endpoint_outputs(cells[cell], pin)}
        if request['kind'] == 'data' and not (slots & expected):
            continue
        counts[t[1]] += 1
    actual_duplicates = collections.Counter({pin: n - 1 for pin, n in counts.items() if n > 1})
    if collections.Counter(duplicates) != actual_duplicates:
        other.append('Duplicate arc accounting differs from complete native report')
    proof = {}
    for physical_pin, n in counts.items():
        cell, pin = physical_pin.rsplit('.', 1)
        slots = producer.endpoint_outputs(cells[cell], pin)
        if n > len(slots):
            other.append('More native capture arcs than active dependent FF slots: ' + physical_pin)
        if n > 1:
            proof[physical_pin] = {'native_arcs': n, 'active_dependent_Q_ports': sorted(slots)}
    result['errors'] = other
    result['shared_pin_arc_proofs'] = proof
    return result


def evaluate(out):
    out = Path(out).resolve()
    old, request = (json.loads((out / x).read_text()) for x in ('audit.json', 'request.json'))
    assert isinstance(old['passed'], bool), 'Native checker outcome missing'
    assert {k for k, v in old['checks'].items() if not v} <= {'all_intended_ff_pairs_and_real_capture_pins_max10'}
    assert all(e['reason'].startswith('Duplicate physical capture pin: ') for e in old['failures'])
    assert old['auditor_sha256'] == request['generator_sha256'] == producer.sha(Path(producer.__file__))
    assert set(old['evidence_sha256']) == {str(p.resolve()) for p in out.iterdir() if p.is_file() and p.name != 'audit.json'}
    for path, digest in old['evidence_sha256'].items():
        assert producer.sha(path) == digest, 'Native evidence changed'
    for path, digest in {**request['implementation_artifacts_before'], **request['original_inputs']}.items():
        assert producer.sha(path).lower() == digest.lower(), 'Implementation or original source changed'
    assert producer.sha(request['tool']) == request['tool_sha256']
    policy = producer.legacy.check_policy()
    cells, outputs = producer.cells_from_verilog(out / 'routed_identity.v')
    reference, ref_outputs = producer.cells_from_verilog(request['physical_reference'])
    assert cells == reference and outputs == ref_outputs
    expected = producer.legacy.focused_requests(policy)
    for r in expected:
        c, q = producer.output_for(r['source'], outputs, policy)
        r['physical_source_q'] = c + '.' + q
        r['physical_targets'] = {n: '.'.join(producer.output_for(n, outputs, policy)) for n in r['targets']}
    assert request['requests'] == expected
    assert producer.xml_signature(out / 'original_clocks.rpt') == producer.xml_signature(out / 'focused_clocks.rpt')
    waves = producer.legacy.clock_waveforms((out / 'baseline_cap.rpt').read_text() + (out / 'baseline_sys_pix.rpt').read_text() + (out / 'baseline_hdmi.rpt').read_text())
    pairs, pins, shared, arcs, worst, failures, extras = 0, 0, 0, 0, None, [], set()
    proofs = {}
    for corner in ('slow', 'fast'):
        for r in expected:
            filename = corner + '_' + r['report']
            result = check_report((out / filename).read_text(), r, cells, waves, corner, policy)
            failures += [{'report': filename, 'reason': e} for e in result['errors']]
            pairs += result['covered']; pins += result['physical_pins']; extras.update(tuple(x) for x in result['extra_slots'])
            proof = result.get('shared_pin_arc_proofs', {})
            if proof: proofs[filename] = proof
            shared += len(proof); arcs += sum(p['native_arcs'] - 1 for p in proof.values())
            v = result['worst_slack_ns']
            if v is not None: worst = v if worst is None else min(worst, v)
    checks = {k: v for k, v in old['checks'].items() if k != 'all_intended_ff_pairs_and_real_capture_pins_max10'}
    checks['complete_q_pin_and_slot_arc_validation_max10'] = not failures and pairs == 2 * sum(len(r['targets']) for r in expected)
    checks['no_unexpected_logical_consumers'] = not extras
    checks['all_shared_pins_have_two_proven_active_ff_slots'] = all(
        p['native_arcs'] == len(p['active_dependent_Q_ports']) == 2 for x in proofs.values() for p in x.values())
    evidence = {**old['evidence_sha256'], str(out / 'audit.json'): producer.sha(out / 'audit.json')}
    report = {'schema': 1, 'revision': 'L10B_PHYSICAL_Q_AND_FF_SLOT_CAPTURE_ARCS',
        'passed': all(checks.values()), 'checks': checks, 'failures': failures,
        'validated_logical_pairs': pairs, 'validated_physical_pins': pins,
        'validated_capture_arcs': pins + arcs, 'proven_shared_pin_occurrences': shared,
        'shared_pin_arc_proofs': proofs, 'additional_real_slots': sorted(extras), 'worst_slack_ns': worst,
        'producer_generator_sha256': request['generator_sha256'],
        'prior_producer_postcheck_passed': old['passed'], 'original_build_postcheck_passed': request['original_postcheck_passed'],
        'board_verified': False, 'physical_acceptance': 'NOT_RUN', 'full_cdc_signoff': False,
        'auditor_sha256': producer.sha(Path(__file__)), 'evidence_sha256': evidence}
    return report


if __name__ == '__main__':
    out = producer.ROOT / 'qualification_tools_r6/results'
    out.mkdir(exist_ok=True)
    dest = out / 'physical_pin_audit_verified.json'
    assert not dest.exists(), 'Preserve verified audit'
    report = evaluate(producer.ROOT / 'qualification_tools_r6/physical_r6')
    dest.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({k: v for k, v in report.items() if k not in ('evidence_sha256', 'shared_pin_arc_proofs')}, indent=2))
    raise SystemExit(0 if report['passed'] else 1)
