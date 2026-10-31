"""Fail-closed L11 offline qualification. Physical performance remains separate."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    evidence = {}

    def load(name):
        p = ROOT / name
        evidence[name] = sha(p)
        return json.loads(p.read_text(encoding='utf-8-sig'))

    baseline = load('SOURCE_BASELINE.json')
    old = Path(baseline['source_root'])
    pins = baseline['copied_source_sha256']
    checks = {'L09_sources_untouched': all(sha(old / n) == h for n, h in pins.items()),
              'RTL_constraints_and_pins_unchanged': all(sha(ROOT / n) == h for n, h in pins.items()
                if n.startswith(('extracted/fpga2/fpga/', 'extracted/fpga2/third_party/'))),
              'model_unchanged': sha(ROOT/'ai_model/model.bfb') == 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66',
              'linker_assertion_unchanged': sha(ROOT/'extracted/fpga2/firmware/link.ld') == sha(old/'extracted/fpga2/firmware/link.ld')}
    fw = load('ai_model/build/build.json')
    stack = load('ai_model/build/stack_audit.json')
    checks['firmware_memory_and_stack'] = (fw['bram_words']==8192 and fw['reserved_stack_bytes']==8192
        and fw['firmware_bss_bytes']<24576 and stack['main_worst_case_bytes']<=8192
        and stack['stack_reserved_bytes']==8192 and fw['stack_audit_sha256']==sha(ROOT/'ai_model/build/stack_audit.json')
        and stack['elf_sha256']==sha(ROOT/'ai_model/build/firmware.elf')
        and stack['firmware_bin_sha256']==sha(ROOT/'ai_model/build/firmware.bin'))
    checks['firmware_source_binding'] = (fw['firmware_hex_sha256']==sha(ROOT/'ai_model/build/firmware.hex')
        and all(sha(ROOT/'extracted/fpga2/firmware'/n)==h for n,h in fw['sources'].items())
        and all(sha(ROOT/n)==h for n,h in fw['build_inputs'].items()))
    for manifest, dll in (('native_build.json','l06_native.dll'),('native_fused_build.json','l08_fused.dll')):
        data=load('ai_model/'+manifest)
        checks[manifest]=(data['dll_sha256']==sha(ROOT/'ai_model'/dll)
                          and all(sha(ROOT/n)==h for n,h in data['sources'].items()))
    numerical=load('tests/l09/numerical.json'); math=load('tests/l09/math.json')
    checks['numerical']=(numerical['passed'] and numerical['inputs_unchanged']
        and len(numerical['detector_cases'])==312 and len(numerical['pipeline_cases'])==12
        and len(numerical['diagnostic384_cases'])==6 and numerical['input_sha256_before']==numerical['input_sha256_after']
        and all(sha(n)==h for n,h in numerical['input_sha256_after'].items()) and math['passed'])
    quality=load('tests/l11/quality.json'); host=load('tests/l11/network_host.json')
    checks['quality_boundaries']=(quality['status']=='PASS' and quality['images']==143 and quality['comparisons']==12582
        and quality['candidate_dll_sha256']==sha(ROOT/'ai_model/l08_fused.dll'))
    checks['host_contract']=(host['status']=='PASS' and host['tests']==5 and not host['serial_opened']
        and all(sha(ROOT/n)==h for n,h in host['source_sha256'].items()))
    system=load('tests/l11/system_regressions.json')
    checks['fresh_system_regressions']=(system['passed'] and system['firmware']['sha256']==fw['firmware_hex_sha256']
        and len(system['executions'])==5 and all(e['status']=='PASS' and e['exitcode']==0 for e in system['executions'])
        and all(sha(ROOT/n)==h for n,h in system['source_sha256'].items()))
    build=ROOT/'builds/ai_L11_rows_r1'
    inputs=load('builds/ai_L11_rows_r1/input_manifest.json')
    sta=load('builds/ai_L11_rows_r1/sta_signoff.json')
    review=load('tests/l11/build_review.json')
    physical=load('builds/ai_L11_rows_r1/physical_cdc/summary.json')
    checks['fresh_physical_build']=(sta['passed'] and sta['setup_ns']>=.100 and sta['hold_ns']>=.020
        and sta['coverage_percent']>=95 and sta['TNS_ns']==0 and sta['violation_endpoints']==0
        and sta['bit_sha256']==sha(sta['bit']) and inputs['cnn_capacity']['model_sha256']==sha(ROOT/'ai_model/model.bfb')
        and all(sha(build/'inputs'/n)==h for n,h in inputs['sources'].items())
        and sha(build/'inputs/build/core/firmware.hex')==fw['firmware_hex_sha256']
        and review['resources_within_capacity'])
    checks['exact_selected_CDC_paths']=(physical['passed'] and physical['pairs']==13
        and physical['corners']==['slow','fast'] and physical['implementation_unchanged'])
    for folder in ('extracted/fpga2/firmware','l11','host'):
        for p in (ROOT/folder).glob('*'):
            if p.is_file():evidence[p.relative_to(ROOT).as_posix()]=sha(p)
    result={'schema':1,'candidate':'L11_rows_r1','updated_utc':datetime.now(timezone.utc).isoformat(),
            'offline_passed':all(checks.values()),'checks':checks,'evidence_sha256':evidence,
            'firmware_sha256':fw['firmware_hex_sha256'],'bit_sha256':sta['bit_sha256'],
            'stack_bound_bytes':stack['main_worst_case_bytes'],'firmware_headroom_bytes':24576-fw['firmware_bss_bytes'],
            'timing':sta,'resources':review['candidate']['resources'],
            'hardware_programmed':False,'model_flash_written':False,'accuracy_qualified':False,
            'physical_speedup_qualified':False,'video_UPD_measured':False,'full_physical_CDC_MTBF_signoff':False,
            'limitations':['Vendor warnings, timing coverage gaps and IO constraints remain as separately recorded.',
                           'Selected synchronizer Q/capture paths checked; not all CDC/MTBF or DDR hardware proof.',
                           'Single-input behavioral DDR timing is not board performance.',
                           'Physical download, fixed-scene A/B/A, UPD and long-run acceptance recorded separately.']}
    out=ROOT/'qualification';out.mkdir(exist_ok=True)
    (out/'summary.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'offline_passed':result['offline_passed'],'checks':checks},indent=2))
    if not result['offline_passed']:raise SystemExit(1)


if __name__=='__main__':main()
