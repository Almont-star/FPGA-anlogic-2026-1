"""Physical-pin validation of the new L10B implementation; old L10 sources remain untouched."""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ORIGINAL = ROOT / 'video/scripts/audit_candidate.py'
spec = importlib.util.spec_from_file_location('frozen_l10_r5_auditor', ORIGINAL)
legacy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(legacy)


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def net_name(value):
    value = value.strip().lstrip('\\')
    return re.sub(r'\s+', '', value)


def cells_from_verilog(path):
    text = Path(path).read_text()
    cells, outputs = {}, {}
    pattern = r'\b(PH1P_PHY_[LM]SLICE)\s*#\((.*?)\)\s*(\\\S+)\s*\((.*?)\)\s*;'
    for match in re.finditer(pattern, text, re.S):
        kind, parameters, cell, ports = match.groups()
        cell = cell.lstrip('\\')
        params = dict(re.findall(r'^\s*\.([A-Z0-9_]+)\(([^\n]*)\),?\s*$', parameters, re.M))
        params = {k: v.strip('"') for k, v in params.items()}
        conn = {k: net_name(v) for k, v in re.findall(r'\.([a-z0-9_]+)\(([^()]*)\)', ports)}
        cells[cell] = {'kind': kind, 'parameters': params, 'ports': conn}
        for slot in ('a', 'b'):
            port = 'oq' + slot
            if params.get('OQ' + slot.upper() + 'MUX') == 'Q' + slot.upper() and port in conn:
                net = conn[port]
                if net in outputs:
                    raise ValueError('Multiple registered drivers: ' + net)
                outputs[net] = (cell, port)
    assert len(cells) > 5000 and len(outputs) > 10000, 'Incomplete physical netlist'
    return cells, outputs


def output_for(name, outputs, policy):
    candidates = {outputs[x] for x in legacy.mailbox_names(name, policy) if x in outputs}
    assert len(candidates) == 1, ('Physical output is not unique', name, candidates)
    return next(iter(candidates))


def lut_inputs(cell, which):
    p = cell['parameters']
    assert p.get('LUTMODE', 'DLUT5') == 'DLUT5', 'Unsupported LUT6 data endpoint'
    value = p.get('INIT_LUT5' + which, "32'h00000000")
    m = re.fullmatch(r"32'([bh])([0-9a-fA-F_]+)", value)
    assert m, ('Nonconstant LUT table', value)
    table = int(m[2].replace('_', ''), 2 if m[1] == 'b' else 16)
    if which == 'A':
        s0, s1 = p.get('LUT5A_SD0', 'IC'), p.get('LUT5A_SD1', 'IE')
        assert s0 in ('IC', 'IMA') and s1 in ('IE', 'IMF'), ('Unsupported A LUT selector', s0, s1)
        pins = ('ia', 'ib', s0.lower(), 'id', s1.lower())
    else:
        s2 = p.get('LUT5B_SD2', 'ID')
        assert s2 in ('ID', 'IMB'), ('Unsupported B LUT selector', s2)
        pins = ('ia', 'ib', 'ic', s2.lower(), 'ie')
    return {pins[i] for i in range(5)
            if any(((table >> n) ^ (table >> (n ^ (1 << i)))) & 1 for n in range(32))}


def endpoint_outputs(cell, pin):
    """Resolve a physical capture pin by actual slot and configured LUT support."""
    p, conn = cell['parameters'], cell['ports']
    result = set()
    assert pin in conn, ('Endpoint absent from routed cell ports', pin)
    for slot in ('a', 'b'):
        q = 'oq' + slot
        if p.get('OQ' + slot.upper() + 'MUX') != 'Q' + slot.upper() or q not in conn:
            continue
        if pin == 'ce' + slot:
            assert p.get('CE' + slot.upper() + 'MUX', '0') in ('SIG', 'INV')
            result.add(q)
            continue
        if pin in ('ssr', 'asr'):
            mux = 'SSRMUX' if pin == 'ssr' else 'ASRMUX'
            if p.get(mux, '1') in ('SIG', 'INV'):
                result.add(q)
            continue
        sd = p.get('REG' + slot.upper() + '_SD', 'OFA' if slot == 'a' else 'SUM')
        if sd in ('IMA', 'IMB'):
            used = {sd.lower()}
        elif sd == 'LUT5A':
            used = lut_inputs(cell, 'A')
        elif sd == 'LUT6' and p.get('LUTMODE', 'DLUT5') == 'DLUT5':
            used = lut_inputs(cell, 'B')
        else:
            raise ValueError(('Unsupported sequential data mux', sd))
        if pin in used:
            result.add(q)
    assert result, ('No active FF consumes endpoint', pin)
    return result


