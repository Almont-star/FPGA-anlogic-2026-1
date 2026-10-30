"""Post-build evidence audit. Passing STA is not board or full CDC signoff."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()

def load(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))

def aliases_from_rtl(contract):
    """Only continuous assignment bit identities, never sequential copies."""
    rtl = (ROOT.parent / contract['rtl']).read_text()
    instance = contract['instance']
    widths = {}
    for match in re.finditer(r'\b(?:wire|reg)\s*\[(\d+):(\d+)\]\s*(\w+(?:\s*,\s*\w+)*)', rtl):
        width = abs(int(match[1])-int(match[2]))+1
        for name in re.findall(r'\w+', match[3]): widths[name] = width
    for match in re.finditer(r'\b(?:wire|reg|input\s+wire|output\s+wire|output\s+reg)\s*(?:\[(\d+):(\d+)\])?\s*([^;()]+);', rtl):
        width = abs(int(match[1]) - int(match[2])) + 1 if match[1] else 1
        for name in match[3].split(','):
            name = name.strip().split('=')[0].strip()
            if re.fullmatch(r'\w+', name): widths.setdefault(name, width)
    # Public declaration widths with symbolic PAYLOAD_BITS are established by
    # the explicit contract and checked against the RTL localparam below.
    for key in ('normal_mailbox', 'fast_mailbox', 'status_mailbox', 'command_mailbox', 'reply_mailbox'):
        if key in contract:
            item = contract[key]
            for side in ('from', 'to'):
                widths[item[side].split('/')[-1]] = item['width']

    def bits(token):
        constant = re.fullmatch(r"(\d+)'b([01]+)", token.strip())
        if constant: return ['#' + value for value in constant[2].zfill(int(constant[1]))[::-1]]
        match = re.fullmatch(r'(\w+)(?:\[(\d+)(?::(\d+))?\])?', token.strip())
        if not match: return []
        name = match[1]
        if match[2]:
            hi, lo = int(match[2]), int(match[3] or match[2])
            return [f'{instance}/{name}[{i}]' for i in range(lo, hi + 1)]
        width = widths.get(name, 1)
        return [f'{instance}/{name}' + (f'[{i}]' if width > 1 else '') for i in range(width)]

    graph = {}
    assignments = list(re.finditer(r'\bassign\s+(\{[^{};]+\}|\w+(?:\[\d+(?::\d+)?\])?)\s*=\s*([^;]+);', rtl))
    for statement in re.finditer(r'\bwire\b([^;]+);', rtl):
        for clause in statement[1].split(','):
            match = re.fullmatch(r'\s*(?:\[\d+:\d+\])?\s*(\w+)\s*=\s*(\w+(?:\[\d+(?::\d+)?\])?)\s*', clause)
            if match: assignments.append(match)
    for assignment in assignments:
        lhs, rhs = assignment[1].strip(), assignment[2].strip()
        dest = [b for token in reversed(lhs[1:-1].split(',')) for b in bits(token)] if lhs.startswith('{') else bits(lhs)
        source = [b for token in reversed(rhs[1:-1].split(',')) for b in bits(token)] if rhs.startswith('{') and rhs.endswith('}') else bits(rhs)
        if not source or len(source) != len(dest): continue
        for a, b in zip(source, dest):
            if a.startswith('#') or b.startswith('#'): continue
            graph.setdefault(a, set()).add(b); graph.setdefault(b, set()).add(a)
    wrapper = (ROOT / 'integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v').read_text(encoding='utf-8-sig')
    block = re.search(r'\b' + re.escape(instance) + r'\s*\((.*?)\);', wrapper, re.S)
    if block:
        for port, net in re.findall(r'\.([A-Za-z0-9_]+)\s*\(\s*([A-Za-z0-9_]+)\s*\)', block[1]):
            if not port.startswith('O_'): continue
            width = widths.get(port, 1)
            for index, a in enumerate(bits(port)):
                if a not in graph: continue
                b = net + (f'[{index}]' if width > 1 else '')
                graph.setdefault(a, set()).add(b); graph.setdefault(b, set()).add(a)
    result = {}
    for start in graph:
        seen, todo = {start}, [start]
        while todo:
            for other in graph.get(todo.pop(), ()):
                if other not in seen: seen.add(other); todo.append(other)
        result[start] = sorted(seen - {start})
    return result


def expected_policy():
    baseline = load(ROOT.parent / 'BASELINE_L09.json')
    inherited = load(Path(baseline['baseline']) / 'video/scripts/video_cdc_policy.json')
    contracts = [load(ROOT.parent / 'l10' / (name + '_cdc_contract.json')) for name in ('snapshot', 'overlay')]
    snapshot, overlay = contracts
    assert all(x['interface_frozen'] and x['schema'] == 1 for x in contracts)
    core = (ROOT / 'rtl/ai_snapshot_control.v').read_text()
    top = (ROOT / 'integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v').read_text(encoding='utf-8-sig')
    assert 'reg [100:0] status_mailbox_cap' in core and 'reg [65:0] command_mailbox_sys' in core
    assert re.search(r'assign\s+O_control_state\s*=\s*\{1\x27b0,\s*status_sys\[67:66\]\}', core)
    assert '.O_control_state(S_ai_control_state)' in top and '.I_control_state(S_ai_control_state)' in top
    assert 'cnn_roi_overlay #(.CONTROLLED(1)) u_cnn_roi_overlay(' in top
    assert '.O_mode_enabled(S_ai_mode_enabled),.O_mode_epoch(S_ai_mode_epoch)' in top
    assert '.I_ai_enable(S_ai_mode_enabled),.I_mode_epoch(S_ai_mode_epoch)' in top
    assert 'localparam PAYLOAD_BITS=322;' in (ROOT / 'rtl/cnn_roi_overlay.v').read_text()
    obsolete = ('u_image_snapshot/', 'u_cnn_roi_overlay/')
    policy = {k: v for k, v in inherited.items() if k not in ('RequiredRegisters', 'RequiredStagePairs', 'MailboxSourceRegisters')}
    policy.update(Generation='L10_contracts', Approved=False, FullCdcSignoff=False,
                  ApprovalSource='Contract-derived structural audit only; no physical CDC/MTBF approval',
                  RequiredRegisters=[x for x in inherited['RequiredRegisters'] if not x.startswith(obsolete)],
                  RequiredStagePairs=[x for x in inherited['RequiredStagePairs'] if not x['From'].startswith(obsolete)],
                  HeldPayloadPaths=[], HeldControlPaths=[], FirstStageCrossings=[], RegisterAliases={},
                  RegisterCanonical={}, ConstantExclusions=[], PrunedDestinations=[],
                  ContractSHA256={f'l10/{name}_cdc_contract.json': sha(ROOT.parent / 'l10' / (name + '_cdc_contract.json')) for name in ('snapshot', 'overlay')},
                  ContractRTLHash={x['rtl']: sha(ROOT.parent / x['rtl']) for x in contracts},
                  RemovedLegacyObjects=[x for x in inherited['RequiredRegisters'] + inherited['MailboxSourceRegisters'] if x.startswith('u_image_snapshot/')],
                  SnapshotOwnership='L10 dual ERAM banks, cap arbitration, claim/retire command and held reply; active lock immutable until release',
                  CnnResultMailbox='322-bit normal result plus independent 33-bit fast mode/epoch; SOF applies visible mode; obsolete payload is ACKed/discarded')
    aliases = {}
    held = []
    for contract in contracts:
        policy['RequiredRegisters'] += contract['RequiredRegisters']
        policy['RequiredStagePairs'] += contract['RequiredStagePairs']
        aliases.update(aliases_from_rtl(contract))
        for crossing in contract['FirstStageCrossings']:
            if crossing['To'].endswith('/tx_busy_meta_cap'):
                # O_busy is the exact decode state!=IDLE, not a source flop.
                assert re.search(r'assign\s+O_busy\s*=\s*state\s*!=\s*IDLE', (ROOT / 'rtl/image_frame_tx.v').read_text())
                for bit in range(4):
                    policy['FirstStageCrossings'].append({'From': f'u_image_tx/state[{bit}]', 'To': crossing['To']})
            else:
                policy['FirstStageCrossings'].append({'From': crossing['From'], 'To': crossing['To']})
    for mailbox in snapshot['HeldMailboxes']:
        assert len(mailbox['bits']) == mailbox['width']
        for bit in mailbox['bits']:
            policy['HeldPayloadPaths'].append({'From': bit['From'], 'To': bit['To'], 'MaxDelayNs': 10.0})
    overlay_rtl = (ROOT / overlay['rtl'].removeprefix('video/')).read_text()
    # The epoch is consumed before capture, in the equality comparator and ACK
    # logic. Its displayed copy has no consumer and therefore no physical FF.
    assert len(re.findall(r'\bresult_epoch\b', overlay_rtl)) == 2
    assert 'mailbox[321:290]!=next_mode[31:0]' in overlay_rtl
    assert 'mailbox[321:290]==next_mode[31:0]' in overlay_rtl
    assert 'displayed<=mailbox;' in overlay_rtl and 'displayed<=0;' in overlay_rtl
    # TD may name the manual-source FF through a constant-string mux output.
    # Prove its polarity from both exact ASCII alternatives; observation alone
    # is insufficient, and a complemented text bit is never an identity alias.
    text_mux = re.search(r'source_text\s*=\s*result_manual\s*\?\s*"([^"]*)"\s*:\s*"([^"]*)"\s*;', overlay_rtl)
    assert text_mux and all(len(value.encode('ascii')) == 30 for value in text_mux.groups())
    true_value, false_value = (int.from_bytes(value.encode('ascii'), 'big') for value in text_mux.groups())
    assert (true_value >> 201) & 1 == 1 and (false_value >> 201) & 1 == 0
    manual, text_bit = 'u_cnn_roi_overlay/result_manual', 'u_cnn_roi_overlay/source_text[201]'
    aliases.setdefault(manual, []).append(text_bit); aliases.setdefault(text_bit, []).append(manual)
    policy['CombinationalIdentityProof'] = {'Expression': 'source_text=result_manual?true_ascii:false_ascii',
        'TrueASCII': text_mux[1], 'FalseASCII': text_mux[2], 'Width': 240,
        'Bit': 201, 'TrueBit': 1, 'FalseBit': 0,
        'Identity': [manual, text_bit],
        'Scope': 'Additional exact RTL truth-table identity, not an arbitrary vendor alias or a sequential copy'}
    for bit in overlay['normal_mailbox']['bits']:
        if bit['bit'] == 289:
            policy['ConstantExclusions'].append({'From': bit['from'], 'To': bit['to'], 'Value': 0,
                'Proof': 'core O_control_state={1b0,status_sys[67:66]}; direct fixed wrapper connection; normal control_state[2] is displayed[289]'})
            continue
        if bit['bit'] >= 290:
            policy['PrunedDestinations'].append({'Register': bit['to'],
                'Proof': 'result_epoch only occurs in its declaration and displayed unpack; comparator reads held mailbox directly'})
            continue
        policy['HeldPayloadPaths'].append({'From': bit['from'], 'To': bit['to'], 'MaxDelayNs': 10.0})
        for alias in bit['legal_destination_aliases']:
            assert alias in aliases.get(bit['to'], []), 'contract alias differs from RTL: ' + alias
    for bit in overlay['fast_mailbox']['bits']:
        for target in (bit['to'], bit['sof_direct_to']):
            policy['HeldPayloadPaths'].append({'From': bit['from'], 'To': target, 'MaxDelayNs': 10.0})
    displayed = [f'u_cnn_roi_overlay/displayed[{i}]' for i in range(289)]
    policy['HeldControlPaths'] = [{
        'Name': 'normal_epoch_compare',
        'FromRegisters': [f'u_cnn_roi_overlay/mailbox[{i}]' for i in range(290, 322)],
        'ToRegisters': displayed + ['u_cnn_roi_overlay/ack_toggle'],
        'MaxDelayNs': 10.0,
        'Proof': 'Held epoch comparator controls every functional displayed FF write/hold and obsolete-request ACK; no displayed epoch FF is substituted'}]
    # Only the contract's inductive equality proof permits this sequential alias.
    classes = snapshot['SequentialEquivalenceClasses']
    expected_classes = [
        ['u_ai_snapshot_control/cap_enabled', 'u_ai_snapshot_control/cap_epoch[0]'],
        ['u_ai_snapshot_control/status_mailbox_cap[100]', 'u_ai_snapshot_control/status_mailbox_cap[68]'],
        ['u_ai_snapshot_control/status_sys[100]', 'u_ai_snapshot_control/status_sys[68]']]
    assert [x['registers'] for x in classes] == expected_classes
    assert sha(ROOT.parent / snapshot['rtl']).lower() == snapshot['validation']['source_sha256'][snapshot['rtl']].lower()
    assert snapshot['validation']['all_8_vvp_exits'] == 0 and len(snapshot['validation']['clock_cases']) == 8
    equivalents = expected_classes + [
        ['u_cnn_roi_overlay/mode_mailbox[32]', 'u_cnn_roi_overlay/mode_mailbox[0]'],
        ['u_cnn_roi_overlay/desired_mode[32]', 'u_cnn_roi_overlay/desired_mode[0]'],
        ['u_cnn_roi_overlay/display_epoch[0]', 'u_cnn_roi_overlay/display_enable']]
    assert 'source_mode={effective_enable,effective_epoch}' in overlay_rtl
    assert 'mode_mailbox<=source_mode;mode_request_toggle<=!mode_request_toggle;' in overlay_rtl
    assert 'desired_mode<=RESET_MODE;display_enable<=!CONTROLLED;display_epoch<=0;' in overlay_rtl
    assert 'desired_mode<=mode_mailbox;' in overlay_rtl
    assert 'display_enable<=next_mode[32];display_epoch<=next_mode[31:0];' in overlay_rtl
    policy['SequentialEquivalenceProof'] = {
        'Snapshot': classes,
        'Overlay': 'Wrapper CONTROLLED=1; source enable equals epoch[0] by snapshot proof; equal zero reset and identical vector capture/enable preserve equality in mode_mailbox, desired_mode and display mode',
        'Classes': equivalents}
    for a, b in equivalents:
        aliases.setdefault(a, []).append(b); aliases.setdefault(b, []).append(a)
    # Close the identity graph, including public output aliases, before accepting
    # any vendor result. There is no search for a conveniently existing FF.
    for name in list(aliases):
        seen, todo = {name}, [name]
        while todo:
            for other in aliases.get(todo.pop(), []):
                if other not in seen: seen.add(other); todo.append(other)
        aliases[name] = sorted(seen - {name})
    policy['RegisterCanonical'] = {a: b for a, b in equivalents[1:]}
    display_mode = ['u_cnn_roi_overlay/display_enable'] + [f'u_cnn_roi_overlay/display_epoch[{i}]' for i in range(1, 32)]
    fast_sources = [f'u_cnn_roi_overlay/mode_mailbox[{i}]' for i in range(33)]
    # next_mode drives the normal ACK comparator, mode_changed and every
    # displayed clear/hold enable, besides its two direct vector captures.
    policy['HeldControlPaths'].append({
        'Name': 'fast_mode_epoch_control', 'FromRegisters': fast_sources,
        'ToRegisters': displayed + ['u_cnn_roi_overlay/ack_toggle'] + display_mode + [f'u_cnn_roi_overlay/desired_mode[{i}]' for i in range(32)],
        'PerSourceTargets': {f'u_cnn_roi_overlay/mode_mailbox[{i}]': displayed + ['u_cnn_roi_overlay/ack_toggle', display_mode[i], f'u_cnn_roi_overlay/desired_mode[{i}]'] for i in range(32)},
        'MaxDelayNs': 10.0,
        'Proof': 'On mode_pending, next_mode supplies the selected display-mode data bit and desired-mode bit. mode_pending dominates mode_changed, so other display-mode bits have no fast-source control path. Every fast source affects all displayed clear/data and CE paths plus normal ACK. Independent no-to discovery must reproduce these exact FF consumers and all reported D/CE endpoints.'})
    for group in policy['HeldControlPaths']:
        held += group['FromRegisters'] + group['ToRegisters']
    # Audit both the captured epoch and its held mailbox. Published_fields is a
    # sequential copy and is deliberately not accepted as an identity alias.
    policy['CapturedEpochRegisters'] = [f'u_cnn_roi_overlay/conversion_fields[{i}]' for i in range(250, 282)]
    held += policy['CapturedEpochRegisters']
    held += [side for x in policy['HeldPayloadPaths'] for side in (x['From'], x['To'])]
    held += [x['From'] for x in policy['FirstStageCrossings']]
    policy['MailboxSourceRegisters'] = list(dict.fromkeys(held))
    required = policy['RequiredRegisters'] + policy['ExtensionRequiredRegisters'] + policy['MailboxSourceRegisters']
    policy['RegisterAliases'] = {name: aliases[name] for name in required if aliases.get(name)}
    policy['ReplacementChannels'] = ['status request/ACK plus status held bus', 'claim/retire request/ACK plus command and reply held buses', 'TX busy level synchronizer', 'dual-clock bank RAM ownership']
    policy['TimingEvidenceRequired'] = {
        'Mode': 'independent imported routed DB; clear_sdc -user; same clock definitions; exact held-only max10; no implementation or DB writeback',
        'Vendor': 'SWUG105 4.3.6, 4.9.2, 4.9.7; SWUG200 3.11: datapath_only includes clk2q, route and setup, automatically cuts hold',
        'Scope': 'additional held setup bound only; baseline STA, reset/synchronizer topology and MTBF require separate evidence',
        'BaselineAsyncGroups': 'retained in implementation; SYS/CSI SMD is masked there and is not claimed effective'}
    return policy


def canonical(name, policy):
    return policy['RegisterCanonical'].get(name, name)


def held_constraints(policy):
    lines = []
    for item in policy['HeldPayloadPaths']:
        lines.append('set_max_delay -from [get_regs {' + canonical(item['From'], policy) + '}] -to [get_regs {' + canonical(item['To'], policy) + '}] -datapath_only %.3f' % item['MaxDelayNs'])
    for group in policy['HeldControlPaths']:
        source = ' '.join(dict.fromkeys(canonical(x, policy) for x in group['FromRegisters']))
        target = ' '.join(dict.fromkeys(canonical(x, policy) for x in group['ToRegisters']))
        lines.append('# ' + group['Name'] + ': held comparator fanout, including FF write enable and obsolete ACK.')
        lines.append('set_max_delay -from [get_regs {' + source + '}] -to [get_regs {' + target + '}] -datapath_only %.3f' % group['MaxDelayNs'])
    return list(dict.fromkeys(lines))


def sdc_for_policy(policy):
    # Existing physical pin/clock files and video_extensions.sdc stay untouched.
    lines = ['# L10 additions only; five frozen physical constraints remain byte-identical.',
             'set_false_path -from [get_ports {I_link_ack}] -to [get_regs {u_image_tx/u_byte_tx/ack_meta}]',
             'set_false_path -from [get_ports {I_link_return}] -to [get_regs {u_image_tx/u_uart_rx/rx_meta}]',
             'set_false_path -from [get_ports {I_link_return}] -to [get_regs {u_cnn_result_rx/u_uart_rx/rx_meta}]']
    for name in [f'O_link_data[{i}]' for i in range(8)] + ['O_link_req']:
        lines.append(f'set_max_delay -from [get_clocks {{sys_clk_50m}}] -to [get_ports {{{name}}}] -datapath_only 20.000')
    for item in policy['FirstStageCrossings']:
        lines.append('set_false_path -from [get_regs {' + item['From'] + '}] -to [get_regs {' + item['To'] + '}]')
    lines += ['# Original SYS/CSI async groups mask their SMD in implementation STA.',
              '# Mandatory independent routed focused_held audit verifies actual held bounds.']
    lines += held_constraints(policy)
    lines.append('# Constant exclusions are proven by fixed RTL/top bit mappings in video_cdc_policy.json.')
    return '\n'.join(lines) + '\n'


def check_policy(write=False):
    policy = expected_policy()
    sdc = sdc_for_policy(policy)
    if write:
        (ROOT / 'scripts/video_cdc_policy.json').write_text(json.dumps(policy, indent=2) + '\n')
        (ROOT / 'integration/video_image.sdc').write_text(sdc)
    assert load(ROOT / 'scripts/video_cdc_policy.json') == policy, 'L10 policy differs from contracts/current RTL'
    assert (ROOT / 'integration/video_image.sdc').read_text() == sdc, 'L10 SDC differs from exact contract paths'
    return policy


def mailbox_names(name, policy):
    values = [name, *policy['RegisterAliases'].get(name, [])]
    return set(values + ['{' + x + '}' for x in values])


def frozen_clock_lines():
    path = ROOT / 'integration/video_source/fpga/xt_vision/td_project/camera_to_dsi_display.sdc'
    lines = [line for line in path.read_text().splitlines()
             if re.match(r'^(create_clock|create_generated_clock|derive_clocks|rename_clock)\b', line)]
    assert len(lines) == 8 and 'derive_clocks' in lines, 'Unexpected frozen clock definitions'
    return path, lines


def focused_requests(policy):
    requests, seen = [], set()
    for item in policy['HeldPayloadPaths']:
        pair = tuple(canonical(item[key], policy) for key in ('From', 'To'))
        if pair in seen: continue
        seen.add(pair)
        requests.append({'kind': 'data', 'source': pair[0], 'targets': [pair[1]], 'max_ns': item['MaxDelayNs']})
    for group in policy['HeldControlPaths']:
        for name in dict.fromkeys(canonical(x, policy) for x in group['FromRegisters']):
            requests.append({'kind': 'control_fanout', 'source': name,
                'targets': list(dict.fromkeys(canonical(x, policy) for x in group.get('PerSourceTargets', {}).get(name, group['ToRegisters']))),
                'max_ns': group['MaxDelayNs'], 'destination_clock': 'HDMI_PIXEL_CLK'})
    for i, request in enumerate(requests): request['report'] = f'path_{i:04d}.rpt'
    return requests


def focused_inputs(policy):
    clock_path, _ = frozen_clock_lines()
    inputs = [Path(__file__), ROOT / 'scripts/video_cdc_policy.json', ROOT / 'integration/video_image.sdc', clock_path,
              ROOT / 'integration/build_frozen_video.ps1',
              ROOT / 'integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v']
    inputs += [ROOT.parent / name for name in {**policy['ContractSHA256'], **policy['ContractRTLHash']}]
    prep = load(ROOT / 'integration/video_preparation.json')
    inputs += [ROOT / 'integration/video_source' / x['Path'] for x in prep['OriginalConstraints']]
    return {str(p.resolve()): sha(p) for p in inputs}


def emit_focused(db, out, mode, td_home):
    """Generate literal top-level TD commands: native report wrappers lose proc args."""
    policy = check_policy()
    db, out, td_home = Path(db).resolve(), Path(out).resolve(), Path(td_home).resolve()
    assert db.is_file(), 'Missing completed implementation DB'
    assert not out.exists(), 'Preserve previous focused evidence: ' + str(out)
    clock_path, clocks = frozen_clock_lines()
    requests = focused_requests(policy)
    artifacts = [db] + sorted(db.parent.glob('*.bit'))
    metadata = {'schema': 1, 'mode': mode, 'scope': 'ADDITIONAL_HELD_SETUP_ONLY',
        'board_verified': False, 'full_cdc_signoff': False, 'db': str(db), 'db_sha256': sha(db),
        'inputs': focused_inputs(policy),
        'implementation_artifacts_before': {str(p.resolve()): sha(p) for p in artifacts},
        'tool': str(td_home / 'bin/td_commands_prompt.exe'),
        'tool_sha256': sha(td_home / 'bin/td_commands_prompt.exe'),
        'clock_lines': clocks, 'requests': requests}
    out.mkdir(parents=True)
    (out / 'request.json').write_text(json.dumps(metadata, indent=2) + '\n')
    (out / 'clocks_only.sdc').write_text('\n'.join(clocks) + '\n')
    (out / 'held_only.sdc').write_text('\n'.join(held_constraints(policy)) + '\n')
    def q(p):
        value = Path(p).as_posix()
        assert not any(x in value for x in '{}\n\r')
        return '{' + value + '}'
    prefix = ['# Independent read-only DB analysis. SWUG105 4.3.6 / 4.9.2 / 4.9.7.',
        '# No DefaultFlow, routing, bitgen or export_db. Literal TD arguments are intentional.',
        'cd ' + q(out), 'import_device ph1_35p.db -package PH1P35MDG324 -speed 3',
        'import_db ' + q(db)]
    timing_mode = 'final' if mode == 'routed' else 'basic'
    baseline = ['if {[file exists ' + q(out / 'baseline_started.txt') + ']} {error {Preserve baseline evidence}}',
        'set marker [open ' + q(out / 'baseline_started.txt') + ' w]; puts $marker started; close $marker'] + prefix + [
        'export_sdc -file original_user.sdc', 'update_timing -mode ' + timing_mode,
        'report_clock_summary -file original_clocks.rpt',
        'report_timing_path -file baseline_sys_pix.rpt -from [get_regs {u_cnn_roi_overlay/mode_mailbox[1]}] -to [get_regs {u_cnn_roi_overlay/desired_mode[1]}] -ep_num 1 -path_num 1',
        'report_timing_path -file baseline_cap.rpt -from [get_regs {u_ai_snapshot_control/cap_epoch[0]}] -to [get_regs {u_ai_snapshot_control/cap_epoch[0]}] -ep_num 1 -path_num 1',
        'set marker [open baseline_complete.txt w]; puts $marker BASELINE_CLOCKS_COMPLETE; close $marker', 'exit 0']
    (out / 'baseline.tcl').write_text('\n'.join(baseline) + '\n')
    lines = [
        'if {[file exists ' + q(out / 'started.txt') + ']} {error {Preserve previous focused run}}',
        'set marker [open ' + q(out / 'started.txt') + ' w]; puts $marker started; close $marker'] + prefix + [
        '# MUST clear before the first timer starts. A later clear loses clock binding in TD 6.2.',
        'clear_sdc -user', 'read_sdc clocks_only.sdc', 'read_sdc held_only.sdc',
        'update_timing -mode ' + timing_mode,
        'export_sdc -file focused_user.sdc', 'report_clock_summary -file focused_clocks.rpt',
        'report_timing_summary -file focused_summary.rpt']
    # Exact cardinality and legal physical name are checked for every logical
    # object. Canonical is preselected by proof; never try alternate FF names.
    lines += ['set objects [open focused_objects.txt w]']
    names = list(dict.fromkeys(policy['RequiredRegisters'] + policy['ExtensionRequiredRegisters'] + policy['MailboxSourceRegisters']))
    for name in names:
        query = canonical(name, policy)
        lines += ['set found [get_regs {' + query + '}]',
                  'if {[llength $found] != 1} {error {Exact focused object missing: ' + name + '}}',
                  'puts $objects "' + name.replace('[', '\\[').replace(']', '\\]') + '|$found"']
    lines += ['close $objects']
    for corner in ('slow', 'fast'):
        lines += ['update_timing -mode ' + timing_mode + ' -check_corner ' + corner,
                  'report_timing_summary -file ' + corner + '_summary.rpt']
        for request in requests:
            command = 'report_timing_path -file ' + corner + '_' + request['report'] + ' -from [get_regs {' + request['source'] + '}]'
            if request['kind'] == 'data': command += ' -to [get_regs {' + request['targets'][0] + '}]'
            # No -to for control discovery: an unlisted real PIX consumer fails.
            lines.append(command + ' -ep_num 24000 -path_num 1')
    lines += ['set marker [open complete.txt w]; puts $marker FOCUSED_HELD_REPORTS_COMPLETE; close $marker',
              'puts FOCUSED_HELD_REPORTS_COMPLETE', 'exit 0']
    (out / 'run.tcl').write_text('\n'.join(lines) + '\n')
    print('FOCUSED_PREPARED ' + str(out / 'run.tcl'))


def clock_signature(path):
    # Keep the whole vendor clock tree except its timestamp. This includes
    # periods, waveforms, generated clock masters, edge polarity and targets.
    text = path.read_text(errors='replace')
    return '\n'.join(line.rstrip() for line in text.splitlines()
                     if not re.match(r'^Generated\s*:', line) and line.strip())


def timing_pin_name(pin):
    return re.sub(r'_reg(?=\[|$)', '', pin.rsplit('.', 1)[0])


def clock_waveforms(text):
    result = {}
    pattern = r'triggered by clock (\S+)\s*\{\s*rise@([\d.-]+)ns\s+fall@([\d.-]+)ns\s+period=([\d.-]+)\s*\}'
    for clock, rise, fall, period in re.findall(pattern, text):
        value = (float(rise), float(fall), float(period))
        assert clock not in result or result[clock] == value, 'Inconsistent clock waveform: ' + clock
        result[clock] = value
    return result


def validate_held_report(report, request, policy, waveforms, corner):
    selected, failures, worst, selected_pins = [], [], None, set()
    for group in re.split(r'(?m)(?=^Path Group\s*:)', report)[1:]:
        group_selected = 0
        smd = bool(re.search(r'^Type\s*:\s*SMD\s*$', group, re.M))
        max_stats = re.search(r'^Max\s*:\s*SWNS\s+([\d.-]+)ns,\s*STNS\s+([\d.-]+)ns,\s*(\d+) Viol Endpoints', group, re.M)
        endpoint_count = re.search(r'^Max[^\n]*,\s*(\d+) Total Endpoints,\s*(\d+) Paths Analyzed', group, re.M)
        for block in re.split(r'(?m)(?=^Slack\s*:)', group)[1:]:
            if not re.search(r'^Check Type\s*:\s*setup\s*$', block, re.M): continue
            source = re.search(r'^Begin Point\s*:\s*(\S+).*?clock (\S+)', block, re.M)
            target = re.search(r'^End Point\s*:\s*(\S+).*?clock (\S+)', block, re.M)
            if not source or not target: continue
            if request['kind'] == 'control_fanout' and target[2] != request['destination_clock']: continue
            budget = re.search(r'^Budget\s*:\s*([\d.-]+)ns', block, re.M)
            delay = re.search(r'^Data Path Delay\s*:\s*([\d.-]+)ns', block, re.M)
            slack = re.search(r'^Slack\s*:\s*([\d.-]+)ns', block, re.M)
            process = re.search(r'^Process\s*:\s*(\S+)', block, re.M)
            a, b = timing_pin_name(source[1]), timing_pin_name(target[1])
            targets = [x for x in request['targets'] if b in mailbox_names(x, policy)]
            actual_waves = clock_waveforms('\n'.join(block.splitlines()[:5]))
            valid = (smd and max_stats and float(max_stats[1]) >= 0 and float(max_stats[2]) == 0 and int(max_stats[3]) == 0
                and a in mailbox_names(request['source'], policy) and len(targets) == 1
                and source[2] == ('MIPI_RX_BYTE_CLK' if request['source'].startswith('u_ai_snapshot_control/') and '/command_mailbox_sys[' not in request['source'] else 'sys_clk_50m')
                and target[2] == ('MIPI_RX_BYTE_CLK' if '/command_mailbox_sys[' in request['source'] else 'sys_clk_50m' if request['source'].startswith('u_ai_snapshot_control/') else 'HDMI_PIXEL_CLK')
                and set(actual_waves) == {source[2], target[2]} and all(waveforms.get(k) == v for k, v in actual_waves.items())
                and budget and float(budget[1]) == request['max_ns']
                and delay and float(delay[1]) <= request['max_ns']
                and slack and float(slack[1]) >= 0 and process and process[1].lower().startswith(corner))
            if not valid:
                failures.append({'source': a, 'target': b, 'reason': 'SMD/statistics/corner/clock/waveform/budget/path mismatch'})
            else:
                pin = (targets[0], target[1].rsplit('.', 1)[-1])
                if pin in selected_pins: failures.append({'reason': 'duplicate physical endpoint pin', 'pin': pin})
                selected_pins.add(pin)
                selected.append(targets[0]); group_selected += 1
                worst = float(slack[1]) if worst is None else min(worst, float(slack[1]))
        if group_selected and (not endpoint_count or int(endpoint_count[1]) != group_selected or int(endpoint_count[2]) < group_selected):
            failures.append({'reason': 'report truncation or missing physical D/CE endpoint pins', 'validated': group_selected})
    if set(selected) != set(request['targets']):
        failures.append({'reason': 'missing, duplicate or unexpected functional endpoints',
            'expected': len(request['targets']), 'validated': len(selected)})
    return selected, failures, worst


def check_focused(out, require_routed=True, write=False):
    """Fail closed on missing paths, extra control consumers, clock drift or stale evidence."""
    out = Path(out).resolve()
    checks, failures = {}, []
    data = load(out / 'request.json')
    policy = check_policy()
    checks['requests_current'] = data['requests'] == focused_requests(policy)
    checks['routed_required'] = data['mode'] == 'routed' if require_routed else data['mode'] in ('routed', 'syn')
    checks['source_hashes_current'] = all(Path(p).is_file() and sha(Path(p)) == h for p, h in data['inputs'].items())
    checks['exact_input_inventory'] = data['inputs'] == focused_inputs(policy)
    checks['tool_current'] = sha(Path(data['tool'])) == data['tool_sha256']
    checks['implementation_artifacts_unchanged'] = all(Path(p).is_file() and sha(Path(p)) == h for p, h in data['implementation_artifacts_before'].items())
    db = Path(data['db']).resolve()
    checks['exact_database_identity'] = sha(db) == data['db_sha256'] and data['implementation_artifacts_before'].get(str(db)) == data['db_sha256']
    if require_routed:
        expected_db = out.parent / 'camera_to_dsi_display_pr.db'
        checks['routed_build_database'] = db == expected_db and set(data['implementation_artifacts_before']) == {str(db), *(str(p) for p in out.parent.glob('*.bit'))} and len(list(out.parent.glob('*.bit'))) == 2
    checks['completed'] = (out / 'complete.txt').read_text().strip() == 'FOCUSED_HELD_REPORTS_COMPLETE'
    checks['baseline_completed'] = (out / 'baseline_complete.txt').read_text().strip() == 'BASELINE_CLOCKS_COMPLETE'
    checks['identical_clock_tree'] = clock_signature(out / 'original_clocks.rpt') == clock_signature(out / 'focused_clocks.rpt')
    _, clocks = frozen_clock_lines()
    checks['identical_clock_definitions'] = data['clock_lines'] == clocks == (out / 'clocks_only.sdc').read_text().splitlines()
    checks['exact_held_constraints'] = (out / 'held_only.sdc').read_text() == '\n'.join(held_constraints(policy)) + '\n'
    effective = [line.strip() for line in (out / 'focused_user.sdc').read_text().splitlines() if line.strip() and not line.startswith('#')]
    expected = clocks + [line for line in held_constraints(policy) if not line.startswith('#')]
    checks['effective_focused_sdc_exact'] = effective == expected
    original_clocks = [line for line in (out / 'original_user.sdc').read_text().splitlines()
                       if re.match(r'^(create_clock|create_generated_clock|derive_clocks|rename_clock)\b', line)]
    checks['original_clock_definitions_identical'] = original_clocks == clocks
    waveforms = clock_waveforms((out / 'baseline_sys_pix.rpt').read_text() + (out / 'baseline_cap.rpt').read_text())
    checks['baseline_real_clock_waveforms'] = set(waveforms) == {'sys_clk_50m', 'HDMI_PIXEL_CLK', 'MIPI_RX_BYTE_CLK'}
    summary = (out / 'focused_summary.rpt').read_text(errors='replace')
    checks['analysis_stage_and_corners'] = ('Confidence          : ' + ('Routed' if data['mode'] == 'routed' else 'Synthesized') in summary
        and 'Both (Slow and Fast)' in summary and bool(re.search(r'Slow\s*\|\s*yes\s+yes', summary))
        and bool(re.search(r'Fast\s*\|\s*yes\s+yes', summary)))
    rows = [line.split('|', 1) for line in (out / 'focused_objects.txt').read_text().splitlines()]
    names = list(dict.fromkeys(policy['RequiredRegisters'] + policy['ExtensionRequiredRegisters'] + policy['MailboxSourceRegisters']))
    checks['exact_objects'] = len(rows) == len(names) and all(len(row) == 2 and row[0] == name and row[1] in mailbox_names(name, policy) for row, name in zip(rows, names))
    worst = None
    pairs, pins = 0, 0
    for corner in ('slow', 'fast'):
        corner_summary = (out / (corner + '_summary.rpt')).read_text(errors='replace')
        checks[corner + '_corner_analyzed'] = bool(re.search(corner.title() + r'\s*\|\s*yes\s+yes', corner_summary))
        for request in data['requests']:
            filename = corner + '_' + request['report']
            selected, errors, slack = validate_held_report((out / filename).read_text(errors='replace'), request, policy, waveforms, corner)
            failures += [dict(error, report=filename) for error in errors]
            pairs += len(set(selected)); pins += len(selected)
            if slack is not None: worst = slack if worst is None else min(worst, slack)
    checks['all_real_held_paths_max10'] = not failures and pairs == 2 * sum(len(x['targets']) for x in data['requests'])
    result = {'schema': 1, 'passed': all(checks.values()), 'checks': checks, 'failures': failures,
        'mode': data['mode'], 'scope': data['scope'], 'validated_source_endpoint_pairs': pairs,
        'validated_physical_endpoint_pins': pins,
        'worst_slack_ns': worst, 'db_sha256': data['db_sha256'],
        'board_verified': False, 'full_cdc_signoff': False,
        'evidence_sha256': {str(p): sha(p) for p in sorted(out.iterdir()) if p.is_file() and p.name != 'audit.json'}}
    if write:
        target = out / 'audit.json'
        if target.exists():
            assert load(target) == result, 'Preserve existing focused audit: ' + str(target)
        else:
            target.write_text(json.dumps(result, indent=2) + '\n')
    return result


def audit(tag, apps_tag, tests_tag='L10_r1'):
    build = ROOT / "builds" / ("video_" + tag)
    checks = {}
    manifest = load(build / "source_manifest.json")
    changed = [x["Path"] for x in manifest if not Path(x["Path"]).is_file()
               or sha(Path(x["Path"])) != x["SHA256"].upper()]
    checks["manifest_matches_current_inputs"] = not changed
    checks["build_reported_unchanged_inputs"] = load(build / "source_after.json")["InputsUnchanged"]
    stages = load(build / "stage_exits.json")
    if isinstance(stages, dict):
        stages = [stages]
    checks["two_completed_stages"] = len(stages) == 2 and all(
        x["ExitCode"] == 0 and x["CompletionMarker"] for x in stages)
    policy = check_policy()
    required = policy["RequiredRegisters"] + policy["ExtensionRequiredRegisters"]
    for stage in ("syn_1", "phy_1"):
        objects = build / stage / "cdc_objects.txt"
        rows = [x.split("|", 1) for x in objects.read_text().splitlines()] if objects.is_file() else []
        checks[stage + "_exact_cdc_objects"] = (
            len(rows) == len(required)
            and all(row[0] == name and row[1] in mailbox_names(name, policy)
                    for row, name in zip(rows, required)))
        log = (build / stage / "console.log").read_text(errors="replace")
        checks[stage + "_cdc_audit_completed"] = "CDC_OBJECTS_PASS" in log
        checks[stage + "_no_errors"] = not re.search(r"(?im)\b(?:ERROR|FATAL)\s*:|^\s*(?:ERROR|FATAL)\b", log)
    for stage in ("syn_1", "phy_1"):
        rows = [line.split("|", 1) for line in (build / stage / "mailbox_objects.txt").read_text().splitlines()]
        expected = policy["MailboxSourceRegisters"]
        checks[stage + "_held_mailbox_objects"] = len(rows) == len(expected) and all(
            row[0] == name and row[1] in mailbox_names(name, policy) for row, name in zip(rows, expected))
    sdc = (ROOT / "integration/video_image.sdc").read_text()
    checks['all_contract_payload_paths_constrained'] = sdc == sdc_for_policy(policy)
    checks['contract_sources_current'] = all(sha(ROOT.parent / p) == h for p, h in {**policy['ContractSHA256'], **policy['ContractRTLHash']}.items())
    try:
        focused = check_focused(build / 'phy_1/focused_held')
        checks['independent_routed_held_paths_max10'] = focused['passed']
        saved = load(build / 'phy_1/focused_held/audit.json')
        checks['focused_held_evidence_current'] = saved == focused
    except (OSError, ValueError, KeyError, AssertionError) as error:
        focused = {'passed': False, 'error': str(error)}
        checks['independent_routed_held_paths_max10'] = False
        checks['focused_held_evidence_current'] = False
    resources = {}
    for stage, filename in (('syn_1', 'camera_to_dsi_display_gate.area'), ('phy_1', 'camera_to_dsi_display_phy.area')):
        area = (build / stage / filename).read_text(errors='replace')
        counts = re.findall(r'^\s*#([^\r\n]+?)\s+(\d+)\s+out of\s+(\d+)\s+', area, re.M)
        resources[stage] = {name.strip(): {'used': int(used), 'capacity': int(cap)} for name, used, cap in counts}
        checks[stage + '_resources_within_capacity'] = (len(counts) >= 8 and all(int(used) <= int(cap) for _, used, cap in counts))
        core_rows = [line.split('|') for line in area.splitlines() if re.search(r'\|\s*u_ai_snapshot_control\s*\|', line)]
        # Hierarchy columns: instance,module,logic LUT,ripple,seq,ERAM,DSP,DRAM LUT.
        checks[stage + '_dual_bank_real_ERAM'] = (len(core_rows) == 1 and int(core_rows[0][6].strip()) >= 34 and int(core_rows[0][8].strip()) == 0)
    synth_log = (build / 'syn_1/console.log').read_text(errors='replace')
    checks['both_snapshot_RAMS_extracted'] = all(re.search(r"extracting RAM for identifier '" + name + r"'[^\n]*ai_snapshot_control\.v", synth_log) for name in ('pixels0', 'pixels1'))
    prep = load(ROOT / "integration/video_preparation.json")
    frozen = prep["OriginalConstraints"]
    checks["five_original_constraints_unchanged"] = len(frozen) == 5 and all(
        sha(base / x["Path"]) == x["BaselineSHA256"].upper()
        for x in frozen for base in (
            ROOT / "integration/video_source", Path(prep["Baseline"])))
    timing_file = build / "phy_1/camera_to_dsi_display_pr.timing"
    timing = timing_file.read_text(errors="replace") if timing_file.is_file() else ""
    metrics = {}
    for field in ("SWNS", "STNS", "HWNS", "HTNS"):
        match = re.search(field + r":\s*(-?\d+(?:\.\d+)?)ns", timing)
        if match:
            metrics[field + "_ns"] = float(match[1])
    checks["routed_setup_hold_pass"] = (
        "Confidence          : Routed" in timing and "Both (Slow and Fast)" in timing
        and re.search(r"Slow\s*\|\s*yes\s+yes", timing) is not None
        and re.search(r"Fast\s*\|\s*yes\s+yes", timing) is not None
        and len(metrics) == 4 and metrics["SWNS_ns"] >= .100
        and metrics["HWNS_ns"] >= .020
        and metrics["STNS_ns"] == 0 and metrics["HTNS_ns"] == 0)
    violations = [int(v) for v in re.findall(r"(\d+) Viol Endpoints", timing)]
    checks["reported_violation_endpoints_zero"] = bool(violations) and all(v == 0 for v in violations)
    coverage = re.search(r"STA coverage\s*:\s*([\d.]+)%", timing)
    if coverage:
        metrics["sta_coverage_percent"] = float(coverage[1])
    checks["sta_coverage_95_percent"] = metrics.get("sta_coverage_percent", 0) >= 95
    ext = load(ROOT / "tests/results/summary.json")
    expected_ext = {x.stem for x in (ROOT / "tests").glob("tb_ext_*.v")}
    checks[f"extension_regression_{len(expected_ext)}_pass"] = (
        len(ext) == len(expected_ext)
        and {x["test"] for x in ext} == expected_ext
        and all(x["passed"] for x in ext))
    provenance = load(ROOT / "tests/results/source_provenance.json")
    checks["extension_test_sources_match"] = all(
        sha(ROOT / path) == digest.upper() for path, digest in provenance["sources"].items())
    apps = load(ROOT / "integration/results" / ("apps_" + apps_tag) / "summary.json")
    checks["legacy_regression_27_pass"] = apps["Result"] == "PASS" and apps["Count"] == 27 and apps["InputsUnchanged"]
    checks["legacy_sources_match"] = all(Path(path).is_file() and sha(Path(path)) == digest.upper()
                                              for path,digest in apps["Inputs"].items())
    checks["real_wrapper_top_pass"] = "tb_design_top_wrapper_controls" in apps["Passes"]
    protocol = load(ROOT.parent / 'tests/l10' / tests_tag / 'protocol/summary.json')
    checks["protocol_display_6_pass"] = protocol["passed"] and protocol["inputs_unchanged"] and len(protocol["tests"]) == 6
    checks["protocol_sources_match"] = all(Path(path).is_file() and sha(Path(path)) == digest.upper()
                                              for path,digest in protocol["inputs"].items())
    bits = [{"path": str(x.relative_to(ROOT)), "bytes": x.stat().st_size, "sha256": sha(x)}
            for x in sorted((build / "phy_1").glob("*.bit"))]
    checks["both_bitstreams_present"] = len(bits) == 2 and all(x["bytes"] > 1000000 for x in bits)
    report = {"build_tag": tag, "audited_utc": datetime.now(timezone.utc).isoformat(),
              "checks": checks, "passed": all(checks.values()), "timing": metrics, 'resources': resources,
              "auditor_sha256": sha(Path(__file__)),
              "focused_held": focused,
              "changed_inputs": changed, "bits": bits,
              "board_verified": False, "full_cdc_signoff": False, "apps_tag": apps_tag,
              "status": "OFFLINE_CANDIDATE_ONLY" if all(checks.values()) else "NOT_QUALIFIED",
              "limitations": ["Vendor PHY/DDR black boxes in wrapper regression",
                  "STA coverage is not 100%; frozen baseline async clock groups retained",
                  "Exact register existence is not physical synchronizer/MTBF signoff",
                  "Sensor/HDMI/AI link, latency and AE convergence require board acceptance"]}
    out = build / "candidate_audit.json"
    out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report["passed"] else 1

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--prepare-cdc', action='store_true')
    parser.add_argument('--check-policy', action='store_true')
    parser.add_argument('--emit-focused', metavar='DB')
    parser.add_argument('--check-focused', metavar='DIRECTORY')
    parser.add_argument('--focused-out')
    parser.add_argument('--focused-mode', choices=('syn', 'routed'), default='routed')
    parser.add_argument('--td-home', default='C:/Users/35087/Desktop/FPGA-local-tools')
    parser.add_argument("--build-tag")
    parser.add_argument("--apps-tag")
    parser.add_argument('--tests-tag', default='L10_r1')
    args = parser.parse_args()
    if args.emit_focused:
        if not args.focused_out: parser.error('--emit-focused needs --focused-out')
        emit_focused(args.emit_focused, args.focused_out, args.focused_mode, args.td_home)
        sys.exit(0)
    if args.check_focused:
        result = check_focused(args.check_focused, require_routed=args.focused_mode == 'routed', write=True)
        print(json.dumps({k: v for k, v in result.items() if k != 'evidence_sha256'}, indent=2))
        sys.exit(0 if result['passed'] else 1)
    if args.prepare_cdc or args.check_policy:
        p = check_policy(write=args.prepare_cdc)
        print('L10_CDC_POLICY_PASS sync=%d held_endpoints=%d paths=%d' % (len(p['RequiredRegisters'])+len(p['ExtensionRequiredRegisters']), len(p['MailboxSourceRegisters']), len(p['HeldPayloadPaths'])))
        sys.exit(0)
    if not args.build_tag or not args.apps_tag or not re.fullmatch(r"[A-Za-z0-9_-]+", args.build_tag):
        parser.error("invalid build tag")
    sys.exit(audit(args.build_tag, args.apps_tag, args.tests_tag))
