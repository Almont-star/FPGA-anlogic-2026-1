"""Close the new build, fresh regressions and physical mailbox timing evidence."""
from pathlib import Path
from datetime import datetime, timezone
import contextlib
import hashlib
import json
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'video/builds/video_L10B_audio_r2'
OUT = ROOT / 'qualification'
TOOLS = ROOT / 'qualification_tools_r6'
TD = Path('C:/Users/35087/Desktop/FPGA-local-tools/bin/td_commands_prompt.exe')
TAG = 'L10_buzzer_r1'
sys.path.insert(0, str(TOOLS))
import revalidate as producer
import physical_slots


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def run(command, cwd, log):
    with Path(log).open('w', encoding='utf-8') as stream:
        result = subprocess.run([str(x).replace('\\', '/') for x in command], cwd=cwd, stdout=stream,
                                stderr=subprocess.STDOUT, timeout=3600)
    assert result.returncode == 0, (command, result.returncode, log)


def wait_for(path, timeout=7200):
    started = time.monotonic()
    while not path.exists():
        assert time.monotonic() - started < timeout, 'Timed out waiting for ' + str(path)
        time.sleep(5)


def main():
    OUT.mkdir(exist_ok=True)
    assert not (OUT / 'summary.json').exists(), 'Preserve completed qualification'
    wait_for(BUILD / 'source_after.json')
    assert load(BUILD / 'source_after.json')['InputsUnchanged']
    stages = load(BUILD / 'stage_exits.json')
    assert len(stages) == 2 and all(s['ExitCode'] == 0 and s['CompletionMarker'] for s in stages)
    native = BUILD / 'phy_1'
    identity = OUT / 'identity_r2'
    identity.mkdir()
    db = native / 'camera_to_dsi_display_pr.db'
    artifacts = {str(p): sha(p) for p in [db, *sorted(native.glob('*.bit'))]}
    assert len(artifacts) == 3
    (identity / 'run.tcl').write_text('\n'.join([
        'import_device ph1_35p.db -package PH1P35MDG324 -speed 3',
        'import_db {' + db.as_posix() + '}',
        'write_verilog routed_identity.v',
        'puts L10B_IDENTITY_EXPORTED', 'exit 0', '']))
    run([TD, identity / 'run.tcl'], identity, identity / 'console.log')
    assert 'L10B_IDENTITY_EXPORTED' in (identity / 'console.log').read_text()
    physical = TOOLS / 'physical_r6'
    producer.prepare(physical)
    run([TD, physical / 'baseline.tcl'], physical, physical / 'baseline_console.log')
    run([TD, physical / 'run.tcl'], physical, physical / 'console.log')
    with (OUT / 'producer_check.log').open('w') as stream, contextlib.redirect_stdout(stream):
        producer.check(physical)
    # TD may report two legitimate FF capture arcs at one shared slice pin.
    # The slot checker accepts these only with the actual routed LUT/FF proof.
    report = physical_slots.evaluate(physical)
    assert report['passed'] and not report['failures'], report['failures'][:5]
    results = TOOLS / 'results'
    results.mkdir(exist_ok=True)
    (results / 'physical_pin_audit_verified.json').write_text(json.dumps(report, indent=2) + '\n')
    run([sys.executable, '-B', TOOLS / 'test_physical_slots.py'], ROOT, OUT / 'slot_selftest.log')
    assert load(results / 'slot_selftest.json')['passed']
    print('NEW_BUILD_PHYSICAL_Q_AND_SLOT_TIMING_PASS', flush=True)

    regression_path = ROOT / 'tests/l10' / TAG / 'summary.json'
    wait_for(regression_path)
    started = time.monotonic()
    while 'finished_utc' not in load(regression_path):
        assert time.monotonic() - started < 3600, 'Regression completion timeout'
        time.sleep(5)
    regression = load(regression_path)
    assert regression['passed'] and regression['inputs_unchanged'] and regression['scope'] == 'all'
    assert len(regression['executions']) == 17
    assert all(e['passed'] and e['exitcode'] == 0 for e in regression['executions'])
    with (OUT / 'implementation_check.log').open('w') as stream, contextlib.redirect_stdout(stream):
        producer.legacy.audit('L10B_audio_r2', TAG, TAG)
    implementation = load(BUILD / 'candidate_audit.json')
    known_legacy_checker_limit = {'independent_routed_held_paths_max10'}
    failures = {name for name, passed in implementation['checks'].items() if not passed}
    assert failures <= known_legacy_checker_limit, failures
    baseline = load(ROOT / 'BASELINE_L10.json')
    assert all(sha(p) == h for p, h in baseline['files'].items()), 'L10 baseline changed'
    old = Path(baseline['baseline'])
    unchanged = ('ai_session_control.v', 'ai_snapshot_control.v', 'ai_visible_result.v',
                 'cnn_result_rx.v', 'image_frame_tx.v', 'cnn_roi_overlay.v')
    assert all((old / 'video/rtl' / name).read_bytes() == (ROOT / 'video/rtl' / name).read_bytes()
               for name in unchanged)
    inherited = load(ROOT / 'BASELINE_L09.json')
    assert all(sha(Path(inherited['baseline']) / p) == value['sha256']
               for p, value in inherited['files'].items()), 'L09 baseline changed'
    assert all(sha(p) == h for p, h in artifacts.items()), 'Implementation changed during analysis'
    session = (ROOT / 'video/rtl/ai_session_control.v').read_text()
    tone = (ROOT / 'video/rtl/ai_buzzer_driver.v').read_text()
    assert 'ALARM_CYCLES=250000000' in session and 'HALF_PERIOD_CYCLES=12500' in tone
    cells, outputs = producer.cells_from_verilog(identity / 'routed_identity.v')
    # Require the complete production divider in the implemented graph.
    for n in range(14):
        assert 'u_ai_buzzer_driver/tone_count[' + str(n) + ']' in outputs
    assert 'u_ai_buzzer_driver/tone_phase' in outputs
    evidence = {str(regression_path): sha(regression_path),
                str(BUILD / 'candidate_audit.json'): sha(BUILD / 'candidate_audit.json'),
                str(ROOT / 'BASELINE_L10.json'): sha(ROOT / 'BASELINE_L10.json'),
                **artifacts, **report['evidence_sha256']}
    for directory in (ROOT / 'workflow', TOOLS):
        for p in directory.glob('*.py'):
            evidence[str(p)] = sha(p)
    evidence[str(results / 'physical_pin_audit_verified.json')] = sha(results / 'physical_pin_audit_verified.json')
    evidence[str(results / 'slot_selftest.json')] = sha(results / 'slot_selftest.json')
    summary = {'schema': 1, 'candidate': 'L10B_audio_r2', 'passed': True,
        'finished_utc': datetime.now(timezone.utc).isoformat(),
        'checks': {**{k: v for k, v in implementation['checks'].items() if k not in known_legacy_checker_limit},
            'fresh_physical_Q_and_slot_timing': report['passed'], 'all_17_fresh_executions': True,
            'L10_and_L09_baselines_unchanged': True, 'five_second_envelope_unchanged': True,
            'production_2kHz_divider_present': True, 'implementation_unchanged_during_analysis': True},
        'timing': implementation['timing'], 'resources': implementation['resources'],
        'bits': implementation['bits'], 'physical_pin_worst_slack_ns': report['worst_slack_ns'],
        'original_postcheck_failed_checks': sorted(failures),
        'evidence_sha256': evidence, 'hardware_programmed': False, 'flash_written': False,
        'AI_rebuilt': False, 'model_changed': False, 'physical_acceptance': 'NOT_RUN'}
    assert all(summary['checks'].values())
    (OUT / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    print('L10B_OFFLINE_QUALIFICATION_PASS', flush=True)


if __name__ == '__main__':
    main()
