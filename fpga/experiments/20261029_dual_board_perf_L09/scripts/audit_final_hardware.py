"""Review immutable final L06 hardware evidence; no synthesis, board or serial actions."""
if not __debug__:
    raise SystemExit("Hardware evidence audit requires Python without -O/-OO.")

from pathlib import Path
import collections
import datetime
import hashlib
import json
import re

R=Path(__file__).resolve().parents[1]
B=R/'builds/ai_L06_ai_r5'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def read(rel): return json.loads((R/rel).read_text(encoding='utf-8-sig'))
def check_hashes(report,key):
    hashes=report[key]
    assert hashes
    for name,digest in hashes.items():
        p=R/name.replace('\\','/')
        assert sha(p)==digest, 'stale evidence input '+name
    return {name.replace('\\','/'):digest for name,digest in hashes.items()}
def warnings(path):
    lines=[x for x in path.read_text(errors='replace').splitlines() if 'WARNING:' in x]
    return lines, dict(collections.Counter(re.search(r'[A-Z]+-\d+',x)[0] for x in lines))
def main():
    joint=read('tests/production_joint_r5/summary.json')
    timeout=read('tests/production_joint_r5_timeout/summary.json')
    flash=read('tests/flash_boot_r2/summary.json')
    low=read('tests/hardware/summary.json')
    model=sha(R/'ai_model/model.bfb');fw=sha(R/'ai_model/build/firmware.hex')
    sources={}
    for report in [joint,timeout,flash]:
        assert report['passed'] is True
        sources.update(check_hashes(report,'source_sha256'))
    assert low['passed'] and len(low['tests'])==2
    sources.update(check_hashes(low,'sources_sha256'))
    assert joint['cnn_starts']==178 and joint['inference_cycles']<1500000000
    for k in ['replay_duplicate_pass','same_id_crc_conflict_pass','stale_host_image_pass','reset_absent_flash_pass','corrupted_model_pass']:
        assert joint[k] is True
    assert timeout['real_deadline_pass'] and timeout['cnn_starts']==1
    assert 1400000000<=timeout['inference_cycles']<1500000000
    packet=bytes.fromhex(timeout['result_hex'])
    assert packet[4:8]==bytes([6,0,0,1]) and not any(packet[12:28])
    assert flash['firmware_hex_sha256']==fw and flash['model_sha256']==model
    assert {x['scenario'] for x in flash['cases']}=={'valid','bad_header','bad_payload','unknown'}
    for case in flash['cases']:
        assert case['passed'] and case['no_spi_writes']
        assert case['model_ready']==(case['scenario']=='valid')
    sta=read('builds/ai_L06_ai_r5/sta_signoff.json')
    timing=(B/'phy_1/final_timing.rpt').read_text()
    violations=re.findall(r'(\d+)\s+Viol Endpoints',timing)
    assert len(violations)==50 and all(int(n)==0 for n in violations)
    metrics={k:float(re.search(p,timing)[1]) for k,p in {
        'setup_ns':r'SWNS:\s*([\d.-]+)ns', 'hold_ns':r'HWNS:\s*([\d.-]+)ns',
        'coverage_percent':r'STA coverage\s*:\s*([\d.]+)%',
        'setup_tns_ns':r'STNS:\s*([\d.-]+)ns', 'hold_tns_ns':r'HTNS:\s*([\d.-]+)ns'}.items()}
    assert metrics['setup_ns']>=.100 and metrics['hold_ns']>=.020 and metrics['coverage_percent']>=95
    assert metrics['setup_tns_ns']==metrics['hold_tns_ns']==0
    assert 'Both (Slow and Fast)' in timing and re.search(r'Slow\s*\|\s*yes\s+yes',timing) and re.search(r'Fast\s*\|\s*yes\s+yes',timing)
    for key in ['setup_ns','hold_ns','coverage_percent']: assert sta[key]==metrics[key]
    assert sta['passed'] and sta['bit_sha256']==sha(Path(sta['bit']))
    manifest=read('builds/ai_L06_ai_r5/input_manifest.json')
    origin=read('builds/ai_L06_ai_r5/origin_manifest.json')
    assert origin['passed'] and origin['input_manifest_sha256']==sha(B/'input_manifest.json')
    for name,digest in manifest['sources'].items():assert sha(B/'inputs'/name)==digest
    for name,digest in origin['origin_sources'].items():assert sha(R/'extracted/fpga2'/name)==digest
    assert manifest['bram_kib']==32 and manifest['cnn_capacity']['model_sha256']==model
    assert sha(B/'inputs/build/core/firmware.hex')==fw
    for report,dirname in [(joint,'production_joint_r5'),(timeout,'production_joint_r5_timeout')]:
        assert sha(R/f'tests/{dirname}/firmware.hex')==fw
    # Audit re-export and bitgen report differ only by their generation timestamps.
    def strip_generation(text):return re.sub(r'^Generated\s*:.*$', '',text,flags=re.M)
    assert strip_generation(timing)==strip_generation((B/'phy_1/camera_to_dsi_display_pr.timing').read_text())
    old=R/'extracted/fpga2/build/td/b_board_r17_identity_parity_v1_20261024'
    baseline=(old/'inputs/fpga/xt_vision/td_project/camera_to_dsi_display.sdc').read_text()
    sdc=(B/'inputs/fpga/xt_vision/td_project/camera_to_dsi_display.sdc').read_text()
    assert sdc.startswith(baseline.rstrip()+'\n')
    assert not re.search(r'set_clock_groups|set_false_path\s+-from\s+\[all_',sdc)
    adc=B/'inputs/fpga/xt_vision/user_source/constraints_source/pin.adc'
    pins=dict(re.findall(r'set_pin_assignment\s+\{\s*(\S+)\s*\}\s*\{[^}]*LOCATION\s*=\s*(\S+?);',adc.read_text()))
    assert len(pins.values())==len(set(pins.values()))
    expected={'I_sys_clk':'C4','I_rst_n':'R10','I_uart_rx':'J1','O_uart_tx':'H1','I_link_req':'R3','O_link_ack':'R2','O_link_return':'R1','O_flash_csn':'D14','I_flash_d1':'D16','O_flash_d2':'C16','O_flash_d3':'A13','O_flash_d0':'E13','O_flash_clk':'N6'}
    expected.update({f'I_link_data[{i}]':p for i,p in enumerate(['V2','V1','U2','U1','T4','T3','T2','R5'])})
    assert all(pins.get(k)==v for k,v in expected.items())
    cdc=(B/'audit/console.log').read_text()
    labels=['REQ','ACK','HOST_UART','CALIB','GPIO_REQ']+[f'GPIO_DATA{i}' for i in range(8)]
    for label in labels:
        for stage in [1,2]: assert re.search(f'COUNT_{label}_{stage}=1\\b',cdc)
        text=(B/f'audit/{label}.timing').read_text()
        assert 'Slack' in text and 'No path' not in text
    oldsyn,oldcounts=warnings(next((old/'syn_1').glob('*.logw')))
    newsyn,newcounts=warnings(next((B/'syn_1').glob('*.logw')))
    assert set(newcounts)<=set(oldcounts)
    assert all(newcounts[tag]==oldcounts[tag] for tag in newcounts if tag!='HDL-5001')
    assert newcounts['HDL-5001']==oldcounts['HDL-5001']+1
    oldphy=[x for x in next((old/'phy_1').glob('*.logw')).read_text().splitlines() if 'WARNING:' in x]
    newphy=[x for x in next((B/'phy_1').glob('*092318.logw')).read_text().splitlines() if 'WARNING:' in x]
    assert oldphy==newphy and len(newphy)==2
    summary={'passed':True,'scope':'OFFLINE_FINAL_HARDWARE_EVIDENCE_REVIEW_NOT_BOARD_ACCEPTANCE','metrics':metrics,
        'endpoint_statistics_checked':len(violations),'baseline_constraints_preserved':True,'cdc_pairs_checked':len(labels),
        'pins':expected,'warnings':{'baseline_synthesis':oldcounts,'current_synthesis':newcounts,
        'added':'HDL-5001 anonymous internal synthesis names +1; no new undriven category/count. Existing PicoRV32 directives and vendor DDR warnings unchanged.',
        'physical':newphy,'flash_input_delay':'12ns max/1ns min at 50MHz is conservative per-cycle analysis for a 5MHz enabled receiver. N25Q128 table32 provides 7ns max/1ns min; 5ns extra is a design budget, not a measured board skew. Abnormal-input-delay diagnostic is reviewed, not silently suppressed. Physical JEDEC/loading/readback remains pending.'},
        'timeout_scope':'Real 1.4B CPU cycles with first hardware CNN operation DDR responses stalled, actual production main returns state6 and disables model/RX. Accelerator checks 28s; complete-main >30s/64-bit boundary covered separately by 13 native state tests. No general asynchronous watchdog or permanent CPU DDR-bus-deadlock recovery claimed.',
        'limitations':['Behavioral DDR omits physical DDR controller/init/timing.','Flash model is not actual installed JEDEC/capacity or PCB measurement.','Single registered real-CNN fixture overlaps template enrollment, no accuracy claim.','Questa hardware peripheral bench passes; entire production CNN is Verilator. Paired VIDEO second-simulator status is recorded in its separate validation report.']}
    out=R/'tests/hardware/final_hardware_audit.json'
    out.write_text(json.dumps(summary,indent=2),encoding='utf-8')
    evidence=['tests/production_joint_r5/summary.json','tests/production_joint_r5/run.log','tests/production_joint_r5/input_manifest.json',
        'tests/production_joint_r5_timeout/summary.json','tests/production_joint_r5_timeout/run.log','tests/production_joint_r5_timeout/input_manifest.json',
        'tests/flash_boot_r2/summary.json','tests/flash_boot_r2/valid.json','tests/flash_boot_r2/bad_header.json','tests/flash_boot_r2/bad_payload.json','tests/flash_boot_r2/unknown.json',
        'tests/hardware/summary.json','tests/hardware/questa_r1/2.log','tests/hardware/flash_datasheet_extract.json','tests/hardware/final_hardware_audit.json',
        'tests/ai_model_main_state.json','tests/main_state_unit/run.log','tests/main_state_unit/main_under_test.inc','builds/ai_L06_ai_r5/sta_signoff.json','builds/ai_L06_ai_r5/input_manifest.json',
        'builds/ai_L06_ai_r5/origin_manifest.json','builds/ai_L06_ai_r5/phy_1/final_timing.rpt','builds/ai_L06_ai_r5/phy_1/camera_to_dsi_display_pr.timing','builds/ai_L06_ai_r5/phy_1/console.log',
        'builds/ai_L06_ai_r5/syn_1/console.log','builds/ai_L06_ai_r5/audit/console.log','builds/ai_L06_ai_r5/audit/check.timing',
        'builds/ai_L06_ai_r5/audit/ignored.timing','builds/ai_L06_ai_r5/audit/clock_intersection.timing','ai_model/build/build.json',
        'scripts/audit_final_hardware.py','scripts/build_ai.py','docs/HARDWARE_FINAL_AUDIT.md']
    evidence += [p.relative_to(R).as_posix() for p in B.rglob('*.logw')]
    evidence += [f'builds/ai_L06_ai_r5/audit/{label}.timing' for label in labels]
    evidence += [p.relative_to(R).as_posix() for p in (old/'syn_1').glob('*.logw')]+[p.relative_to(R).as_posix() for p in (old/'phy_1').glob('*.logw')]
    evidence += [(old/'inputs/fpga/xt_vision/td_project/camera_to_dsi_display.sdc').relative_to(R).as_posix()]
    for p in [adc,B/'inputs/fpga/xt_vision/td_project/camera_to_dsi_display.sdc',B/'inputs/fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc']:
        evidence.append(p.relative_to(R).as_posix())
    # Native main tests bind actual production main dependencies and test-only injection harness.
    mainstate=read('tests/ai_model_main_state.json'); assert mainstate['status']=='PASS' and len(mainstate['cases'])==13 and all(c['passed'] for c in mainstate['cases'])
    for key in ['source_sha256','sources','sources_sha256']:
        if key in mainstate:sources.update(check_hashes(mainstate,key))
    def gate(paths,reason):return {'passed':True,'evidence':paths,'reason':reason}
    final={'passed':True,'status':'OFFLINE_PAIRED_CANDIDATE_PENDING_BOARD','ai_build':'builds/ai_L06_ai_r5','final_build_tag':'L06_ai_r5',
        'firmware_hex_sha256':fw,'model_sha256':model,'board_verified':False,'generated_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'gates':{
            'production_main_cnn':gate(evidence[:3],'Final RV32 firmware + GPIO frame + 81 detector and97 identity hardware operations; native result bytes match except elapsed time.'),
            'replay_reset_timeout':gate(evidence[:6]+['tests/ai_model_main_state.json'],'Real cached replay/conflict/stale/reset/corrupt model tests plus 1.4B real-cycle accelerator timeout; native main 64-bit deadline boundaries separately scoped.'),
            'flash_boot_success_failure':gate(evidence[6:11],'Actual production main and mode0 SPI pins boot model, bad header/payload and unknown JEDEC fail closed; no SPI writes.'),
            'TD':gate(['builds/ai_L06_ai_r5/sta_signoff.json','builds/ai_L06_ai_r5/phy_1/final_timing.rpt','tests/hardware/final_hardware_audit.json'],'Final routed bit, both corners,50zero violation endpoint statistics; no constraint relaxation.'),
            'source_freeze':gate(['builds/ai_L06_ai_r5/input_manifest.json','builds/ai_L06_ai_r5/origin_manifest.json','ai_model/build/build.json'],'Current originals/transformed frozen inputs and actual compiled firmware hashes match.'),
            'pins':gate(['tests/hardware/final_hardware_audit.json','builds/ai_L06_ai_r5/input_manifest.json'],'Exact 12-wire link, host UART and QSPI assignments verified unique; reset R10 follows accepted L04 profile.'),
            'warnings':gate(['tests/hardware/final_hardware_audit.json','tests/hardware/flash_datasheet_extract.json','builds/ai_L06_ai_r5/audit/check.timing'],'Original warning classes retained; HDL5001+1 and Flash input timing budget explained. Physical installed-part readback/board timing acceptance remains pending.')},
        'source_sha256':sources,'evidence_hashes':{name:sha(R/name) for name in sorted(set(evidence))},'limitations':summary['limitations']+[summary['timeout_scope']]}
    (R/'tests/production_validation.json').write_text(json.dumps(final,indent=2),encoding='utf-8')
    print('PASS final hardware evidence audit; board acceptance pending')
if __name__=='__main__':main()
