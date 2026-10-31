"""Evidence-gated local r15 candidate. Never accesses a board or trains a model."""
from pathlib import Path
import csv,datetime,hashlib,json,re,struct,xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r15_fixed_identity_20261024'
BUILD=ROOT/'build/td/b_board_r15_fixed_identity_v1_20261024'
PKG=ROOT/'models/deploy/r15_fixed_demo_v1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def artifact(p):return dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p))
def fresh(m):
    for name,h in m.get('sources',m.get('inputs',{})).items():assert sha(ROOT/name)==h,('stale evidence source',name)
def main():
    assert not (OUT/'release.json').exists(),'Release manifests are immutable'
    bit=BUILD/'phy_1/camera_to_dsi_display.bit';model=PKG/'model.bfb'
    assert (BUILD/'phy_1/.bitgen.end.f').is_file() and bit.stat().st_size==1789539
    meta=read(PKG/'deployment.json');assert sha(model)==meta['model_sha256']
    header=struct.unpack_from('<32I',model.read_bytes());assert (header[1],header[4],header[17],header[18])==(3,0,1,1)
    old_model=ROOT/'models/deploy/exp7_int8_v1/model.bfb';old_header=struct.unpack_from('<32I',old_model.read_bytes())
    identity=(ROOT/'models/deploy/exp7_int8_v1/identity.qnet').read_bytes()
    assert old_model.read_bytes()[old_header[5]:old_header[5]+len(identity)]==identity==model.read_bytes()[header[5]:header[6]]
    fm=read(ROOT/'build/r15_fixed_identity/firmware_manifest.json');fresh(fm)
    assert fm['abi']==3 and fm['fixed_roi'] and sha(ROOT/'build/r15_fixed_identity/firmware.hex')==fm['hex_sha256']
    frozen=read(BUILD/'source_manifest.json')
    norm=lambda s:re.sub(r'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"',s)
    for x in frozen:
        p,q=Path(x['Path']),Path(x['Snapshot']);assert sha(p)==x['SHA256'].lower()
        if p.name=='design_top_wrapper.v':assert norm(p.read_text())==norm(q.read_text())
        else:assert sha(q)==x['SHA256'].lower()
    fc=OUT/'fullchain_v1';fresh(read(fc/'manifest.json'));assert read(fc/'manifest.json')['passed']
    cases=list(csv.DictReader((fc/'cases.csv').open()));layers=list(csv.DictReader((fc/'layers.csv').open()))
    assert len(cases)==9 and len(layers)==679 and sum(int(c['layers']) for c in cases)==679
    assert all(c['result_words_equal']=='1' and c['manifest_words_equal']=='1' for c in cases)
    assert all(x['network']=='identity' and x['pass']=='1' for x in layers)
    soc=[]
    for dirname in ('soc_bridge_final_v2','soc_direct_final_v2'):
        d=read(OUT/dirname/'manifest.json');fresh(d);assert d['passed']
        for name in d['cases']:
            r=read(OUT/dirname/(name+'.json'));assert r['passed'];soc.append(dict(case=name,**r))
    assert len(soc)==9 and sum(x['real_cdc_bridge'] for x in soc)==3 and sum(x['full_rgb_uart_upload'] for x in soc)==3
    for row in soc:
        expected=next(x for x in read(PKG/'board_vectors/manifest.json')['cases'] if x['tag']==row['case'])['words']
        assert all(x==y for i,(x,y) in enumerate(zip(expected,row['result_words'])) if i not in (21,22))
    integrations=[]
    for p in sorted((ROOT/'evidence/accel').glob('integration_*/summary.json')):
        d=read(p)
        if not d.get('fixed_roi') or not d.get('passed'):continue
        try:fresh(d)
        except (AssertionError,FileNotFoundError):continue
        assert len(d['tests'])==8 and all(x['passed'] for x in d['tests']);integrations.append(p)
    assert integrations,'No current r15 integration proof';integration=integrations[-1]
    prior=read(ROOT/'evidence/validation/r14_timing_release_20261023/release.json')
    candidates=[ROOT/x['path'] for x in prior['artifacts'] if x['path'].startswith('evidence/accel/') and x['path'].endswith('/summary.json')]
    operators=[]
    for p in candidates:
        d=read(p)
        if d.get('cases')==231 and d.get('passed')==231:fresh(d);operators.append(p)
    assert operators,'Inherited operator proof does not match current RTL'
    junit=ET.parse(OUT/'host_tests_final.xml').getroot();suites=list(junit.iter('testsuite'))
    assert sum(int(s.get('errors','0'))+int(s.get('failures','0')) for s in suites)==0
    host_tests=sum(int(s.get('tests','0')) for s in suites);assert host_tests>=82
    assert 'FIXED_PIPELINE_UNIT_PASS' in (OUT/'pipeline_unit.log').read_text()
    for name in ('native_unit.json','tools_smoke.json'):
        m=read(OUT/name);assert m['passed'];fresh(m)
    ps=read(OUT/'ps_syntax.json');assert ps['passed']
    for x in ps['scripts']:assert x['passed'] and sha(ROOT/x['path'])==x['sha256']
    timing=(BUILD/'phy_1/camera_to_dsi_display_pr.timing').read_text();m=re.search(r'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns',timing)
    assert m;setup,hold=map(float,m.groups());assert setup>=0 and hold>=0
    area=(BUILD/'phy_1/camera_to_dsi_display_phy.area').read_text()
    resources={k:int(re.search(r'^#'+k+r'\s+(\d+)',area,re.M)[1]) for k in ('slice','dsp','eram')}
    assert resources['slice']<=21216 and resources['dsp']<=40 and resources['eram']<=108
    logs=[BUILD/'syn_1/console.log',BUILD/'phy_1/console.log',BUILD/'phy_1/bitgen_console.log']
    warnings=[]
    for p in logs:
        text=p.read_text(errors='replace');assert not re.search(r'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|pins|ports) matched',text)
        warnings.extend(dict(file=p.relative_to(ROOT).as_posix(),message=line) for line in text.splitlines() if 'WARNING:' in line)
    (OUT/'td_warnings.json').write_text(json.dumps(dict(errors=0,critical_warnings=0,warnings=warnings,
        note='Retained vendor-IP/clock warnings; not a warning-free or fully signed-off design'),indent=2),encoding='utf-8')
    chk=(BUILD/'phy_1/camera_to_dsi_display_chk.timing').read_text()
    for key in ('no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops'):
        assert 'checking '+key+'(0)' in chk
    review=read(OUT/'dangling_review.json');assert review['lslice']['byteaddr_sinks']==24 and len(review['dsps'])==16
    assert sha(Path(review['netlist']))==review['netlist_sha256']
    rollback=ROOT/'evidence/history/pre_r15_fixed_roi_20261024';snap=read(rollback/'snapshot.json')
    for x in snap['files']:assert sha(rollback/x['path'])==x['sha256'],'Rollback snapshot drift'
    assert sha(old_model)=='daa8dfb231db895b4de16987f18c0cfaf13d36958d018d0fa360056b289c4837'
    assert sha(ROOT/prior['bit']['path'])==prior['bit']['sha256']
    artifacts=[bit,model,PKG/'deployment.json',ROOT/'build/r15_fixed_identity/firmware_manifest.json',ROOT/'build/r15_fixed_identity/firmware.hex',ROOT/'build/r15_fixed_identity/firmware.bin',BUILD/'source_manifest.json',integration,*operators,
               OUT/'host_tests_final.xml',OUT/'host_tests_final.log',OUT/'pipeline_unit.log',OUT/'native_unit.json',OUT/'dangling_review.json',OUT/'td_warnings.json',OUT/'ps_syntax.json',OUT/'tools_smoke.json',*logs]
    artifacts += list((PKG/'board_vectors').glob('*'))+list(fc.glob('*'))
    for d in ('soc_bridge_final_v2','soc_direct_final_v2'):artifacts+=list((OUT/d).glob('*'))
    for pattern in ('*.timing','*.area'):artifacts+=list((BUILD/'phy_1').glob(pattern))
    artifacts += list(integration.parent.glob('*_run.log'))+[integration.parent/'tb_firmware_fixed.v']
    artifacts += [x for x in (ROOT/'evidence/td/b_board_r15_fixed_identity_v1_20261024/postroute').glob('*') if x.is_file()]
    source=[Path(x['Path']) for x in frozen]
    for dirname,pattern in [('host','*.py'),('tests','*'),('tools','*.py'),('tools','*.ps1'),('tools/validation','*.py'),('tools/validation','*.cpp'),('tools/validation','*.hpp'),('docs','*r15*.md'),('md','*.md')]:
        source+=list((ROOT/dirname).glob(pattern))
    source += list(ROOT.glob('*.ps1'))+[ROOT/'README.md',ROOT/'docs/P1_BASIC_USER_GUIDE.md',ROOT/'config/alert_policy.json']
    doc=ROOT/'docs/B板r15固定框身份识别上板指南.md';assert sha(bit).upper() in doc.read_text(encoding='utf-8')
    report=dict(status='LOCAL_CANDIDATE_NOT_BOARD_TESTED',created_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
        branch='codex/r15-fixed-roi-identity-20261024',mode='FIXED_ROI_IDENTITY_ONLY',abi=3,bit=artifact(bit),model=artifact(model),
        identity_weights_changed=False,detector_included=False,template_status=meta['status'],thresholds_calibrated=False,
        fullchain_cases=9,fullchain_layers=679,compared_cnn_bytes=sum(int(x['compared_bytes']) for x in layers),
        soc_cases=9,soc_cases_with_real_cdc_bridge=3,soc_cases_full_rgb_uart_upload=3,
        operator_cases_reused_by_identical_RTL_hash=231,integration_cases=8,host_tests=host_tests,native_pipeline_branch_test=True,
        td=dict(slices=resources['slice'],dsp=resources['dsp'],eram=resources['eram'],setup_wns_ns=setup,hold_wns_ns=hold,
            sta_coverage_percent=float(re.search(r'STA coverage\s*:\s*([\d.]+)%',timing)[1]),errors=0,critical_warnings=0,partial_sta_not_full_signoff=True),
        soc=soc,board_tested_this_revision=False,no_pc_inference_fallback=True,
        rollback_snapshot_files=len(snap['files']),
        limitations=['No face presence/localization/landmarks/alignment; fixed ROI can match backgrounds',
            'Demo templates use enrollment regression photos; no independent accuracy/false-alarm result',
            'tau0.60/delta0.05 are provisional; no camera calibration or training done',
            'SoC model memory preloaded, 3 cases fully upload RGB from blank frame memory; no full model UART upload simulation',
            'Legacy SoC scope string refers to missing full model upload; full_rgb_uart_upload explicitly records RGB coverage',
            'Behavioral DDR/pAXI only; no vendor controller/PHY, gate SDF, or physical board verification',
            'Very small positive WNS and partial STA; controlled board-test candidate only'],
        artifacts=[artifact(p) for p in sorted(set(artifacts)) if p.is_file()],sources=[artifact(p) for p in sorted(set(source)) if p.is_file()])
    (OUT/'release.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:report[k] for k in ('status','bit','model','td','fullchain_cases','fullchain_layers','soc_cases','host_tests')},indent=2))
if __name__=='__main__':main()
