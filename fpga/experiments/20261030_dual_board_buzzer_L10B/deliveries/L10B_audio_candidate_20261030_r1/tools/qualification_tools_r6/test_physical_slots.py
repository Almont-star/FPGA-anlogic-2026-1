"""Positive/negative fixtures for the physical two-FF capture-arc distinction."""
from pathlib import Path
import copy
import json
import re
import physical_slots as slots

r = slots.producer
root = r.ROOT
out = root / 'qualification_tools_r6/physical_r6'
requests = json.loads((out / 'request.json').read_text())['requests']
verified = json.loads((root / 'qualification_tools_r6/results/physical_pin_audit_verified.json').read_text())
cells, outputs = r.cells_from_verilog(out / 'routed_identity.v')
policy = r.legacy.check_policy()
waves = r.legacy.clock_waveforms((out / 'baseline_cap.rpt').read_text() + (out / 'baseline_sys_pix.rpt').read_text() + (out / 'baseline_hdmi.rpt').read_text())
selected = None
for candidate in requests:
    candidate_file = 'slow_' + candidate['report']
    for capture_pin, proof in verified['shared_pin_arc_proofs'].get(candidate_file, {}).items():
        cell_name = capture_pin.rsplit('.', 1)[0]
        expected = set(candidate['physical_targets'].values())
        active = {cell_name + '.' + q for q in proof['active_dependent_Q_ports']}
        if len(active) == 2 and active <= expected:
            selected = candidate, candidate_file, capture_pin
            break
    if selected:
        break
assert selected, 'No fully covered two-slot shared pin available for negative fixtures'
request, filename, chosen = selected
text = (out / filename).read_text()
blocks = []
for block in re.split(r'(?m)(?=^Slack\s*:)', text)[1:]:
    if not re.search(r'^Check Type\s*:\s*setup\s*$', block, re.M):
        continue
    target = re.search(r'^End Point\s*:\s*(\S+)', block, re.M)
    if target and target[1] == chosen:
        blocks.append(block.split('\nMin Paths')[0])
assert len(blocks) == 2
cell, pin = chosen.rsplit('.', 1)
physical = {(cell, q) for q in r.endpoint_outputs(cells[cell], pin)}
small_request = copy.deepcopy(request)
small_request['physical_targets'] = {n: p for n, p in request['physical_targets'].items() if tuple(p.rsplit('.', 1)) in physical}
small_request['targets'] = list(small_request['physical_targets'])
assert len(small_request['targets']) == 2


def fixture(items):
    return ('Path Group :\nType : SMD\nMax : SWNS 0.100ns, STNS 0.000ns, 0 Viol Endpoints, '
            + str(len(items)) + ' Total Endpoints, ' + str(len(items)) + ' Paths Analyzed\n'
            + '\n'.join(items))


def run(value, req=small_request, model=cells):
    return slots.check_report(value, req, model, waves, 'slow', policy)


valid = fixture(blocks)
tests = {}
tests['two_native_arcs_two_proven_ff_slots_pass'] = not run(valid)['errors']
third = run(fixture(blocks + [blocks[0]]))
tests['third_arc_rejected_even_with_matching_native_statistics'] = any('More native capture arcs' in e for e in third['errors'])
one = copy.deepcopy(cells)
one[cell]['parameters']['OQAMUX'] = 'RELUT6'
one_request = copy.deepcopy(small_request)
one_request['physical_targets'] = {n: p for n, p in one_request['physical_targets'].items() if p.endswith('.oqb')}
one_request['targets'] = list(one_request['physical_targets'])
assert len(one_request['targets']) == 1
one_result = run(valid, one_request, one)
tests['two_arcs_one_active_ff_rejected'] = any('More native capture arcs' in e for e in one_result['errors'])
tests['wrong_budget_still_rejected'] = bool(run(valid.replace('Budget              : 10.000ns', 'Budget              : 20.000ns'))['errors'])
tests['wrong_clock_still_rejected'] = bool(run(valid.replace('period=13.333000', 'period=12.333000'))['errors'])
tests['wrong_source_q_still_rejected'] = bool(run(valid.replace(request['physical_source_q'], request['physical_source_q'][:-1] + 'b'))['errors'])
tests['native_truncation_still_rejected'] = bool(run(fixture(blocks[:1]).replace('1 Total Endpoints', '2 Total Endpoints'))['errors'])
result = {'passed': all(tests.values()), 'checks': tests, 'fixture_physical_pin': chosen,
          'input_sha256': {str(out / filename): r.sha(out / filename),
                           str(Path(slots.__file__)): r.sha(Path(slots.__file__)),
                           str(Path(r.__file__)): r.sha(Path(r.__file__)),
                           str(Path(__file__)): r.sha(Path(__file__))}}
dest = root / 'qualification_tools_r6/results/slot_selftest.json'
assert not dest.exists(), 'Preserve fixture evidence'
dest.write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result, indent=2))
raise SystemExit(0 if result['passed'] else 1)
