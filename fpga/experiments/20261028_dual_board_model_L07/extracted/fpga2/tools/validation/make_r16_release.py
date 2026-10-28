"""Offline evidence gates and immutable r16 release. No board access."""
from pathlib import Path
import csv,datetime,hashlib,json,re,struct,xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r16_identity_fast_20261024'
TAG='b_board_r16_identity_fast_v3_20261024'
BUILD=ROOT/'build/td'/TAG
PKG=ROOT/'models/deploy/r15_fixed_demo_v1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def artifact(p):return dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p))
def fresh(d):
    for name,h in d.get('sources',d.get('inputs',{})).items():
        assert sha(ROOT/name)==h,('stale evidence',name)
def proofs(require_bit=True):
    fm=read(ROOT/'build/r16_identity_fast/firmware_manifest.json');fresh(fm)
    assert fm['fixed_roi'] and fm['abi']==3 and fm['bram_bytes']==24576
    assert fm['memory_end']<16384 and fm['stack_reserved_bytes']==8192
    assert sha(ROOT/'build/r16_identity_fast/firmware.hex')==fm['hex_sha256']
    frozen=read(BUILD/'source_manifest.json')
    norm=lambda s:re.sub(r'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"',s)
    for x in frozen:
        p,q=Path(x['Path']),Path(x['Snapshot']);assert sha(p)==x['SHA256'].lower()
        if p.name=='design_top_wrapper.v':assert norm(p.read_text())==norm(q.read_text())
        else:assert sha(q)==x['SHA256'].lower()
    model=PKG/'model.bfb';assert sha(model)=='608a41716cb3392532e1ff9bcbb922b6bf8db38f0be05589f4443caee6634de2'
    h=struct.unpack_from('<32I',model.read_bytes());assert (h[1],h[4],h[17],h[18])==(3,0,1,1)
    assert model.read_bytes()[h[5]:h[6]]==(ROOT/'models/deploy/exp7_int8_v1/identity.qnet').read_bytes()
    fc=OUT/'fullchain_v1';m=read(fc/'manifest.json');fresh(m);assert m['passed'] and m['cnn_max_k']==512
    cases=list(csv.DictReader((fc/'cases.csv').open()));layers=list(csv.DictReader((fc/'layers.csv').open()))
    assert len(cases)==9 and len(layers)==679 and all(c['result_words_equal']=='1' and c['manifest_words_equal']=='1' for c in cases)
    assert all(x['pass']=='1' and x['network']=='identity' for x in layers)
    soc=[]
    for dirname in ('soc_bridge_v1','soc_direct_v1'):
        m=read(OUT/dirname/'manifest.json');fresh(m);assert m['passed'] and m['bram_words']==6144 and not m['debug_report']
        for name in m['cases']:
            r=read(OUT/dirname/(name+'.json'));assert r['passed'] and r['bram_bytes']==24576
            assert r['stack_watermark_bytes_this_case_only']<8192
            exp=next(x['words'] for x in read(PKG/'board_vectors/manifest.json')['cases'] if x['tag']==name)
            assert len(r['result_words'])==32 and all(x==y for i,(x,y) in enumerate(zip(exp,r['result_words'])) if i not in (21,22))
            soc.append(dict(case=name,**r))
    assert len(soc)==9 and sum(x['real_cdc_bridge'] for x in soc)==3 and sum(x['full_rgb_uart_upload'] for x in soc)==3
    op=ROOT/'evidence/accel/20261024T101700Z_k512/summary.json';d=read(op);fresh(d)
    assert d['max_k']==512 and d['cases']==231 and d['passed']==231
    assert all(sha(ROOT/p)==h for p,h in d['vectors'].items())
    arithmetic=sum('error=0' in x['log'] for x in d['results']);assert arithmetic==223
    integ=ROOT/'evidence/accel/integration_20261024T101700Z/summary.json';d=read(integ);fresh(d)
    assert d['r16'] and d['passed'] and len(d['tests'])==9 and all(x['passed'] for x in d['tests'])
    d=read(OUT/'native_unit.json');fresh(d);assert d['passed']
    assert 'FIXED_PIPELINE_UNIT_PASS' in (OUT/'pipeline_unit.log').read_text()
    suites=list(ET.parse(OUT/'host_tests_v3.xml').getroot().iter('testsuite'))
    assert not sum(int(s.get('failures','0'))+int(s.get('errors','0')) for s in suites)
    host=sum(int(s.get('tests','0')) for s in suites);assert host>=82
    perf=read(OUT/'performance_comparison.json')
    for row in soc:assert perf[row['case']]['r16_cycles']==row['run_cycles']
    for row in soc:
        olddir='soc_bridge_final_v2' if row['real_cdc_bridge'] else 'soc_direct_final_v2'
        priorcase=read(ROOT/'evidence/validation/r15_fixed_identity_20261024'/olddir/(row['case']+'.json'))
        assert priorcase['passed'] and perf[row['case']]['r15_cycles']==priorcase['run_cycles']
    assert perf['registered_wangyao']['r16_cycles']<perf['registered_wangyao']['r15_cycles']
    native=read(ROOT/'build/r16_fixed_native/build.json');fresh(native)
    assert sha(ROOT/'build/r16_fixed_native/fixed_native.exe')==native['sha256']
    env=read(OUT/'host_test_environment.json');assert env['native_sha256']==native['sha256'] and env['failures']==0
    timing=(BUILD/'phy_1/camera_to_dsi_display_pr.timing').read_text()
    m=re.search(r'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns',timing);assert m
    setup,hold=map(float,m.groups());assert setup>=0 and hold>=0,'Do not generate/release a failing bit'
    area=(BUILD/'phy_1/camera_to_dsi_display_phy.area').read_text()
    res={k:int(re.search(r'^#'+k+r'\s+(\d+)',area,re.M)[1]) for k in ('slice','dsp','eram','lut6')}
    assert res['slice']<17564 and res['dsp']<=40 and res['eram']<38
    check=(BUILD/'phy_1/camera_to_dsi_display_chk.timing').read_text()
    for key in ('no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops'):
        assert 'checking '+key+'(0)' in check
    sdc=(ROOT/'fpga/xt_vision/td_project/camera_to_dsi_display.sdc').read_text()
    for bound in ('7.500','20.000'):
        line=next(x for x in sdc.splitlines() if x.startswith('set_max_delay -datapath_only '+bound) and 'get_regs' in x)
        assert '-to' not in line,'Mailbox constraints must cover physically renamed fanout'
    logs=[BUILD/'syn_1/console.log',BUILD/'phy_1/console.log']
    bit=BUILD/'phy_1/camera_to_dsi_display.bit'
    if require_bit:
        assert (BUILD/'phy_1/.bitgen.end.f').is_file() and bit.stat().st_size>0
        logs.append(BUILD/'phy_1/bitgen_console.log')
        static=read(OUT/'routed_review.json');assert static['passed']
        assert sha(Path(static['netlist']))==static['netlist_sha256']
        ps=read(OUT/'ps_syntax.json');assert ps['passed']
        for x in ps['scripts']:assert x['passed'] and sha(ROOT/x['path'])==x['sha256']
        audit=ROOT/'evidence/td'/TAG/'postroute/console.log'
        assert audit.is_file() and 'No regs matched' not in audit.read_text()
        logs.append(audit)
    for p in logs:assert not re.search(r'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|regs|pins|ports) matched',p.read_text(errors='replace')),(p,'TD errors')
    snap=ROOT/'evidence/history/pre_r16_opt_20261024';rollback=read(snap/'manifest.json')
    for x in rollback['files']:assert sha(snap/x['path'])==x['sha256']
    prior=read(ROOT/'evidence/validation/r15_fixed_identity_20261024/release.json')
    assert sha(ROOT/prior['bit']['path'])==prior['bit']['sha256']
    return dict(frozen=frozen,soc=soc,operator=op,integration=integ,host_tests=host,performance=perf,
        td=dict(slices=res['slice'],lut6=res['lut6'],dsp=res['dsp'],eram=res['eram'],setup_wns_ns=setup,hold_wns_ns=hold,
            sta_coverage_percent=float(re.search(r'STA coverage\s*:\s*([\d.]+)%',timing)[1]),errors=0,critical_warnings=0,partial_sta_not_full_signoff=True))
