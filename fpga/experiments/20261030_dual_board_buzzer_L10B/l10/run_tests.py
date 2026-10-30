"""Offline L10 regression driver. Never opens serial or launches TD."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import importlib.util
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
NEW_TESTS = ('tb_ai_snapshot_control_L10', 'tb_video_overlay_L10',
             'tb_ai_session_L10', 'tb_ai_system_L10', 'tb_ai_visible_L10',
             'tb_ai_snapshot_full_L10', 'tb_ai_buzzer_L10B')


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def verify_apps(tag):
    """Verify a completed, same-source L10 run, including its full input inventory."""
    def require(condition, message):
        if not condition:
            raise ValueError(message)

    require(re.fullmatch(r'L10_[A-Za-z0-9_-]+', tag), 'invalid L10 apps tag')
    script = ROOT / 'video/integration/run_apps.py'
    spec = importlib.util.spec_from_file_location('l10_apps_provenance', script)
    runner = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(runner)
    out = script.parent / 'results' / ('apps_' + tag)
    summary, log = out / 'summary.json', out / 'runner.log'
    summary_sha, log_sha = sha(summary), sha(log)
    data = json.loads(summary.read_text(encoding='utf-8-sig'))
    expected = {p.stem for p in (runner.CASE / 'fpga/sim').glob('tb_*.v')}
    require(len(expected) == 27 and 'tb_design_top_wrapper_controls' in expected,
            'current apps inventory is not the preserved 27 tests')
    require(data['Tag'] == tag and data['Result'] == 'PASS'
            and type(data['ExitCode']) is int and data['ExitCode'] == 0,
            'apps report is not a completed same-tag L10 PASS')
    require(type(data['Count']) is int and data['Count'] == 27 and data['InputsUnchanged'] is True,
            'apps count or unchanged-input check failed')
    require(data['ExpectedTests'] == sorted(expected), 'apps expected inventory differs from current benches')
    passes = re.findall(r'^(tb_\w+) PASS\s*$', log.read_text(encoding='utf-8', errors='replace'), re.M)
    require(data['Passes'] == passes and len(passes) == 27 and set(passes) == expected,
            'apps log/report do not contain exactly the current 27 unique tests')
    require(data['Inputs'] == runner.input_hashes(),
            'apps Inputs differ from the complete fresh .v/.vh/runner input hashes')
    require(Path(data['RunnerLog']['path']).resolve() == log.resolve()
            and data['RunnerLog']['sha256'] == log_sha, 'apps runner.log binding failed')
    command = data['Command']
    require(isinstance(command, list) and len(command) == 12
            and Path(command[0]).name.lower() in ('pwsh', 'pwsh.exe', 'powershell', 'powershell.exe')
            and command[1:] == ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
                                str(runner.CASE / 'fpga/sim/run_iverilog.ps1'),
                                '-IcarusBin', 'C:/iverilog/bin', '-TDHome',
                                'C:/Users/35087/Desktop/FPGA-local-tools', '-BuildDirectory', str(out)],
            'apps command is not the full same-tag application run')
    started, finished = (datetime.fromisoformat(data[key]) for key in ('StartedUtc', 'FinishedUtc'))
    require(started.utcoffset() is not None and finished.utcoffset() is not None
            and started <= finished <= datetime.now(timezone.utc), 'apps completion timestamps invalid')
    require(summary_sha == sha(summary) and log_sha == sha(log), 'apps evidence changed during verification')
    return {'count': 27, 'source_verified': True, 'source_command': command,
            'source_started_utc': data['StartedUtc'], 'source_finished_utc': data['FinishedUtc'],
            'summary': {'path': summary.relative_to(ROOT).as_posix(), 'sha256': summary_sha},
            'runner_log': {'path': log.relative_to(ROOT).as_posix(), 'sha256': log_sha}}


def sources():
    files = set()
    for directory in ('video/rtl', 'video/tests', 'video/scripts', 'video/integration/video_source', 'l10'):
        for p in (ROOT / directory).rglob('*'):
            if (p.is_file() and p.suffix in ('.v', '.vh', '.py', '.ps1', '.json', '.sdc', '.adc', '.al')
                    and not {'results', '__pycache__', 'work'} & set(p.parts)):
                files.add(p)
    for name in ('video/integration/run_apps.py', 'video/integration/build_frozen_video.ps1',
                 'video/integration/video_image.sdc', 'video/integration/video_extensions.sdc',
                 'video/integration/video_preparation.json', 'tests/result_v4_vectors.json'):
        files.add(ROOT / name)
    return {p.relative_to(ROOT).as_posix(): sha(p) for p in sorted(files)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--tag', default='L10_r5')
    parser.add_argument('--suite', choices=('all', 'protocol', 'apps', 'extensions', 'l10'), default='all')
    parser.add_argument('--reuse-apps', action='store_true',
                        help='verify and reuse a completed same-tag L10 apps run; never enabled by default')
    args = parser.parse_args()
    if not re.fullmatch(r'L10_[A-Za-z0-9_-]+', args.tag):
        parser.error('invalid L10 tag')
    if args.reuse_apps and args.suite not in ('all', 'apps'):
        parser.error('--reuse-apps requires --suite all or apps')
    apps_verified = None
    if args.suite in ('all', 'apps'):
        if args.reuse_apps:
            try:
                apps_verified = verify_apps(args.tag)
            except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
                parser.error('cannot reuse apps: ' + str(error))
        elif (ROOT / 'video/integration/results' / ('apps_' + args.tag)).exists():
            parser.error('apps output exists; choose a new tag or explicitly use --reuse-apps')
    out = ROOT / 'tests/l10' / args.tag
    out.mkdir(parents=True, exist_ok=False)
    report = {'schema': 1, 'tag': args.tag, 'started_utc': datetime.now(timezone.utc).isoformat(),
              'source_sha256': sources(), 'executions': [], 'serial_opened': False,
              'programmed': False, 'TD_started': False, 'passed': False, 'reuse_apps': args.reuse_apps}

    def save():
        (out / 'summary.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')

    def execute(name, command, timeout=900):
        item = {'name': name, 'command': command, 'started_utc': datetime.now(timezone.utc).isoformat()}
        log = out / (name + '.log')
        try:
            with log.open('w', encoding='utf-8') as stream:
                run = subprocess.run(command, cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT, timeout=timeout)
            item['exitcode'] = run.returncode
            item['passed'] = run.returncode == 0
        except (OSError, subprocess.TimeoutExpired) as error:
            item.update(exitcode=-1, passed=False, error=str(error))
        item['log'] = {'path': log.relative_to(ROOT).as_posix(), 'sha256': sha(log)}
        item['finished_utc'] = datetime.now(timezone.utc).isoformat()
        report['executions'].append(item)
        print(name, 'PASS' if item['passed'] else 'FAIL', flush=True)
        save()
        return item

    save()
    py = [sys.executable, '-B']
    if args.suite in ('all', 'protocol'):
        item = execute('protocol', py + [str(ROOT / 'video/scripts/run_video_protocol.py'), '--out', str(out / 'protocol')])
        p = out / 'protocol/summary.json'
        if p.exists():
            data = json.loads(p.read_text())
            item['passed'] &= data['passed'] and len(data['tests']) == 6
            item['count'] = len(data['tests'])
            item['summary'] = {'path': p.relative_to(ROOT).as_posix(), 'sha256': sha(p)}
    if args.suite in ('all', 'apps'):
        command = py + [str(ROOT / 'video/integration/run_apps.py'), '--tag', args.tag]
        if args.reuse_apps:
            log = out / 'apps.log'
            log.write_text(json.dumps({'status': 'reused_source_verified', 'command': command,
                                       **apps_verified}, indent=2) + '\n', encoding='utf-8')
            item = {'name': 'apps', 'command': command, 'started_utc': datetime.now(timezone.utc).isoformat(),
                    'finished_utc': datetime.now(timezone.utc).isoformat(), 'exitcode': 0, 'passed': True,
                    'log': {'path': log.relative_to(ROOT).as_posix(), 'sha256': sha(log)}}
            report['executions'].append(item)
        else:
            item = execute('apps', command, timeout=3600)
        item.update(status='reused_source_verified' if args.reuse_apps else 'executed',
                    reused_source_verified=args.reuse_apps)
        try:
            verified = verify_apps(args.tag)
            if apps_verified is not None and verified != apps_verified:
                raise ValueError('apps evidence changed since reuse preflight')
            item.update(verified)
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
            item.update(passed=False, error=str(error))
        print('apps', item['status'], 'PASS' if item['passed'] else 'FAIL', flush=True)
        save()
    if args.suite in ('all', 'extensions'):
        item = execute('extensions', py + [str(ROOT / 'video/scripts/run_extensions.py')])
        for name in ('summary.json', 'source_provenance.json'):
            p = ROOT / 'video/tests/results' / name
            if p.exists():
                target = out / ('extensions_' + name)
                target.write_bytes(p.read_bytes())
        p = out / 'extensions_summary.json'
        if p.exists():
            data = json.loads(p.read_text())
            expected = {p.stem for p in (ROOT / 'video/tests').glob('tb_ext_*.v')}
            item['passed'] &= len(data) == len(expected) == 9 and {x['test'] for x in data} == expected and all(x['passed'] for x in data)
            item['count'] = len(data)
    if args.suite in ('all', 'l10'):
        for name in NEW_TESTS:
            matches = [p for directory in ('video/tests', 'tests/l10', 'l10') for p in (ROOT / directory).glob(name + '.v')]
            if len(matches) != 1:
                report['executions'].append({'name': name, 'passed': False, 'error': 'Expected one bench, found ' + str(matches)})
                continue
            exe = out / (name + '.vvp')
            response = out / (name + '.f')
            rtl = sorted((ROOT / 'video/rtl').glob('*.v'))
            response.write_text('\n'.join(p.as_posix() for p in [matches[0], *rtl]) + '\n')
            compiled = execute(name + '_compile', ['C:/iverilog/bin/iverilog.exe', '-g2012', '-Wall', '-Wno-timescale', '-s', name, '-o', str(exe), '-c', str(response)])
            if compiled['passed']:
                item = execute(name, ['C:/iverilog/bin/vvp.exe', str(exe)])
                log = (ROOT / item['log']['path']).read_text(errors='replace')
                item['passed'] &= ('PASS ' + name in log or name + ' PASS' in log)
    if args.suite in ('all', 'apps'):
        try:
            verified = verify_apps(args.tag)
            item = next(x for x in report['executions'] if x['name'] == 'apps')
            if any(item.get(key) != value for key, value in verified.items()):
                raise ValueError('apps evidence changed during full regression')
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
            next(x for x in report['executions'] if x['name'] == 'apps').update(passed=False, error=str(error))
    report['inputs_unchanged'] = report['source_sha256'] == sources()
    report['finished_utc'] = datetime.now(timezone.utc).isoformat()
    report['scope'] = args.suite
    report['passed'] = bool(report['executions']) and report['inputs_unchanged'] and all(x['passed'] for x in report['executions'])
    report['artifacts'] = {p.relative_to(ROOT).as_posix(): sha(p) for p in sorted(out.rglob('*')) if p.is_file() and p.name != 'summary.json'}
    save()
    print(json.dumps({'passed': report['passed'], 'inputs_unchanged': report['inputs_unchanged'], 'summary': str(out)}))
    return 0 if report['passed'] else 1


if __name__ == '__main__':
    sys.exit(main())
