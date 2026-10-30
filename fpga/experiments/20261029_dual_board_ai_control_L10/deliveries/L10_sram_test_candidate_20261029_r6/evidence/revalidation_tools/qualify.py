"""R6 independent qualification of frozen r5 hardware; no original pass is altered."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import importlib.util
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
AI_SHA = 'd12c00ca866a50ad7218829870973848f3109370790f863fb09772a8eb97f728'
AI_SEALED = 'deliveries/L09_sram_test_candidate_20261029_r1/bits/AI_L09.bit'


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def bind_evidence(evidence, mapping):
    """Keep canonical paths and original expected hashes; never replace a conflicting pin."""
    assert mapping, 'empty evidence inventory'
    for name, digest in mapping.items():
        path = Path(name)
        assert path.is_absolute() and str(path.resolve()) == name, 'noncanonical evidence path: ' + name
        assert re.fullmatch(r'[0-9a-fA-F]{64}', digest), 'invalid evidence SHA: ' + name
        expected = digest.lower()
        assert name not in evidence or evidence[name].lower() == expected, 'conflicting evidence SHA: ' + name
        assert sha(path) == expected, 'focused evidence changed: ' + name
        evidence[name] = expected


def verify_focused(build, focused):
    """Close the routed focused report inventory over its request's external dependencies."""
    out = (Path(build) / 'phy_1/focused_held').resolve()
    assert focused['schema'] == 1 and focused['passed'] is True and focused['mode'] == 'routed'
    assert focused['scope'] == 'ADDITIONAL_HELD_SETUP_ONLY'
    assert focused['checks'] and all(value is True for value in focused['checks'].values())
    for name in ('routed_required', 'routed_build_database', 'exact_database_identity',
                 'implementation_artifacts_unchanged', 'source_hashes_current',
                 'exact_input_inventory', 'all_real_held_paths_max10'):
        assert focused['checks'][name] is True, name
    assert not focused['board_verified'] and not focused['full_cdc_signoff']
    audit_path = out / 'audit.json'
    audit_sha = sha(audit_path)
    assert load(audit_path) == focused, 'saved focused audit differs from candidate audit'
    mapping = focused['evidence_sha256']
    actual = {str(p.resolve()) for p in out.iterdir() if p.is_file() and p.name != 'audit.json'}
    assert set(mapping) == actual, 'focused evidence file inventory differs'
    evidence = {}
    bind_evidence(evidence, mapping)
    request_path = out / 'request.json'
    assert str(request_path) in evidence, 'focused request is not hash-bound'
    request = load(request_path)
    assert request['schema'] == 1 and request['mode'] == 'routed' and request['scope'] == focused['scope']
    db = out.parent / 'camera_to_dsi_display_pr.db'
    bits = {str(out.parent / name) for name in ('camera_to_dsi_display.bit', 'camera_to_dsi_display_compress.bit')}
    assert request['db'] == str(db), 'focused DB is not from this routed build'
    assert request['db_sha256'] == focused['db_sha256'], 'focused DB identity differs'
    implementation = request['implementation_artifacts_before']
    assert set(implementation) == {str(db), *bits}, 'focused DB/two-bit inventory differs'
    assert {str(p.resolve()) for p in out.parent.glob('*.bit')} == bits, 'routed bit inventory differs'
    assert implementation[str(db)] == request['db_sha256'], 'DB tamper guard differs'
    bind_evidence(evidence, request['inputs'])
    bind_evidence(evidence, implementation)
    bind_evidence(evidence, {request['tool']: request['tool_sha256']})
    bind_evidence(evidence, {str(audit_path): audit_sha})
    assert sha(request_path) == evidence[str(request_path)], 'focused request changed while closing dependencies'
    return evidence


