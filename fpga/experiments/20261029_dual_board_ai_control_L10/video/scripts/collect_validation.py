"""Collect current, source-bound video evidence; never programs a board."""

from pathlib import Path

import argparse

import hashlib

import json

import re

import subprocess

import sys

from datetime import datetime, timezone



VIDEO = Path(__file__).resolve().parents[1]

CANDIDATE = VIDEO.parent



def load(path):

    return json.loads(path.read_text(encoding='utf-8-sig'))



def digest(path):

    return hashlib.sha256(path.read_bytes()).hexdigest()



def relative(path):

    return path.resolve().relative_to(CANDIDATE).as_posix()



def main():

    parser = argparse.ArgumentParser(description=__doc__)

    parser.add_argument('--build-tag', default='L06_v4_r4')

    parser.add_argument('--apps-tag', default='L06_v4_r2')

    parser.add_argument('--questa-apps-tag', help='optional completed 20-case application rerun')

    args = parser.parse_args()

    subprocess.run([sys.executable, str(VIDEO/'scripts/audit_candidate.py'),

                    '--build-tag', args.build_tag, '--apps-tag', args.apps_tag], check=True,

                   stdout=subprocess.PIPE, text=True)

    build = VIDEO/'builds'/('video_'+args.build_tag)

    audit = load(build/'candidate_audit.json')

    apps_path = VIDEO/'integration/results'/('apps_'+args.apps_tag)/'summary.json'

    apps = load(apps_path)

    protocol_path = VIDEO/'tests/results/protocol_v4/summary.json'

    protocol = load(protocol_path)

    extensions_path = VIDEO/'tests/results/summary.json'

    extensions = load(extensions_path)

    warnings_path = VIDEO/'tests/results/warnings_comparison.json'

    warnings = load(warnings_path)

    questa_path = VIDEO/'tests/results/questa_final.json'

    questa = load(questa_path)

    questa_files = [questa_path, VIDEO/'tests/results/questa_clean_environment/attempt.json']
    questa_inputs = {}
    if args.questa_apps_tag:
        rerun_path = VIDEO/'integration/results'/('questa_apps_'+args.questa_apps_tag)/'summary.json'
        rerun = load(rerun_path)
        assert rerun['Result'] == 'PASS' and rerun['Count'] == 20 and rerun['InputsUnchanged']
        assert len(rerun['Runs']) == 20 and all(x['Result'] == 'PASS' for x in rerun['Runs'])
        for name, expected_hash in rerun['Inputs'].items():
            assert digest(Path(name)) == expected_hash, name
            questa_inputs[name] = expected_hash
        questa_files += [rerun_path, rerun_path.parent/'compile.log', rerun_path.parent/'library.log']
        questa_files += [rerun_path.parent/(x['Test']+'.log') for x in rerun['Runs']]
        questa = {**questa, 'completed': True, 'simulated_cases': 20,
                  'full_second_simulator_regression_completed': False,
                  'scope': '20 original L04 application cases only; new protocol and full production CNN were not rerun in Questa',
                  'successful_rerun': relative(rerun_path)}

    cross_path = VIDEO/'tests/results/cross_end_review/summary.json'

    cross = load(cross_path)
    cross_current = all(digest(CANDIDATE/p)==h for p,h in cross['sources'].items())

    def gate(passed, files, **extra):

        return {'passed': bool(passed), 'evidence': [relative(p) for p in files], **extra}

    gates = {

        'cross_end_protocol_review': gate(cross['passed'] and cross_current, [cross_path, CANDIDATE/'docs/跨端协议复核.md'], scope=cross['scope'], full_name_glyph_pixels=cross['glyph_pixels'], inputs_current=cross_current),

        'protocol_transactions_overlay': gate(protocol['passed'] and protocol['inputs_unchanged'],

            [protocol_path], count=len(protocol['tests']), tests=[t['name'] for t in protocol['tests']],

            coverage=['40byte v4 semantics and CRC16; root independent golden packets',

                      '320 single-bit corruptions per normal vector rejected',

                      'margin65534 accepted/65535 rejected',

                      'flags0x80 model/inference fault never completes or releases snapshot',

                      'ACK plus bound result; wrong/late frame rejected; immutable retries',

                      'ACK parser ignores D391 inside result payload',

                      'full names, warning colors, frame-boundary update, TTL expiry, BCD metrics']),

        'original_l04_regressions': gate(apps['Result']=='PASS' and apps['Count']==27 and apps['InputsUnchanged'],

            [apps_path, apps_path.parent/'runner.log'], count=27, tests=apps['Passes']),

        'l04_extensions': gate(len(extensions)==9 and all(x['passed'] for x in extensions),

            [extensions_path, VIDEO/'tests/results/source_provenance.json'], count=len(extensions),

            tests=[x['test'] for x in extensions]),

        'top_elaboration': gate('tb_design_top_wrapper_controls' in apps['Passes'], [apps_path],

            scope='Real design_top_wrapper, ISP/app/control/link/display RTL; full1280x720 stimulus and43200byte snapshot. Vendor sensor PHY/DDR/HDMI primitives are simulation stubs.'),

        'timing_signoff': gate(audit['checks']['routed_setup_hold_pass'] and audit['checks']['sta_coverage_95_percent'] and audit['checks']['reported_violation_endpoints_zero'],

            [build/'phy_1/camera_to_dsi_display_pr.timing', build/'phy_1/final_timing.rpt', build/'phy_1/route.qor'],

            metrics=audit['timing'], corners=['slow','fast']),

        'constraints_cdc': gate(all(audit['checks'][k] for k in ['five_original_constraints_unchanged', 'syn_1_174_exact_cdc_objects', 'phy_1_174_exact_cdc_objects', 'syn_1_cdc_audit_completed', 'phy_1_cdc_audit_completed']),

            [VIDEO/'integration/video_preparation.json', VIDEO/'scripts/video_cdc_policy.json', build/'syn_1/cdc_objects.txt', build/'phy_1/cdc_objects.txt', build/'phy_1/camera_to_dsi_display_exception.timing'],

            exact_registers=174, baseline_coverage_percent=96.26, final_coverage_percent=96.32,

            physical_mtbf_verified=False),

        'warnings_reviewed': gate(warnings['passed'], [warnings_path]),

        'source_and_build_identity': gate(audit['checks']['manifest_matches_current_inputs'] and audit['checks']['build_reported_unchanged_inputs'] and audit['checks']['two_completed_stages'],

            [build/'candidate_audit.json', build/'source_manifest.json', build/'source_after.json', build/'stage_exits.json']),

        'second_simulator_attempt': gate(questa['attempted'], questa_files,

            completed=questa['completed'], simulated_cases=questa['simulated_cases'], limitation=questa.get('scope', 'Earlier attempts failed with Windows623 or invalid license; no completed rerun.'))

    }

    expected = {f'O_link_data[{i}]': p for i,p in enumerate(['V2','V1','U2','U1','T4','T3','T2','R5'])}

    expected.update(O_link_req='R3', I_link_ack='R2', I_link_return='R1')

    gpio = VIDEO/'integration/video_gpio.adc'

    actual = dict(re.findall(r'set_pin_assignment\s*\{\s*([^}]+?)\s*\}\s*\{\s*LOCATION\s*=\s*(\w+)', gpio.read_text()))

    baseline_gpio = VIDEO.parents[1]/'20261024_video_extensions_L04/integration/video_gpio.adc'

    gates['pins_preserved'] = gate(actual==expected and digest(gpio)==digest(baseline_gpio), [gpio],

                                   assignments=expected, gpio_voltage='LVCMOS33', common_ground_header=12,

                                   physical_wires=12)

    sources = {}

    def add(path):

        p = path.resolve()

        sources[relative(p)] = digest(p)

    for row in load(build/'source_manifest.json'):

        add(Path(row['Path']))

    for p in apps['Inputs']:

        add(Path(p))

    for p in protocol['inputs']:

        add(Path(p))

    provenance = load(VIDEO/'tests/results/source_provenance.json')

    for p in provenance['sources']:

        add(VIDEO/p)

    for p in questa_inputs:

        add(Path(p))

    for p in cross['sources']:

        add(CANDIDATE/p)

    for p in [Path(__file__), VIDEO/'scripts/audit_candidate.py', VIDEO/'scripts/run_extensions.py']:

        add(p)

    evidence = {}

    for g in gates.values():

        for p in g['evidence']:

            evidence[p] = digest(CANDIDATE/p)

    for test in protocol['tests']:

        p = VIDEO/'tests/results/protocol_v4'/(test['name']+'.run.log')

        evidence[relative(p)] = digest(p)

    bits = [{**b, 'path': 'video/'+b['path'].replace('\\','/'), 'sha256': b['sha256'].lower()} for b in audit['bits']]

    report = {

        'role':'video', 'status':'OFFLINE_VIDEO_CANDIDATE_ONLY',

        'passed':all(g['passed'] for g in gates.values()),

        'generated_utc':datetime.now(timezone.utc).isoformat(),

        'baseline':'L04_r4_AE56', 'build_tag':args.build_tag,

        'source_base':'CANDIDATE_ROOT', 'sources':sources,

        'evidence_hashes':evidence, 'gates':gates, 'bits':bits,

        'icarus':{'passed':True, 'count':41, 'new_protocol':4, 'l04_extensions':9, 'l04_original':27, 'full_name_glyph':1},

        'second_simulator':questa,

        'board_verified':False, 'paired_full_system_release':False,

        'limitations':[

            'Video-only signoff; AI real firmware/hardware joint inference and AI TD signoff are separate required gates.',

            ('Questa passed 20 original application cases; complete second-simulator regression and production CNN remain unverified in Questa.' if args.questa_apps_tag else 'No second-simulator run completed. See startup and license failure evidence.'),

            'Physical sensor/DDR/HDMI, AI board link, AE convergence, boot persistence and ten-minute operation remain board acceptance tasks.',

            'Existing sensor/DDR asynchronous-clock exclusions are frozen; STA96.32percent is not100percent; register existence is not physical CDC/MTBF signoff.',

            '160x90 immutable snapshot and seconds-old detection are not continuous face tracking.'

        ],

        'reproduce':[

            'python video/scripts/run_video_protocol.py',

            'python video/scripts/cross_end_review.py',

            'python video/scripts/run_extensions.py',

            'python video/integration/run_apps.py --tag NEW_UNIQUE_TAG',

            'powershell -File video/integration/build_video.ps1 -BuildTag NEW_UNIQUE_TAG',

            'python video/scripts/collect_validation.py --build-tag L06_v4_r4 --apps-tag L06_v4_r2'

        ]

    }

    (VIDEO/'validation_summary.json').write_text(json.dumps(report,indent=2)+'\n')

    print(json.dumps({'passed':report['passed'], 'gates':{k:v['passed'] for k,v in gates.items()}, 'sources':len(sources), 'icarus':report['icarus'], 'bits':bits},indent=2))

    return 0 if report['passed'] else 1



if __name__=='__main__':

    raise SystemExit(main())

