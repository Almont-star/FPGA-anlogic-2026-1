"""Package an offline-qualified SRAM test bit, never a physical-performance release."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--name', default='L09_sram_test_candidate_20261029_r1')
    args = parser.parse_args()
    assert re.fullmatch(r'L09_[A-Za-z0-9_-]+', args.name), 'invalid package name'
    destination = ROOT / 'deliveries' / args.name
    assert not destination.exists(), 'sealed delivery already exists; choose a new name'
    subprocess.run([sys.executable, '-B', str(ROOT / 'l09/qualify.py')], check=True)
    qualification = ROOT / 'qualification/L09_summary.json'
    report = json.loads(qualification.read_text(encoding='utf-8'))
    assert report['offline_qualified_for_sram_test'] and all(report['checks'].values())
    assert not report['physical_speedup_qualified'] and not report['final_release_qualified']
    baseline = Path(json.loads((ROOT / 'BASELINE_L08.json').read_text(encoding='utf-8'))['baseline'])
    assert report['auditor_sha256'] == sha(ROOT / 'l09/qualify.py')
    qualified_hash = sha(qualification)

    def check_qualified_evidence():
        assert sha(qualification) == qualified_hash, 'qualification changed during packaging'
        for name, digest in report['evidence_sha256'].items():
            source = Path(name)
            source = source if source.is_absolute() else ROOT / source
            assert sha(source) == digest, 'qualified evidence changed: ' + name
        for name, digest in report['qualified_artifact_sha256'].items():
            assert sha(name) == digest, 'qualified artifact changed: ' + name
        assert sha(ROOT / 'ai_model/model.bfb') == report['model_sha256']
        sta = json.loads((ROOT / 'builds/ai_L09_fused_r1/sta_signoff.json').read_text(encoding='utf-8'))
        assert sha(ROOT / 'builds/ai_L09_fused_r1/phy_1/camera_to_dsi_display.bit') == sta['bit_sha256']
        compiler = json.loads((ROOT / 'ai_model/build/build.json').read_text(encoding='utf-8'))
        assert sha(ROOT / 'ai_model/build/firmware.hex') == compiler['firmware_hex_sha256']

    check_qualified_evidence()
    mapping = {
        'bits/AI_L09.bit': ROOT / 'builds/ai_L09_fused_r1/phy_1/camera_to_dsi_display.bit',
        'qualification/L09_summary.json': qualification,
        'README_L09.md': ROOT / 'README_L09.md',
        'host/performance.py': ROOT / 'host/performance.py',
        'host/model_flash.py': ROOT / 'host/model_flash.py',
        'config/flash_partition.json': ROOT / 'config/flash_partition.json',
        'firmware/firmware.hex': ROOT / 'ai_model/build/firmware.hex',
        'evidence/firmware_build.json': ROOT / 'ai_model/build/build.json',
        'evidence/stack_audit.json': ROOT / 'ai_model/build/stack_audit.json',
        'evidence/AI_STA_CDC.json': ROOT / 'builds/ai_L09_fused_r1/sta_signoff.json',
        'evidence/AI_frozen_inputs.json': ROOT / 'builds/ai_L09_fused_r1/input_manifest.json',
        'evidence/L08_delivery_manifest.json': baseline / 'deliveries/L08_candidate_20261029/manifest.json',
    }
    for path in sorted((ROOT / 'docs').glob('L09_*.md')):
        mapping['docs/' + path.name] = path
    for name in ('math', 'numerical', 'host_performance', 'system_regressions',
                 'build_review', 'rtl_profile_comparison', 'initial_board_observation'):
        mapping['evidence/' + name + '.json'] = ROOT / 'tests/l09' / (name + '.json')
    work = ROOT / 'tests/l09/L09_system_r1/w'
    mapping.update({
        'evidence/identity_validation.json': work / 'update/evidence/identity_validation.json',
        'evidence/wire_validation.json': work / 'tests/ai_model_wire.json',
        'evidence/CPU_GPIO_CNN.json': work / 'tests/production_joint_L09_fused_r1/summary.json',
        'evidence/real_timeout.json': work / 'tests/production_joint_L09_timeout_r1/summary.json',
        'evidence/SPI_boot.json': work / 'tests/flash_boot_L09_fused_r1/summary.json',
        'evidence/joint_profile.json': ROOT / 'tests/l09/L09_system_r1/joint_profile.json',
        'evidence/software_build_manifest.json': ROOT / 'tests/l09/host_performance_build_manifest.json',
    })
    source_hashes = {name: sha(path) for name, path in mapping.items()}
    destination.mkdir(parents=True)
    files = {}
    for name, source in mapping.items():
        target = destination / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        assert sha(target) == source_hashes[name] == sha(source), 'file changed while packaging'
        files[name] = {'sha256': source_hashes[name], 'bytes': target.stat().st_size,
                       'source': str(source)}
    check_qualified_evidence()
    source_note = destination / 'SOURCE_WORKSPACE.txt'
    source_note.write_text(str(ROOT) + '\nPerformance build manifests use the original frozen build evidence.\n'
                           'This test package does not include the model or the full RTL/source tree.\n',
                           encoding='utf-8')
    files[source_note.name] = {'sha256': sha(source_note), 'bytes': source_note.stat().st_size,
                               'source': 'generated workspace location note'}
    manifest = {'schema': 1, 'candidate': 'L09_FUSED_ROWS_SRAM_TEST_ONLY',
                'offline_qualified_for_sram_test': True, 'physical_speedup_qualified': False,
                'final_release_qualified': False, 'actual_programming': 'NOT_PERFORMED',
                'physical_ABA': 'NOT_RUN', 'physical_10min_acceptance': 'NOT_RUN',
                'model_sha256': report['model_sha256'], 'model_abi': 5,
                'model_included': False, 'model_flash_rewrite_required': False,
                'video': 'REUSE_HASH_VERIFIED_L08_NOT_INCLUDED_OR_REBUILT',
                'reused_video_and_rollback': report['details']['rollback_and_reused_video_bits'],
                'qualification_sha256': sha(qualification),
                'packager_sha256': sha(Path(__file__)), 'files': files}
    (destination / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print(destination)
    print('Files sealed:', len(files), '; physical speed qualification: NOT_RUN')


if __name__ == '__main__':
    main()