def regression_runner():
    spec = importlib.util.spec_from_file_location('l10_regressions', ROOT / 'l10/run_tests.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify_focused_r6(build, focused):
    """Recheck the already recomputed Q-pin proof's complete dependency closure."""
    assert Path(build).resolve() == (ROOT / 'video/builds/video_L10_video_r5').resolve()
    out = ROOT / 'qualification_tools_r6/physical_r6'
    composite = load(ROOT / 'qualification_tools_r6/results/VIDEO_audit_r6.json')
    assert composite['passed'] and all(composite['checks'].values())
    assert composite['physical_Q_audit'] == focused == load(ROOT / 'qualification_tools_r6/results/physical_pin_audit_verified.json')
    assert focused['passed'] and all(focused['checks'].values()) and not focused['failures']
    assert not composite['original_build_postcheck_passed']
    actual = {str(p.resolve()) for p in out.iterdir() if p.is_file()}
    assert set(focused['evidence_sha256']) == actual
    evidence = {}
    bind_evidence(evidence, composite['evidence_sha256'])
    assert all(evidence.get(n) == h for n, h in focused['evidence_sha256'].items())
    return evidence


def verify_regressions(data, tests_tag, apps_tag, reuse_apps):
    runner = regression_runner()
    names = {x['name']: x for x in data['executions']}
    expected = {'protocol', 'apps', 'extensions', *runner.NEW_TESTS,
                *(name + '_compile' for name in runner.NEW_TESTS)}
    assert len(data['executions']) == len(names) and names.keys() == expected, 'regression scope changed'
    assert data['scope'] == 'all' and data['tag'] == tests_tag
    assert data['passed'] is True and data['inputs_unchanged'] is True
    assert all(x['passed'] is True and x['exitcode'] == 0 for x in data['executions'])
    assert [names[x]['count'] for x in ('protocol', 'apps', 'extensions')] == [6, 27, 9]
    assert not data['serial_opened'] and not data['programmed'] and not data['TD_started']
    assert data['source_sha256'] == runner.sources(), 'complete regression source snapshot differs'
    assert data['reuse_apps'] is reuse_apps, 'qualification --reuse-apps must match the regression'
    assert apps_tag == tests_tag, 'apps and full regression must use the same L10 tag'
    apps = runner.verify_apps(apps_tag)
    item = names['apps']
    assert all(item.get(key) == value for key, value in apps.items()), 'apps nested evidence differs'
    assert item['reused_source_verified'] is reuse_apps
    assert item['status'] == ('reused_source_verified' if reuse_apps else 'executed')
    assert item['command'][1:] == ['-B', str(ROOT / 'video/integration/run_apps.py'), '--tag', tests_tag]
    if reuse_apps:
        assert datetime.fromisoformat(apps['source_finished_utc']) <= datetime.fromisoformat(data['started_utc']), 'reused apps were not completed before the full regression'
        receipt = load(ROOT / item['log']['path'])
        assert receipt == {'status': 'reused_source_verified', 'command': item['command'], **apps}, 'reuse receipt differs'
    evidence = {}

    def bind(path, digest):
        path = Path(path)
        path = path if path.is_absolute() else ROOT / path
        assert sha(path) == digest, 'regression evidence changed: ' + str(path)
        evidence[str(path)] = digest

    assert data['artifacts'], 'regression artifacts missing'
    for path, digest in {**data['source_sha256'], **data['artifacts']}.items():
        bind(path, digest)
    for execution in data['executions']:
        for key in ('log', 'summary', 'runner_log'):
            if key in execution:
                bind(execution[key]['path'], execution[key]['sha256'])
    return apps, evidence


def visible_defaults():
    source = ROOT / 'video/rtl/ai_visible_result.v'
    wrapper_path = ROOT / 'video/integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v'
    clock_path = ROOT / 'video/integration/video_source/fpga/xt_vision/td_project/camera_to_dsi_display.sdc'
    rtl = source.read_text(encoding='utf-8-sig')
    wrapper = wrapper_path.read_text(encoding='utf-8-sig')
    clock = clock_path.read_text(encoding='utf-8-sig')
    defaults = {'FRESH_CYCLES': 100000000, 'DISPLAY_CYCLES': 500000000,
                'AGE_TICK_CYCLES': 50000}
    for name, value in defaults.items():
        assert re.search(r'parameter\s+integer\s+' + name + r'\s*=\s*' + str(value) + r'\b', rtl), name + ' default changed'
    instance = re.search(r'\bai_visible_result\s+u_ai_visible_result\s*\((.*?)\);', wrapper, re.S)
    assert instance, 'production visible instance must use checked defaults'
    assert not re.search(r'defparam\s+(?:\w+\.)?u_ai_visible_result\b', wrapper), 'visible parameter override'
    assert re.search(r'\.I_clk\s*\(\s*I_sys_clk\s*\)', instance[1]), 'visible clock is not sys50M'
    assert re.search(r'\.O_visible\s*\(\s*S_ai_show\s*\)', instance[1]), 'overlay visibility is not approved visible output'
    assert re.search(r'create_clock\s+-name\s+\{sys_clk_50m\}\s+-period\s+20\.000\b[^\n]*\[get_ports\s+\{I_sys_clk\}\]', clock), 'sys50M constraint changed'
    return {'defaults': defaults, 'clock_hz': 50000000, 'fresh_seconds': 2,
            'retention_seconds': 10, 'age_tick_ms': 1,
            'source_sha256': {p.relative_to(ROOT).as_posix(): sha(p) for p in (source, wrapper_path, clock_path)}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build-tag', default='L10_video_r5')
    parser.add_argument('--apps-tag', default='L10_r5')
    parser.add_argument('--tests-tag', default='L10_r5')
    parser.add_argument('--reuse-apps', action='store_true', help='accept only a regression that explicitly verified same-tag apps reuse')
    args = parser.parse_args()
    for tag in (args.build_tag, args.apps_tag, args.tests_tag):
        if not re.fullmatch(r'L10_[A-Za-z0-9_-]+', tag):
            parser.error('invalid L10 tag')
    checks, details, evidence = {}, {}, {}
    # Independent tooling lives outside the frozen r5 source inventory. Pin
    # every new tool/document explicitly rather than silently changing it.
    bind_evidence(evidence, {str(p.resolve()): sha(p) for p in
        sorted((ROOT / 'qualification_tools_r6').iterdir()) if p.is_file() and p.suffix in ('.py', '.md')})

    def record(name):
        p = Path(name)
        p = p if p.is_absolute() else ROOT / p
        evidence[str(p)] = sha(p)
        return load(p)

    def match(mapping):
        return bool(mapping) and all(sha(Path(p) if Path(p).is_absolute() else ROOT / p) == h.lower() for p, h in mapping.items())

    def gate(name, action):
        try:
            checks[name] = bool(action())
        except (OSError, ValueError, KeyError, TypeError, AssertionError, AttributeError) as error:
            checks[name] = False
            details[name] = str(error)

    baseline = record('BASELINE_L09.json')
    l09 = Path(baseline['baseline'])

    def old_inventory(name, data):
        base = Path(data['baseline'])
        current = {p.relative_to(base).as_posix(): sha(p) for p in base.rglob('*') if p.is_file() and '__pycache__' not in p.parts}
        expected = {p: x['sha256'] for p, x in data['files'].items()}
        details[name] = {'recorded_files': len(expected), 'current_files': len(current),
                         'changed': [p for p, h in expected.items() if current.get(p) != h],
                         'added': sorted(set(current) - set(expected))}
        return current == expected

    gate('L09_full_inventory_unchanged', lambda: len(baseline['files']) == 1670 and len(baseline['copied_files']) == 659 and old_inventory('L09', baseline))
    l08_record = record('BASELINE_L08.json')
    gate('L08_baseline_record_unchanged', lambda: sha(ROOT / 'BASELINE_L08.json') == baseline['files']['BASELINE_L08.json']['sha256'])
    gate('L08_full_inventory_unchanged', lambda: old_inventory('L08', l08_record))

    def protected():
        selected = [p for p in baseline['copied_files'] if p.startswith(('ai_model/', 'extracted/fpga2/', 'config/'))]
        changed = [p for p in selected if not (ROOT / p).is_file() or sha(ROOT / p) != baseline['files'][p]['sha256']]
        details['protected_ai_changes'] = changed
        return bool(selected) and not changed

    gate('AI_firmware_model_protocol_sources_unchanged', protected)
    def production_alarm():
        session = (ROOT / 'video/rtl/ai_session_control.v').read_text()
        wrapper = (ROOT / 'video/integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v').read_text(encoding='utf-8-sig')
        clock = (ROOT / 'video/integration/video_source/fpga/xt_vision/td_project/camera_to_dsi_display.sdc').read_text()
        assert re.search(r'parameter\s+integer\s+ALARM_CYCLES\s*=\s*250000000\b', session)
        assert 'ai_session_control u_ai_session_control(' in wrapper and '.I_clk(I_sys_clk)' in wrapper
        assert not re.search(r'defparam\s+u_ai_session_control|ai_session_control\s*#', wrapper)
        assert re.search(r'create_clock[^\n]*-period\s+20(?:\.0+)?\s', clock)
        details['production_alarm'] = {'cycles': 250000000, 'clock_hz': 50000000, 'seconds': 5}
        return True
    gate('production_alarm_5s_at_50MHz', production_alarm)
    def production_visible():
        details['production_visible'] = visible_defaults()
        return True
    gate('production_visible_fresh2s_retain10s_age1ms_at_50MHz', production_visible)
    ai_bit = l09 / AI_SEALED
    gate('AI_sealed_L09_hash', lambda: sha(ai_bit) == AI_SHA == baseline['files'][AI_SEALED]['sha256'])
    details['AI_reference'] = {'path': str(ai_bit), 'sha256': AI_SHA, 'rebuilt': False, 'flash_written': False}

    test_path = ROOT / 'tests/l10' / args.tests_tag / 'summary.json'

    def regressions():
        data = record(test_path)
        details['regressions'] = [{'name': x['name'], 'passed': x['passed']} for x in data['executions']]
        apps, bound = verify_regressions(data, args.tests_tag, args.apps_tag, args.reuse_apps)
        details['apps'] = {'status': 'reused_source_verified' if args.reuse_apps else 'executed', **apps}
        evidence.update(bound)
        return True

    gate('fresh_L10_regressions', regressions)

    def video_audit():
        script = ROOT / 'qualification_tools_r6/video_audit.py'
        spec = importlib.util.spec_from_file_location('l10_video_audit', script)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        result = module.audit(args.build_tag, args.apps_tag, args.tests_tag)
        build = ROOT / 'video/builds' / ('video_' + args.build_tag)
        data = record(ROOT / 'qualification_tools_r6/results/VIDEO_audit_r6.json')
        out = (ROOT / 'qualification_tools_r6/physical_r6').resolve()
        for path in sorted(build.rglob('*')):
            if (path.is_file() and not path.is_relative_to(out)
                    and path.suffix in ('.json', '.log', '.txt', '.timing', '.area')):
                evidence[str(path)] = sha(path)
        assert data['checks']['fresh_physical_Q_slot_capture_pin_revalidation'] is True
        assert data['original_build_postcheck_passed'] is False
        assert data['implementation_and_test_sources_modified'] is False
        focused = data['physical_Q_audit']
        bound = data['evidence_sha256']
        bind_evidence(evidence, bound)
        details['focused_held'] = {'directory': str(out), 'mode': 'routed',
                                 'revision': data['revision'], 'original_build_postcheck_passed': False,
                                 'validated_source_endpoint_pairs': focused['validated_logical_pairs'],
                                 'validated_physical_endpoint_pins': focused['validated_physical_pins'],
                                 'worst_slack_ns': focused['worst_slack_ns'], 'evidence_sha256': bound}
        return result == 0 and data['passed'] and all(data['checks'].values()) and data['auditor_sha256'].lower() == sha(script)

    gate('fresh_routed_VIDEO_audit', video_audit)
    gate('two_reviewed_CDC_contracts', lambda: all(record('l10/' + x).get('schema', 0) >= 1
                                                for x in ('snapshot_cdc_contract.json', 'overlay_cdc_contract.json')))
    build = ROOT / 'video/builds' / ('video_' + args.build_tag) / 'phy_1'
    artifacts = {str(p): sha(p) for p in (ai_bit, build / 'camera_to_dsi_display.bit', build / 'camera_to_dsi_display_compress.bit') if p.is_file()}
    gate('qualified_bits_present', lambda: len(artifacts) == 3 and all(Path(p).stat().st_size > 1000000 for p in artifacts))
    gate('regression_sources_and_evidence_still_current', lambda: (
        checks['fresh_L10_regressions'] and match(evidence)
        and load(test_path)['source_sha256'] == regression_runner().sources()))
    passed = all(checks.values())
    report = {'schema': 1, 'candidate': 'L10_AI_CONTROL_SRAM_TEST_ONLY',
              'created_utc': datetime.now(timezone.utc).isoformat(), 'checks': checks, 'details': details,
              'offline_qualified_for_sram_test': passed, 'board_verified': False,
              'physical_acceptance': 'NOT_RUN', 'actual_programming': 'NOT_RUN',
              'physical_10min_acceptance': 'NOT_RUN', 'physical_ABA': 'NOT_RUN',
              'physical_speedup_qualified': False, 'final_release_qualified': False,
              'serial_opened': False, 'AI_rebuilt': False, 'flash_written': False,
              'evidence_sha256': evidence, 'qualified_artifact_sha256': artifacts,
              'build_tag': args.build_tag, 'apps_tag': args.apps_tag, 'tests_tag': args.tests_tag,
              'reuse_apps': args.reuse_apps,
              'qualification_revision': 'R6_PHYSICAL_Q_PIN_REVALIDATION',
              'original_build_postcheck_passed': False,
              'auditor_sha256': sha(Path(__file__))}
    out = ROOT / 'qualification/L10_R6_summary.json'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'offline_qualified_for_sram_test': passed, 'checks': checks, 'summary': str(out)}, indent=2))
    return 0 if passed else 1


if __name__ == '__main__':
    sys.exit(main())
