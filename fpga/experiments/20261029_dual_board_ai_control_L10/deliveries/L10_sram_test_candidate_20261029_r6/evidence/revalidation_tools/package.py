"""Seal frozen r5 VIDEO bits only after independent R6 physical-pin qualification."""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
FOCUSED_PACKAGE_FILES = (
    'request.json', 'baseline.tcl', 'run.tcl',
    'clocks_only.sdc', 'held_only.sdc', 'physical_control_bounds.sdc', 'effective.sdc',
    'original_clocks.rpt', 'focused_clocks.rpt', 'focused_summary.rpt',
    'slow_summary.rpt', 'fast_summary.rpt', 'baseline_sys_pix.rpt', 'baseline_cap.rpt',
    'baseline_complete.txt', 'complete.txt',
    'baseline_console.log', 'console.log')


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--name', default='L10_sram_test_candidate_20261029_r6')
    parser.add_argument('--build-tag', default='L10_video_r5')
    parser.add_argument('--apps-tag', default='L10_r5')
    parser.add_argument('--tests-tag', default='L10_r5')
    parser.add_argument('--reuse-apps', action='store_true', help='pass explicit same-tag apps reuse verification to qualification')
    args = parser.parse_args()
    if not all(re.fullmatch(r'L10_[A-Za-z0-9_-]+', value)
               for value in (args.name, args.build_tag, args.apps_tag, args.tests_tag)):
        parser.error('invalid L10 package name or tag')
    out = ROOT / 'deliveries' / args.name
    assert not out.exists(), 'sealed delivery exists; choose a new package name'
    command = [sys.executable, '-B', str(ROOT / 'qualification_tools_r6/qualify.py'), '--build-tag', args.build_tag,
               '--apps-tag', args.apps_tag, '--tests-tag', args.tests_tag]
    if args.reuse_apps:
        command.append('--reuse-apps')
    subprocess.run(command, check=True)
    qualification = ROOT / 'qualification/L10_R6_summary.json'
    report = json.loads(qualification.read_text())
    assert report['offline_qualified_for_sram_test'] and all(report['checks'].values())
    assert not report['board_verified'] and report['auditor_sha256'] == sha(ROOT / 'qualification_tools_r6/qualify.py')
    assert report['qualification_revision'] == 'R6_PHYSICAL_Q_PIN_REVALIDATION'
    assert report['original_build_postcheck_passed'] is False
    assert (report['build_tag'], report['apps_tag'], report['tests_tag'], report['reuse_apps']) == (
        args.build_tag, args.apps_tag, args.tests_tag, args.reuse_apps)
    qualified_sha = sha(qualification)
    spec = importlib.util.spec_from_file_location('l10_qualification', ROOT / 'qualification_tools_r6/qualify.py')
    qualifier = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(qualifier)
    build = ROOT / 'video/builds' / ('video_' + args.build_tag)
    focused = (ROOT / 'qualification_tools_r6/physical_r6').resolve()
    focused_hashes = report['details']['focused_held']['evidence_sha256']

    def verify():
        assert sha(qualification) == qualified_sha, 'qualification changed'
        current_focused = qualifier.verify_focused_r6(build, json.loads((ROOT / 'qualification_tools_r6/results/physical_pin_audit_verified.json').read_text()))
        assert current_focused == focused_hashes, 'focused dependency closure changed since qualification'
        assert all(report['evidence_sha256'].get(name) == digest for name, digest in focused_hashes.items()), 'qualification omitted focused evidence'
        for name, digest in {**report['evidence_sha256'], **report['qualified_artifact_sha256']}.items():
            if name in current_focused:
                assert current_focused[name] == digest.lower(), 'focused artifact pin conflicts: ' + name
            else:
                assert sha(name) == digest.lower(), 'qualified evidence changed: ' + name
        qualifier.verify_regressions(json.loads((ROOT / 'tests/l10' / args.tests_tag / 'summary.json').read_text()),
                                     args.tests_tag, args.apps_tag, args.reuse_apps)

    verify()
    tests = ROOT / 'tests/l10' / args.tests_tag
    mapping = {'bits/VIDEO_L10.bit': build / 'phy_1/camera_to_dsi_display.bit',
               'bits/VIDEO_L10_compress.bit': build / 'phy_1/camera_to_dsi_display_compress.bit',
               'qualification/L10_summary.json': qualification,
               'README_L10.md': ROOT / 'qualification_tools_r6/README_L10.md',
               'evidence/VIDEO_audit.json': ROOT / 'qualification_tools_r6/results/VIDEO_audit_r6.json',
               'evidence/original_r5_failed_audit.json': build / 'candidate_audit.json',
               'evidence/original_r5_failed_focused_audit.json': build / 'phy_1/focused_held/audit.json',
               'evidence/focused_held/audit.json': ROOT / 'qualification_tools_r6/results/physical_pin_audit_verified.json',
               'evidence/focused_held/producer_slot_count_false_rejection.json': focused / 'audit.json',
               'evidence/focused_held/slot_selftest.json': ROOT / 'qualification_tools_r6/results/slot_selftest.json',
               'docs/L10_R6_qualification.md': ROOT / 'qualification_tools_r6/L10_R6_qualification.md',
               'evidence/source_manifest.json': build / 'source_manifest.json',
               'evidence/source_after.json': build / 'source_after.json',
               'evidence/stage_exits.json': build / 'stage_exits.json',
               'evidence/regressions.json': tests / 'summary.json',
               'evidence/apps.json': ROOT / 'video/integration/results' / ('apps_' + args.apps_tag) / 'summary.json',
               'evidence/apps_runner.log': ROOT / 'video/integration/results' / ('apps_' + args.apps_tag) / 'runner.log',
               'evidence/protocol.json': tests / 'protocol/summary.json',
               'evidence/extensions.json': tests / 'extensions_summary.json',
               'evidence/BASELINE_L09.json': ROOT / 'BASELINE_L09.json',
               'evidence/BASELINE_L08.json': ROOT / 'BASELINE_L08.json'}
    for name in FOCUSED_PACKAGE_FILES:
        path = focused / name
        assert str(path) in focused_hashes, 'focused package evidence is not qualified: ' + name
        mapping['evidence/focused_held/' + name] = path
    for p in sorted((ROOT / 'docs').glob('L10*.md')):
        if p.name == 'L10_build_and_validation.md':
            mapping['docs/history/L10_r5_build_plan.md'] = p
        else:
            mapping['docs/' + p.name] = p
    mapping['docs/L10_operation.md'] = ROOT / 'qualification_tools_r6/L10_operation.md'
    for p in sorted((ROOT / 'qualification_tools_r6').glob('*.py')):
        mapping['evidence/revalidation_tools/' + p.name] = p
    for p in sorted((ROOT / 'l10').glob('*.json')):
        mapping['evidence/' + p.name] = p
    for stage in ('syn_1', 'phy_1'):
        for name in ('cdc_objects.txt', 'mailbox_objects.txt', 'console.log'):
            mapping['evidence/' + stage + '/' + name] = build / stage / name
        for p in sorted((build / stage).glob('*')):
            if p.is_file() and p.suffix in ('.timing', '.area', '.txt'):
                mapping['evidence/' + stage + '/' + p.name] = p
    regression = json.loads((tests / 'summary.json').read_text())
    for name in regression['artifacts']:
        p = ROOT / name
        if p.suffix != '.vvp':
            mapping['evidence/tests/' + p.relative_to(tests).as_posix()] = p
    hashes = {name: sha(p) for name, p in mapping.items()}
    pinned = {**report['evidence_sha256'], **report['qualified_artifact_sha256']}
    for name, path in mapping.items():
        if str(path) in pinned:
            assert hashes[name] == pinned[str(path)].lower(), 'copy input differs from qualification: ' + str(path)
    verify()
    out.mkdir(parents=True)
    files = {}
    for name, source in mapping.items():
        target = out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
        assert sha(target) == hashes[name] == sha(source), 'source changed during copy'
        files[name] = {'sha256': hashes[name], 'bytes': target.stat().st_size, 'source': str(source)}
    inventory_name = 'evidence/focused_held/evidence_sha256.json'
    inventory = out / inventory_name
    inventory.write_text(json.dumps(focused_hashes, indent=2) + '\n', encoding='utf-8')
    assert json.loads(inventory.read_text()) == focused_hashes
    files[inventory_name] = {'sha256': sha(inventory), 'bytes': inventory.stat().st_size,
                             'source': str(qualification), 'derived_from': 'details.focused_held.evidence_sha256'}
    verify()
    manifest = {'schema': 1, 'candidate': 'L10_AI_CONTROL_SRAM_TEST_ONLY',
                'offline_qualified_for_sram_test': True, 'board_verified': False,
                'actual_programming': 'NOT_RUN', 'physical_acceptance': 'NOT_RUN',
                'physical_10min_acceptance': 'NOT_RUN', 'physical_ABA': 'NOT_RUN',
                'AI': report['details']['AI_reference'], 'AI_included': False,
                'AI_rebuilt': False, 'model_included': False, 'flash_written': False,
                'qualification_sha256': qualified_sha, 'packager_sha256': sha(Path(__file__)), 'files': files}
    manifest.update(build_tag=args.build_tag, apps_tag=args.apps_tag, tests_tag=args.tests_tag,
                    reuse_apps=args.reuse_apps, apps=report['details']['apps'])
    manifest.update(qualification_revision='R6_PHYSICAL_Q_PIN_REVALIDATION', original_build_postcheck_passed=False)
    manifest['focused_held'] = {'mode': 'routed', 'hash_inventory': inventory_name,
                               'bound_files': len(focused_hashes), 'original_directory': str(focused),
                               'raw_path_reports_included': False, 'implementation_db_included': False}
    (out / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print('SEALED', out, 'files=', len(files), 'physical acceptance=NOT_RUN')


if __name__ == '__main__':
    main()