def xml_signature(path):
    def node(e):
        return e.tag, tuple(sorted(e.attrib.items())), (e.text or '').strip(), tuple(sorted(node(c) for c in e))
    return node(ET.parse(path).getroot())


def prepare(out):
    """Make a new read-only audit; r5's failed postcheck remains untouched."""
    out = Path(out).resolve()
    assert not out.exists(), 'Preserve prior revalidation'
    policy = legacy.check_policy()
    physical = ROOT / 'qualification/identity_r2/routed_identity.v'
    cells, outputs = cells_from_verilog(physical)
    base = ROOT / 'video/builds/video_L10B_audio_r2/phy_1/focused_held'
    original = json.loads((base / 'request.json').read_text())
    db = Path(original['db'])
    assert sha(db).upper() == original['db_sha256']
    requests = legacy.focused_requests(policy)
    for r in requests:
        c, q = output_for(r['source'], outputs, policy)
        r['physical_source_q'] = c + '.' + q
        r['physical_targets'] = {n: '.'.join(output_for(n, outputs, policy)) for n in r['targets']}
    metadata = {'schema': 1, 'revision': 'L10B_NEW_BUILD_PHYSICAL_Q_PIN_VALIDATION',
        'implementation_build': 'L10B_audio_r2', 'physical_acceptance': 'NOT_RUN',
        'original_postcheck_passed': json.loads((base / 'audit.json').read_text())['passed'], 'original_postcheck': str(base / 'audit.json'),
        'original_postcheck_sha256': sha(base / 'audit.json'),
        'original_request': str(base / 'request.json'), 'original_request_sha256': sha(base / 'request.json'),
        'original_inputs': original['inputs'], 'tool': original['tool'],
        'tool_sha256': original['tool_sha256'].lower(), 'db': str(db), 'db_sha256': sha(db),
        'implementation_artifacts_before': {p: h.lower() for p, h in original['implementation_artifacts_before'].items()},
        'physical_reference': str(physical), 'physical_reference_sha256': sha(physical),
        'generator': str(Path(__file__)), 'generator_sha256': sha(Path(__file__)),
        'requests': requests, 'full_cdc_signoff': False}
    out.mkdir(parents=True)
    for name in ('clocks_only.sdc', 'held_only.sdc'):
        (out / name).write_bytes((base / name).read_bytes())
    # Add an equally strict bound for every real PIX consumer of the finite
    # held control buses. This does not touch implementation constraints/DB.
    controls = {r['physical_source_q'] for r in requests if r['kind'] == 'control_fanout'}
    extra = '\n'.join('set_max_delay -from [get_pins {' + q + '}] -to [get_clocks {HDMI_PIXEL_CLK}] -datapath_only 10.000'
                      for q in sorted(controls)) + '\n'
    (out / 'physical_control_bounds.sdc').write_text(extra)
    prefix = ['import_device ph1_35p.db -package PH1P35MDG324 -speed 3', 'import_db {' + db.as_posix() + '}']
    baseline = ['if {[file exists baseline_complete.txt]} {error {Preserve baseline}}'] + prefix + [
        'update_timing -mode final', 'report_clock_summary -file original_clocks.rpt',
        'report_timing_path -file baseline_sys_pix.rpt -from [get_clocks {sys_clk_50m}] -to [get_clocks {sys_clk_50m}] -ep_num 1 -path_num 1',
        'report_timing_path -file baseline_hdmi.rpt -from [get_clocks {HDMI_PIXEL_CLK}] -to [get_clocks {HDMI_PIXEL_CLK}] -ep_num 1 -path_num 1',
        'report_timing_path -file baseline_cap.rpt -from [get_clocks {MIPI_RX_BYTE_CLK}] -to [get_clocks {MIPI_RX_BYTE_CLK}] -ep_num 1 -path_num 1',
        'set f [open baseline_complete.txt w]; puts $f BASELINE_COMPLETE; close $f', 'exit 0']
    lines = ['if {[file exists started.txt]} {error {Preserve focused run}}',
             'set f [open started.txt w]; puts $f started; close $f'] + prefix + [
        'write_verilog routed_identity.v', 'clear_sdc -user',
        'read_sdc clocks_only.sdc', 'read_sdc held_only.sdc', 'read_sdc physical_control_bounds.sdc',
        'update_timing -mode final', 'report_clock_summary -file focused_clocks.rpt',
        'export_sdc -file effective.sdc', 'report_timing_summary -file focused_summary.rpt']
    for corner in ('slow', 'fast'):
        lines += ['update_timing -mode final -check_corner ' + corner,
                  'report_timing_summary -file ' + corner + '_summary.rpt']
        for r in requests:
            command = 'report_timing_path -file ' + corner + '_' + r['report']
            command += ' -from [get_pins {' + r['physical_source_q'] + '}]'
            if r['kind'] == 'data':
                command += ' -to [get_regs {' + r['targets'][0] + '}]'
            lines.append(command + ' -ep_num 24000 -path_num 1')
    lines += ['set f [open complete.txt w]; puts $f PHYSICAL_Q_AUDIT_COMPLETE; close $f',
              'puts PHYSICAL_Q_AUDIT_COMPLETE', 'exit 0']
    (out / 'baseline.tcl').write_text('\n'.join(baseline) + '\n')
    (out / 'run.tcl').write_text('\n'.join(lines) + '\n')
    metadata['generated_files'] = {name: sha(out / name) for name in
        ('clocks_only.sdc', 'held_only.sdc', 'physical_control_bounds.sdc', 'baseline.tcl', 'run.tcl')}
    (out / 'request.json').write_text(json.dumps(metadata, indent=2) + '\n')
    print('PREPARED', out)


