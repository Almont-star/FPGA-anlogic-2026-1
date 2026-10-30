"""Fail-closed manifest for firmware and offline AI checks; never qualifies a bit."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[1];FW=ROOT/'extracted/fpga2/firmware'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads((ROOT/p).read_text(encoding='utf8'))
def main():
 run=read('ai_model/native_validation_run.json');native=read('ai_model/native_build.json');main_unit=read('tests/ai_model_main_state.json');build=read('ai_model/build/build.json');stack=read('ai_model/build/stack_audit.json');meta=read('ai_model/model.json')
 reports={name:read('tests/ai_model_'+name+'.json') for name in ['geometry','integer','wire','layers','postprocess','contract','fault']}
 model_sha=sha(ROOT/'ai_model/model.bfb');assert model_sha==meta['sha256']==run['model_sha256']
 assert run['native_dll_sha256']==sha(ROOT/'ai_model/l06_native.dll')
 # Retain the original run unchanged. Its DLL excludes main.c; only main.c may drift.
 main_path=str((FW/'main.c').relative_to(ROOT))
 drift={name:{'tested_sha256':digest,'current_sha256':sha(ROOT/name)} for name,digest in run['firmware_source_hashes'].items() if sha(ROOT/name)!=digest}
 assert set(drift)<=set([main_path]),drift
 assert main_path not in native['sources']
 assert native['dll_sha256']==run['native_dll_sha256']
 for name,digest in native['sources'].items():assert sha(ROOT/name)==digest,name
 for test in run['tests']:
  assert test['passed'] and sha(ROOT/test['script'])==test['script_sha256'],test['script']
 assert main_unit['status']=='PASS' and len(main_unit['cases'])==13
 assert main_unit['model_sha256']==model_sha
 assert main_unit['hooked_source_sha256']==sha(ROOT/'tests/main_state_unit/main_under_test.inc')
 assert main_unit['executable_sha256']==sha(ROOT/'tests/main_state_unit/main_state.exe')
 for name,digest in main_unit['sources'].items():assert sha(ROOT/name)==digest,name
 for name,digest in reports['fault']['sources'].items():assert sha(ROOT/name)==digest,name
 retained={'original_manifest':'ai_model/native_validation_run.json','original_manifest_sha256':sha(ROOT/'ai_model/native_validation_run.json'),'manifest_preserved':True,'not_rerun_after_main_only_change':True,'changed_sources_outside_native_dependency_scope':drift,'native_dependency_mapping':{'compiled_sources':native['sources'],'validated_firmware_dependencies':{name:digest for name,digest in run['firmware_source_hashes'].items() if name!=main_path},'test_scripts':{test['script']:test['script_sha256'] for test in run['tests']},'native_dll_sha256':native['dll_sha256']},'reason':'main.c is absent from the native DLL and the retained tests. Model, compiled sources, firmware headers/dependencies and test scripts match the original run. New production-main behavior is covered separately by main C state regression and the rebuilt RV32 firmware; no original run hashes were rewritten.','replacement_main_evidence':['tests/ai_model_main_state.json','ai_model/build/build.json','ai_model/build/stack_audit.json']}
 for name,digest in build['sources'].items():assert sha(FW/name)==digest,name
 for name,digest in build['build_inputs'].items():assert sha(ROOT/name)==digest,name
 assert sha(ROOT/'ai_model/build/firmware.hex')==build['firmware_hex_sha256']
 assert stack['elf_sha256']==sha(ROOT/'ai_model/build/firmware.elf')
 for name in ['integer','wire','layers','postprocess','fault']:assert reports[name]['model_sha256']==model_sha,name
 post=reports['postprocess'];states={c['name']:c['state'] for c in post['cases']}
 assert states['solid_black']==5 and states['solid_white']==5
 assert states['synthetic_brightness_0.15']==3 and states['synthetic_brightness_0.3']==3
 assert states['registered_ai_test_center']==1 and states['registered_wangyao_center']==1 and states['registered_zhoujinhao_center']==1 and states['unknown_center']==2
 hardware_path='tests/production_validation.json';hardware=None;hardware_sources={};hardware_evidence={}
 if (ROOT/hardware_path).exists():
  hardware=read(hardware_path)
  assert hardware['passed'] is True
  assert hardware['firmware_hex_sha256']==build['firmware_hex_sha256']
  assert hardware['model_sha256']==model_sha
  for key,target in [('source_sha256',hardware_sources),('evidence_hashes',hardware_evidence)]:
   assert hardware[key],key
   for name,digest in hardware[key].items():
    normalized=name.replace('\\','/');path=(ROOT/normalized).resolve()
    assert path.is_relative_to(ROOT.resolve()),name
    assert sha(path)==digest,name
    target[normalized]=digest
  frozen={**hardware_sources,**hardware_evidence}
  for name in ['production_main_cnn','replay_reset_timeout','flash_boot_success_failure']:
   current=hardware['gates'][name];assert current['passed'] is True,name
   assert current['evidence'],name
   for item in current['evidence']:
    normalized=item.replace('\\','/')
    assert normalized in frozen,'Unbound hardware evidence: '+normalized
    assert sha(ROOT/normalized)==frozen[normalized],normalized
  hardware_evidence[hardware_path]=sha(ROOT/hardware_path)
 gates={}
 def gate(name,passed,evidence,detail):gates[name]={'passed':bool(passed),'evidence':evidence,'detail':detail}
 gate('native_integer_arithmetic',reports['layers']['status']=='PASS',['tests/ai_model_layers.json'],f"{reports['layers']['layer_comparisons']} independent layer comparisons over {reports['layers']['network_runs']} network runs; CPU integer reference only")
 gate('integer_geometry',reports['geometry']['status']=='PASS',['tests/ai_model_geometry.json'],f"{reports['geometry']['letterbox_byte_comparisons']} letterbox byte comparisons; {reports['geometry']['bbox_cases']} legal/illegal/edge inverse transforms")
 gate('actual_wire_resolution_pipeline',len(reports['wire']['cases'])==12,['tests/ai_model_wire.json','tests/ai_model_postprocess.json'],f"12 two-framing scenarios plus {len(post['cases'])} independent postprocess cases, including no-face, three enrolled IDs, unknown, dark QUALITY, saturated/no-face, blur and low contrast")
 gate('protocol_and_model_rejection',reports['contract']['status']=='PASS',['tests/ai_model_contract.json'],f"{reports['contract']['production_C_encoder_golden_vectors']} production encoder vectors including margin65534/fault128; {reports['contract']['encoder_invalid_inputs']} invalid encoder inputs; {len(reports['contract']['model_rejection_cases'])} corrupted/invalid model inputs")
 gate('pipeline_inference_failure_propagation',reports['fault']['status']=='PASS',['tests/ai_model_fault.json'],"One real native baseline and detector/identity error+timeout-code injection at accelerator API boundary; failures remain SYSTEM_ERROR with no identity. Not production main or hardware timeout proof")
 gate('production_main_state_guard',main_unit['status']=='PASS',['tests/ai_model_main_state.json','tests/main_state_unit/run.log','tests/ai_model_main_state.c','tests/ai_model_main_state.py','extracted/fpga2/firmware/main.c'],"13 actual production main C control-flow cases: host-image invalidation, 29/30/over30-second and 64-bit wrap boundaries, late hardware/inference errors, replay/same-ID conflicts, wire CRC and fault128; physical clock/MMIO/UART/CNN are injected, not RTL")
 gate('production_firmware_build',build['bram_words']==8192,['ai_model/build/build.json'],f"RV32 hardware-only CNN units; {build['binary_bytes']} initialized bytes, firmware+BSS {build['firmware_bss_bytes']} bytes in32KiBBRAM, 8KiB reserved stack, {24576-build['firmware_bss_bytes']} bytes spare below reserved region")
 gate('conservative_stack_bound',stack['main_worst_case_bytes']<=8192,['ai_model/build/stack_audit.json'],f"Linked ELF conservative bound {stack['main_worst_case_bytes']} /8192 bytes; assumptions and callback/jump-table targets recorded; not dynamic high-water measurement")
 gate('production_main_gpio_replay_reset_timeout_and_cnn_rtl',hardware is not None,[hardware_path]+sorted({item for name in ['production_main_cnn','replay_reset_timeout','flash_boot_success_failure'] for item in hardware['gates'][name]['evidence']}) if hardware else [],"Final production RV32 firmware: real GPIO frame,81 detector+97 identity hardware operators, cache replay/conflict/reset, pin-level read-only Flash boot and three model failures. Real CSR/CNN waiting timeout tested over1.4B cycles (28s accelerator budget); outer30s/64-bit boundaries are separate injected-main C tests. Behavioral DDR/Flash only; no general asynchronous watchdog or board acceptance" if hardware else "Pending hardware team's production firmware+hardware CNN joint simulation; native main state tests do not replace RTL")
 gate('physical_standalone_camera_acceptance',False,[],"Pending actual JEDEC/partition review, flash provisioning, unplugged-PC boot and camera/10-minute acceptance. Archive enrollment fixtures overlap regression; no accuracy claim")
 all_sources={p.relative_to(ROOT).as_posix():sha(p) for directory in [FW,ROOT/'ai_model',ROOT/'tests'] for p in directory.glob('*') if p.is_file() and p.suffix in ('.c','.h','.S','.ld','.py')}
 evidence={p.relative_to(ROOT).as_posix():sha(p) for p in [ROOT/'ai_model/model.bfb',ROOT/'ai_model/model.json',ROOT/'ai_model/native_validation_run.json',ROOT/'ai_model/native_build.json',ROOT/'ai_model/build/build.json',ROOT/'ai_model/build/stack_audit.json',ROOT/'ai_model/build/firmware.hex',ROOT/'ai_model/build/firmware.bin',ROOT/'ai_model/build/firmware.elf',ROOT/'tests/ai_model_main_state.json',ROOT/'tests/main_state_unit/run.log',ROOT/'tests/main_state_unit/main_under_test.inc',ROOT/'tests/main_state_unit/main_state.exe']+[ROOT/('tests/ai_model_'+name+'.json') for name in reports]}
 all_sources.update(hardware_sources);evidence.update(hardware_evidence)
 summary={'status':'OFFLINE_AI_AND_PRODUCTION_RTL_PASS_BOARD_PENDING' if hardware else 'OFFLINE_AI_CHECKS_PASS_PRODUCTION_RTL_AND_BOARD_PENDING','qualified_for_bit_delivery':False,'offline_pass':all(v['passed'] for k,v in gates.items() if k not in ('production_main_gpio_replay_reset_timeout_and_cnn_rtl','physical_standalone_camera_acceptance')),'model_sha256':model_sha,'firmware_hex_sha256':build['firmware_hex_sha256'],'gates':gates,'retained_native_evidence':retained,'source_sha256':all_sources,'evidence_sha256':evidence,'weights_unchanged':{'detector':meta['detector_sha256'],'identity':meta['identity_sha256']},'manual_code_review':['GPIO copy invalidates host image_ready/image_crc before overwriting FRAME; host RUN cannot reuse stale CRC','Host RUN performs final64-bit30s rejection and clears identity/bbox/scores on late timeout or hardware fault, disables RX; same boundary as GPIO,28s driver unchanged','Same frame ID+CRC replays cached ACK/result; same ID different CRC sends LINK_ERROR without rerunning CNN','Wire pixel CRC mismatch emits LINK_ERROR; inference errors set model_ready=0 and leave RX disabled','send_bytes only enables RX when model_ready; fault128 periodic notice never carries frame result','Accel/cache polls share28s deadline including image copy/letterbox start; real production CSR/CNN wait timeout tested over1.4B cycles. Outer64-bit30s boundaries use injected main C tests. CPU loops are not interrupt-preempted; no general watchdog or permanent CPU DDR-bus-deadlock recovery claim, physical board validation pending' if hardware else 'Accel/cache polls share28s deadline including image copy/letterbox start; outer64-bit elapsed check30s. CPU loops are not interrupt-preempted; runtime upper bound still requires joint/board validation'],'limitations':meta['limitations']}
 (ROOT/'ai_model/validation_summary.json').write_text(json.dumps(summary,indent=2)+'\n',encoding='utf8');print(summary['status']);print('firmware',summary['firmware_hex_sha256']);print('model',model_sha)
if __name__=='__main__':main()
