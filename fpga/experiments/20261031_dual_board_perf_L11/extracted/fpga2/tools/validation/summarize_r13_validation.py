"""Summarize independent evidence; offline/read-only to DUT. No signoff-by-test-count."""
from pathlib import Path
import json,csv,hashlib,re,collections,shutil,datetime
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r13_independent_20261023'
read=lambda p:Path(p).read_text(encoding='utf-8-sig',errors='replace')
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
baseline=json.loads(read(OUT/'baseline.json'))
changes=[{'path':x['path'],'before':x['sha256'],'after':sha(ROOT/x['path']) if (ROOT/x['path']).exists() else None} for x in baseline['files'] if not (ROOT/x['path']).exists() or sha(ROOT/x['path'])!=x['sha256']]
operator=ROOT/'evidence/accel/20261023T100226Z/summary.json'
integration=ROOT/'evidence/accel/integration_20261023T100226Z/summary.json'
op=json.loads(read(operator));it=json.loads(read(integration))
full=OUT/'fullchain_verified_latency8';slow=OUT/'fullchain_verified_fixed32';soc=OUT/'full_soc'
assert json.loads(read(full/'manifest.json'))['passed'] and json.loads(read(slow/'manifest.json'))['passed'] and json.loads(read(soc/'manifest.json'))['passed']
rows=list(csv.DictReader((full/'layers.csv').open()));cases=list(csv.DictReader((full/'cases.csv').open()));srows=list(csv.DictReader((slow/'cases.csv').open()))
meta={n:json.loads(read(ROOT/'models/deploy/exp7_int8_v1'/(n+'_network.json'))) for n in ('detector','identity')}
agg=collections.defaultdict(collections.Counter)
for r in rows:
 if r['image']!='registered_ai_test':continue
 o=meta[r['network']]['operator_metadata'][int(r['op'])-1]
 typ='Add' if int(r['kind'])==2 else 'Clip' if int(r['kind'])==3 else 'DW' if o['groups']>1 else 'PW' if o['kh']==o['kw']==1 else 'Conv'
 for k in ('cycles','useful_macs','read_lines','write_lines','compared_bytes'):agg[(r['network'],typ)][k]+=int(r[k])
with (OUT/'performance_by_operator.csv').open('w',newline='',encoding='utf-8-sig') as f:
 fields=['network','operator','cycles','useful_macs','read_lines','write_lines','compared_bytes','equivalent_seconds_at_50MHz_NOT_BOARD'];w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
 for (n,t),c in agg.items():w.writerow(dict(network=n,operator=t,**c,equivalent_seconds_at_50MHz_NOT_BOARD=c['cycles']/50e6))
b=ROOT/'build/td/b_board_r13_independent_20261023_syn';phy=b/'phy_diagnostic'
reports=[b/'syn_1/camera_to_dsi_display_gate.area',b/'syn_1/camera_to_dsi_display_gate.timing',phy/'camera_to_dsi_display_phy.area',phy/'final_timing.rpt',phy/'camera_to_dsi_display_chk.timing',phy/'camera_to_dsi_display_exception.timing',phy/'route.qor',phy/'route_flow.status',phy/'settings.cfg']
rep=OUT/'td_reports';rep.mkdir(exist_ok=True)
for p in reports:shutil.copy2(p,rep/p.name)
t=read(phy/'final_timing.rpt');area=read(phy/'camera_to_dsi_display_phy.area')
number=lambda pat:float(re.search(pat,t).group(1))
td=dict(target='PH1P35MDG324 speed-3',tool='TD 6.2.178840',synthesis_produced=True,standard_build_gate_passed=False,diagnostic_route_completed=True,setup_wns_ns=number(r'SWNS:\s*([-\d.]+)ns'),hold_wns_ns=number(r'HWNS:\s*([-\d.]+)ns'),sta_coverage_percent=number(r'STA coverage\s*:\s*([\d.]+)%'),worst_path='CPU pcpi_mul rs1_reg[19] -> pcpi_mul/mult0_syn_7605.fci',critical_warning='HDL-7166 WATCHDOG unsized 3000000000 overflows 32-bit signed integer in TD',resources={name:int(re.search(pat,area).group(1)) for name,pat in dict(slices=r'#slice\s+(\d+)',td_lut6=r'#lut6\s+(\d+)',slice_registers=r'#slice reg\s+(\d+)',eram=r'#eram\s+(\d+)',dsp=r'#dsp\s+(\d+)').items()},report_sha256={str(p.relative_to(ROOT)):sha(p) for p in reports},release_approved=False)
for c in cases:
 for k in list(c):
  if k!='image':c[k]=int(c[k])
 c['equivalent_seconds_at_50MHz_NOT_BOARD']=c['cycles']/50e6
result=dict(recorded_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),scope='INDEPENDENT_OFFLINE_R13_VALIDATION_NOT_RELEASE_OR_BOARD',baseline_files=len(baseline['files']),input_changes=changes,original_inputs_unchanged=not changes,model_sha256=sha(ROOT/'models/deploy/exp7_int8_v1/model.bfb'),r12_bit_sha256=sha(ROOT/'build/td/b_board_r12_regfile_r1_20261023/phy_1/camera_to_dsi_display.bit'),operator_tests=dict(passed=op['passed'],cases=op['cases'],evidence=str(operator.relative_to(ROOT)),scope=op['scope']),integration_tests=dict(passed=it['passed'],tests=it['tests'],evidence=str(integration.relative_to(ROOT)),scope=it['scope']),host_tests_passed=38,fault_test_passed='tb_cnn_faults PASS' in read(OUT/'fault_run.log'),full_chain=dict(cases=cases,layer_comparisons=len(rows),compared_output_bytes=sum(int(r['compared_bytes']) for r in rows),native_C_postprocess=True,reset_between_layers_or_images=False,memory_model='16B behavioral line interface random 1..8 wait counts; C++ completion edge differs from original Icarus TB',frozen_reference='pre_r13 integer C and frozen six-case 32-word manifest',scope='CNN_RTL_ALL_LAYERS_REAL_SHAPES_NOT_RV32_CACHE_BRIDGE_OR_BOARD'),fixed_32_wait_case=srows[0],actual_firmware_full_soc=json.loads(read(soc/'result.json')),td=td,new_bit_generated=False,board_accessed=False,gate_level_simulated=False,release_approved=False,blockers=['50MHz setup violation -1.338ns','unresolved TD signed constant critical warning','DSP 40/40 leaves no DSP reserve for performance expansion','full bridge/physical DDR/board inference performance not validated','no 1-2s end-to-end evidence; conditional behavioral SoC RUN about 5.655s at 50MHz'])
(OUT/'summary.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
(OUT/'source_integrity.json').write_text(json.dumps(dict(files=len(baseline['files']),unchanged=not changes,changes=changes),indent=2)+'\n',encoding='utf-8')
print(json.dumps(dict(unchanged=not changes,layers=len(rows),cases=len(cases),td=td['resources'],wns=td['setup_wns_ns'],run_seconds_50MHz=result['actual_firmware_full_soc']['run_cycles']/50e6),indent=2))