def check_report(text, request, cells, waveforms, corner, policy):
    expected = {tuple(v.rsplit('.', 1)): k for k, v in request['physical_targets'].items()}
    assert len(expected) == len(request['targets']), 'Unexpected target alias collision'
    covered, extras, errors, pins = set(), set(), [], set()
    worst = None
    for group in re.split(r'(?m)(?=^Path Group\s*:)', text)[1:]:
        stats = re.search(r'^Max\s*:\s*SWNS\s+([\d.-]+)ns,\s*STNS\s+([\d.-]+)ns,\s*(\d+) Viol Endpoints,\s*(\d+) Total Endpoints,\s*(\d+) Paths Analyzed', group, re.M)
        smd = bool(re.search(r'^Type\s*:\s*SMD\s*$', group, re.M))
        parsed = 0
        for b in re.split(r'(?m)(?=^Slack\s*:)', group)[1:]:
            if not re.search(r'^Check Type\s*:\s*setup\s*$', b, re.M):
                continue
            parsed += 1
            a = re.search(r'^Begin Point\s*:\s*(\S+).*?clock (\S+)', b, re.M)
            z = re.search(r'^End Point\s*:\s*(\S+).*?clock (\S+)', b, re.M)
            if not a or not z:
                errors.append('Missing endpoint/clock'); continue
            if request['kind'] == 'control_fanout' and z[2] != 'HDMI_PIXEL_CLK':
                continue
            cell, port = z[1].rsplit('.', 1)
            try:
                slots = {(cell, q) for q in endpoint_outputs(cells[cell], port)}
            except (AssertionError, KeyError, ValueError) as e:
                errors.append('Unresolved capture slot: ' + str(e)); continue
            targets = slots & expected.keys()
            if request['kind'] == 'data' and not targets:
                # Native -to get_regs also includes the other packed FF slot.
                # It is outside this explicitly single-register query.
                continue
            q = re.search(r'^clk2q[^\n]*\bpin:\s*(\S+)', b, re.M)
            net = re.search(r'^clk2q[^\n]*\n\s*net[^\n]*\bnet:\s*(\S+)', b, re.M)
            data_part = b[b.find('\nclk2q'):b.find('\nArrival')]
            data_pins = re.findall(r'\bpin:\s*(\S+)', data_part)
            budget = re.search(r'^Budget\s*:\s*([\d.-]+)ns', b, re.M)
            delay = re.search(r'^Data Path Delay\s*:\s*([\d.-]+)ns', b, re.M)
            slack = re.search(r'^Slack\s*:\s*([\d.-]+)ns', b, re.M)
            process = re.search(r'^Process\s*:\s*(\S+)', b, re.M)
            waves = legacy.clock_waveforms('\n'.join(b.splitlines()[:5]))
            source_clock = ('MIPI_RX_BYTE_CLK' if request['source'].startswith('u_ai_snapshot_control/')
                            and '/command_mailbox_sys[' not in request['source'] else 'sys_clk_50m')
            target_clock = ('MIPI_RX_BYTE_CLK' if '/command_mailbox_sys[' in request['source'] else
                            'sys_clk_50m' if request['source'].startswith('u_ai_snapshot_control/') else 'HDMI_PIXEL_CLK')
            valid = (q and q[1] == request['physical_source_q'] and data_pins and data_pins[-1] == z[1]
                and a[1].rsplit('.', 1)[0] == q[1].rsplit('.', 1)[0]
                and net and net[1].rstrip(',') in legacy.mailbox_names(request['source'], policy)
                and a[2] == source_clock and z[2] == target_clock
                and set(waves) == {a[2], z[2]} and all(waveforms.get(k) == v for k, v in waves.items())
                and smd and stats and float(stats[1]) >= 0 and float(stats[2]) == 0 and int(stats[3]) == 0
                and budget and float(budget[1]) == request['max_ns']
                and delay and float(delay[1]) <= request['max_ns']
                and slack and float(slack[1]) >= 0 and process and process[1].lower().startswith(corner))
            if not valid:
                errors.append('Budget/clock/source-Q/net/corner mismatch: ' + z[1]); continue
            if z[1] in pins:
                errors.append('Duplicate physical capture pin: ' + z[1])
            pins.add(z[1])
            covered.update(targets)
            extras.update(slots - expected.keys())
            worst = float(slack[1]) if worst is None else min(worst, float(slack[1]))
        if parsed and (not stats or int(stats[4]) != parsed or int(stats[5]) < parsed):
            errors.append('Truncated native endpoint enumeration')
    if covered != expected.keys():
        errors.append('Missing intended logical FFs: ' + str(sorted(expected.keys() - covered)[:8]))
    # Any additional real PIX consumer is also checked with the same 10ns
    # bound and is recorded, not discarded based on a representative cell name.
    return {'errors': errors, 'covered': len(covered), 'extra_slots': sorted(extras),
            'physical_pins': len(pins), 'worst_slack_ns': worst}