def main():
    assert not (OUT/'release.json').exists(),'Release manifest is immutable'
    d=proofs();bit=BUILD/'phy_1/camera_to_dsi_display.bit';model=PKG/'model.bfb'
    sources=[Path(x['Path']) for x in d['frozen']]
    for folder,patterns in [('tools',['*.py','*.ps1']),('tools/validation',['*.py','*.cpp','*.hpp']),('host',['*.py']),('tests',['*.py','*.c']),('md',['*.md']),('docs',['*r16*.md']),('docx',['*r16*.md'])]:
        for pattern in patterns:sources+=list((ROOT/folder).glob(pattern))
    sources+=list(ROOT.glob('*.ps1'))+[ROOT/'README.md',ROOT/'docs/P1_BASIC_USER_GUIDE.md',ROOT/'config/alert_policy.json']
    artifacts=[bit,model,PKG/'deployment.json',BUILD/'source_manifest.json',d['operator'],d['integration']]
    for folder in ('fullchain_v1','soc_bridge_v1','soc_direct_v1'):
        artifacts+=list((OUT/folder).glob('*'))
    artifacts+=list((PKG/'board_vectors').glob('*'))
    artifacts+=list((ROOT/'evidence/td'/TAG/'postroute').glob('*'))
    for p in (d['operator'],d['integration']):artifacts+=list(p.parent.glob('*.log'))
    artifacts+=list(d['integration'].parent.glob('*_generated.v'))
    for pattern in ('*.log','*.xml','*.json','*.csv','*.timing'):artifacts+=list(OUT.glob(pattern))
    for pattern in ('*.timing','*.area'):artifacts+=list((BUILD/'phy_1').glob(pattern))
    artifacts += [BUILD/'syn_1/console.log',BUILD/'phy_1/console.log',BUILD/'phy_1/bitgen_console.log']
    artifacts+=list((ROOT/'build/r16_identity_fast').glob('firmware.*'))
    artifacts += [ROOT/'build/r16_fixed_native/build.json',ROOT/'build/r16_fixed_native/fixed_native.exe',
        ROOT/'build/validation_r16_gate_inspection_v3/routed.v',ROOT/'build/validation_r16_gate_inspection_v2/routed.v']
    doc=ROOT/'docs/B板r16优化版上板指南.md';assert sha(bit).upper() in doc.read_text(encoding='utf-8')
    report=dict(status='LOCAL_CANDIDATE_NOT_BOARD_TESTED',created_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
        branch='codex/r16-identity-resource-speed-20261024',abi=3,mode='FIXED_ROI_IDENTITY_ONLY',bit=artifact(bit),model=artifact(model),
        identity_weights_changed=False,detector_included=False,thresholds_calibrated=False,fullchain_cases=9,fullchain_layers=679,
        compared_cnn_bytes=47113472,soc_cases=9,soc_cases_with_real_cdc_bridge=3,soc_cases_full_rgb_uart_upload=3,
        operator_cases=231,operator_arithmetic_cases=223,operator_expected_rejection_fault_cases=8,integration_cases=9,
        host_tests=d['host_tests'],td=d['td'],performance=d['performance'],board_tested_this_revision=False,
        rollback_snapshot_files=302,debug_report_enabled=False,cnn_max_k=512,firmware_bram_bytes=24576,stack_reserved_bytes=8192,
        limitations=['No physical DDR/PHY, postroute SDF, board timing or independent recognition accuracy tested',
            'Fixed ROI only; no face presence/landmarks/alignment/liveness; backgrounds can match',
            'Demo templates and provisional thresholds unchanged; regression images are not independent test data',
            'Only 16B transactions; no burst DMA or spatial tile ping-pong; no FPS promise',
            'Partial STA; mailbox limits cover source fanout after packing; not a complete CDC/signoff certificate',
            'This bit supports K<=512; a future larger-K model requires a new build and validation'],
        sources=[artifact(p) for p in sorted(set(sources)) if p.is_file()],
        artifacts=[artifact(p) for p in sorted(set(artifacts)) if p.is_file() and p.name!='release.json'])
    (OUT/'release.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:report[k] for k in ('status','bit','td')},indent=2))
if __name__=='__main__':main()