def check(out):
    out = Path(out).resolve()
    d = json.loads((out / 'request.json').read_text())
    checks = {}
    checks['same_checker_as_generator'] = d['generator_sha256'] == sha(Path(__file__))
    checks['completed'] = (out / 'complete.txt').read_text().strip() == 'PHYSICAL_Q_AUDIT_COMPLETE'
    checks['baseline_completed'] = (out / 'baseline_complete.txt').read_text().strip() == 'BASELINE_COMPLETE'
    checks['implementation_unchanged'] = all(sha(p) == h for p, h in d['implementation_artifacts_before'].items())
    checks['original_inputs_unchanged'] = all(sha(p).upper() == h.upper() for p, h in d['original_inputs'].items())
    checks['generated_files_unchanged'] = all(sha(out / p) == h for p, h in d['generated_files'].items())
    checks['tool_unchanged'] = sha(d['tool']) == d['tool_sha256']
    checks['original_failure_preserved'] = sha(d['original_postcheck']) == d['original_postcheck_sha256']
    checks['original_request_preserved'] = sha(d['original_request']) == d['original_request_sha256']
    checks['clock_tree_semantically_identical'] = xml_signature(out / 'original_clocks.rpt') == xml_signature(out / 'focused_clocks.rpt')
    cells, outputs = cells_from_verilog(out / 'routed_identity.v')
    ref_cells, ref_outputs = cells_from_verilog(d['physical_reference'])
    checks['same_physical_cells_and_pin_wiring'] = cells == ref_cells and outputs == ref_outputs
    checks['physical_reference_unchanged'] = sha(d['physical_reference']) == d['physical_reference_sha256']
    policy = legacy.check_policy()
    requests = legacy.focused_requests(policy)
    for r in requests:
        c, q = output_for(r['source'], outputs, policy)
        r['physical_source_q'] = c + '.' + q
        r['physical_targets'] = {n: '.'.join(output_for(n, outputs, policy)) for n in r['targets']}
    checks['complete_policy_requests_and_exact_q_pins'] = d['requests'] == requests
    original = json.loads(Path(d['original_request']).read_text())
    checks['same_implementation_inventory'] = (d['db_sha256'].upper() == original['db_sha256']
        and d['implementation_artifacts_before'] == {p: h.lower() for p, h in original['implementation_artifacts_before'].items()}
        and d['original_inputs'] == original['inputs'])
    summary = (out / 'focused_summary.rpt').read_text()
    checks['routed_both_corners'] = ('Confidence          : Routed' in summary and 'Both (Slow and Fast)' in summary
        and all(re.search(c + r'\s*\|\s*yes\s+yes', summary) for c in ('Slow', 'Fast')))
    waveforms = legacy.clock_waveforms((out / 'baseline_cap.rpt').read_text() + (out / 'baseline_sys_pix.rpt').read_text() + (out / 'baseline_hdmi.rpt').read_text())
    checks['all_three_real_clock_waveforms'] = set(waveforms) == {'MIPI_RX_BYTE_CLK', 'sys_clk_50m', 'HDMI_PIXEL_CLK'}
    failures, pairs, pins, worst, extra = [], 0, 0, None, set()
    for corner in ('slow', 'fast'):
        for r in d['requests']:
            filename = corner + '_' + r['report']
            result = check_report((out / filename).read_text(), r, cells, waveforms, corner, policy)
            failures += [{'report': filename, 'reason': e} for e in result['errors']]
            pairs += result['covered']; pins += result['physical_pins']; extra.update(tuple(x) for x in result['extra_slots'])
            v = result['worst_slack_ns']
            if v is not None: worst = v if worst is None else min(worst, v)
    checks['all_intended_ff_pairs_and_real_capture_pins_max10'] = not failures and pairs == 2 * sum(len(r['targets']) for r in d['requests'])
    report = {'schema': 1, 'revision': d['revision'], 'passed': all(checks.values()),
        'checks': checks, 'failures': failures, 'validated_logical_pairs': pairs,
        'validated_physical_pins': pins, 'additional_real_slots': sorted(extra), 'worst_slack_ns': worst,
        'implementation_build': 'L10B_audio_r2', 'original_postcheck_passed': False,
        'board_verified': False, 'physical_acceptance': 'NOT_RUN', 'full_cdc_signoff': False,
        'auditor_sha256': sha(Path(__file__)),
        'evidence_sha256': {str(p): sha(p) for p in sorted(out.iterdir()) if p.is_file() and p.name != 'audit.json'}}
    assert not (out / 'audit.json').exists(), 'Preserve completed audit'
    (out / 'audit.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({k: v for k, v in report.items() if k != 'evidence_sha256'}, indent=2))
    return 0 if report['passed'] else 1


def selftest():
    policy = legacy.check_policy()
    cells, outputs = cells_from_verilog(ROOT / 'qualification/identity_r2/routed_identity.v')
    request = legacy.focused_requests(policy)[-1]
    c, q = output_for(request['source'], outputs, policy)
    request['physical_source_q'] = c + '.' + q
    request['physical_targets'] = {n: '.'.join(output_for(n, outputs, policy)) for n in request['targets']}
    base = ROOT / 'video/builds/video_L10B_audio_r2/phy_1/focused_held'
    waves = legacy.clock_waveforms((base / 'baseline_cap.rpt').read_text() + (base / 'baseline_sys_pix.rpt').read_text())
    text = (ROOT / 'tests/l10/diagnostic_r5_pin_filter_v2/q_fanout.rpt').read_text()
    tests = {}
    def accepted(value, req=request):
        r = check_report(value, req, cells, waves, 'slow', policy)
        return not r['errors'] and r['covered'] == len(req['targets'])
    tests['exact_routed_q_and_all_292_targets'] = accepted(text)
    tests['bad_20ns_budget_rejected'] = not accepted(text.replace('Budget              : 10.000ns', 'Budget              : 20.000ns'))
    tests['non_SMD_rejected'] = not accepted(re.sub(r'(Type\s*:\s*)SMD', r'\1Self', text))
    tests['same_cell_wrong_q_port_rejected'] = not accepted(text.replace(request['physical_source_q'], request['physical_source_q'][:-1] + 'a'))
    tests['wrong_source_net_rejected'] = not accepted(text.replace('net: u_cnn_roi_overlay/mode_mailbox[31],', 'net: u_cnn_roi_overlay/mode_mailbox[30],'))
    tests['wrong_corner_rejected'] = not accepted(text.replace('slow_m40c', 'fast_m40c').replace('slow_125c', 'fast_125c'))
    tests['waveform_drift_rejected'] = not accepted(text.replace('period=13.333000', 'period=12.333000'))
    starts = [m.start() for m in re.finditer(r'^Slack\s*:', text, re.M)] + [len(text)]
    for start, end in zip(starts, starts[1:]):
        b = text[start:end]
        if re.search(r'^Check Type\s*:\s*setup', b, re.M) and re.search(r'^End Point[^\n]*clock HDMI_PIXEL_CLK', b, re.M):
            tests['missing_endpoint_rejected'] = not accepted(text[:start] + text[end:])
            break
    old = (base / 'slow_path_0681.rpt').read_text()
    tests['old_whole_slice_query_rejected'] = not accepted(old)
    import tempfile
    with tempfile.TemporaryDirectory(dir=ROOT / 'qualification_tools_r6') as td:
        a, b = Path(td) / 'a.xml', Path(td) / 'b.xml'
        a.write_text('<clocks><c name="a" period="20"/><c name="b" period="13"/></clocks>')
        b.write_text('<clocks><c period="13" name="b"/><c period="20" name="a"/></clocks>')
        tests['xml_sibling_attribute_order_is_not_a_clock_change'] = xml_signature(a) == xml_signature(b)
        b.write_text('<clocks><c period="12" name="b"/><c period="20" name="a"/></clocks>')
        tests['xml_real_value_change_rejected'] = xml_signature(a) != xml_signature(b)
    print(json.dumps(tests, indent=2))
    return 0 if all(tests.values()) else 1


def probe(out):
    out = Path(out).resolve()
    assert not out.exists(), 'Preserve existing diagnostic'
    policy = legacy.check_policy()
    netlist = ROOT / 'qualification/identity_r2/routed_identity.v'
    cells, outputs = cells_from_verilog(netlist)
    src = 'u_cnn_roi_overlay/mode_mailbox[31]'
    dst = 'u_cnn_roi_overlay/desired_mode[31]'
    sc, sp = output_for(src, outputs, policy)
    dc, dp = output_for(dst, outputs, policy)
    slot = dp[-1].upper()
    data = cells[dc]['parameters']['REG' + slot + '_SD'].lower()
    assert data in ('ima', 'imb'), 'Probe expects direct D register'
    out.mkdir(parents=True)
    base = ROOT / 'video/builds/video_L10B_audio_r2/phy_1/focused_held'
    db = base.parent / 'camera_to_dsi_display_pr.db'
    lines = [
        'if {[file exists started.txt]} {error {Preserve diagnostic}}',
        'set f [open started.txt w]; puts $f started; close $f',
        'import_device ph1_35p.db -package PH1P35MDG324 -speed 3',
        'import_db {' + db.as_posix() + '}',
        'clear_sdc -user',
        'read_sdc {' + (base / 'clocks_only.sdc').as_posix() + '}',
        'read_sdc {' + (base / 'held_only.sdc').as_posix() + '}',
        'update_timing -mode final -check_corner slow',
    ]
    from_q = '-from [get_pins {' + sc + '.' + sp + '}]'
    for label, target in (
        ('q_to_q', '-to [get_pins {' + dc + '.' + dp + '}]'),
        ('q_to_net', '-to [get_nets {' + dst + '}]'),
        ('q_to_d', '-to [get_pins {' + dc + '.' + data + '}]'),
        ('q_fanout', ''),
    ):
        lines += ['report_timing_path -file ' + label + '.rpt ' + from_q + ' ' + target + ' -ep_num 24000 -path_num 2']
    lines += ['puts PIN_PROBE_COMPLETE', 'exit 0']
    (out / 'run.tcl').write_text('\n'.join(lines) + '\n')
    (out / 'identity.json').write_text(json.dumps({'source': src, 'source_q': sc + '.' + sp,
        'target': dst, 'target_q': dc + '.' + dp, 'target_d': dc + '.' + data,
        'db_sha256': sha(db), 'netlist_sha256': sha(netlist),
        'script_sha256': sha(Path(__file__)), 'physical_cell_count': len(cells),
        'registered_net_count': len(outputs)}, indent=2) + '\n')
    print(out)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--probe')
    parser.add_argument('--prepare')
    parser.add_argument('--check')
    parser.add_argument('--selftest', action='store_true')
    args = parser.parse_args()
    if args.probe:
        probe(args.probe)
    elif args.prepare:
        prepare(args.prepare)
    elif args.check:
        raise SystemExit(check(args.check))
    elif args.selftest:
        raise SystemExit(selftest())
