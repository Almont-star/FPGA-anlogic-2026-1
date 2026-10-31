"""Assemble an evidence-backed local bit candidate. No board interfaces."""
from pathlib import Path
import hashlib,json,re,csv,xml.etree.ElementTree as ET,datetime
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r14_timing_release_20261023'
BUILD=ROOT/'build/td/b_board_r14_bounded_control_20261023'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def check_sources(m):
    src=m.get('sources',m.get('inputs',{}));assert src
    for p,h in src.items():assert sha(ROOT/p)==h,('stale tested input',p)
def artifact(p):return dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p))
def main():
    assert not (OUT/'release.json').exists(),'release manifests are immutable'
    artifacts=[]
    model=ROOT/'models/deploy/exp7_int8_v1/model.bfb'
    assert sha(model)=='daa8dfb231db895b4de16987f18c0cfaf13d36958d018d0fa360056b289c4837'
    bit=BUILD/'phy_1/camera_to_dsi_display.bit'
    assert bit.is_file() and (BUILD/'phy_1/.bitgen.end.f').is_file()
    fw=ROOT/'build/r13_accelerator/firmware_manifest.json';check_sources(read(fw))
    fm=read(fw);assert sha(ROOT/'build/r13_accelerator/firmware.hex')==fm['hex_sha256']
    fc=OUT/'fullchain_bounded_latency8/manifest.json';m=read(fc);assert m['passed'];check_sources(m)
    rows=list(csv.DictReader((fc.parent/'cases.csv').open()))
    assert len(rows)==6 and sum(int(r['layers']) for r in rows)==874
    assert all(r['manifest_words_equal']=='1' and r['result_words_equal']=='1' for r in rows)
    artifacts += [fc,fc.parent/'cases.csv',fc.parent/'layers.csv',fc.parent/'run.log']
    operator=integration=None
    for p in sorted((ROOT/'evidence/accel').glob('*/summary.json')):
        d=read(p)
        try:check_sources(d)
        except (AssertionError,FileNotFoundError):continue
        if d.get('cases')==231 and d.get('passed')==231:operator=p
        if d.get('passed') is True and len(d.get('tests',[]))==8 and all(x['passed'] for x in d['tests']):integration=p
    assert operator and integration,'current 231/8 regression evidence missing'
    artifacts += [operator,integration]
    cases=['soc_bridge_release_wangyao','soc_bridge_release_no_face','soc_bridge_release_quality_insufficient',
           'soc_release_ai_test','soc_release_unknown','soc_release_registered_zhoujinhao']
    soc=[]
    for name in cases:
        p=OUT/name/'manifest.json';m=read(p);assert m['passed'];check_sources(m)
        result=read(p.parent/'result.json');assert result['passed'];soc.append(dict(case=name,**result))
        artifacts += [p,p.parent/'result.json',p.parent/'run.log']
    assert sum(c['real_cdc_bridge'] for c in soc)==3
    xml=OUT/'host_release.xml';testsuites=ET.parse(xml).getroot();suites=list(testsuites.iter('testsuite'))
    assert sum(int(s.get('failures','0'))+int(s.get('errors','0')) for s in suites)==0
    host_tests=sum(int(s.get('tests','0')) for s in suites);assert host_tests>=39
    artifacts += [xml,OUT/'host_release.log']
    for name in ('cnn_faults','cnn_watchdog_default','iterative_mul'):
        p=OUT/f'bounded_{name}_run.log';assert ' PASS ' in p.read_text();artifacts.append(p)
    p=OUT/'bounded_cnn_address_bounds_run.log';assert '4096' in p.read_text() and ' PASS ' in p.read_text();artifacts.append(p)
    timing=BUILD/'phy_1/camera_to_dsi_display_pr.timing';t=timing.read_text()
    match=re.search(r'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns',t);assert match
    setup,hold=map(float,match.groups());assert setup>=0 and hold>=0
    area=BUILD/'phy_1/camera_to_dsi_display_phy.area';a=area.read_text()
    resource={k:int(re.search(r'^#'+k+r'\s+(\d+)',a,re.M)[1]) for k in ('slice','dsp','eram')}
    assert resource['slice']<=21216 and resource['dsp']<=40 and resource['eram']<=108
    logs=[BUILD/'syn_1/console.log',BUILD/'phy_1/console.log',BUILD/'phy_1/bitgen_console.log']
    for p in logs:assert not re.search(r'ERROR:|CRITICAL-WARNING:|No (clocks|nets|cells|pins|ports) matched',p.read_text(errors='replace'))
    checks=BUILD/'phy_1/camera_to_dsi_display_chk.timing';check=checks.read_text()
    for key in ('no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops'):
        assert f'checking {key}(0)' in check
    frozen=read(BUILD/'source_manifest.json');normalize=lambda s:re.sub(r'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"',s)
    for x in frozen:
        p=Path(x['Path']);s=Path(x['Snapshot']);assert sha(p)==x['SHA256'].lower()
        if p.name=='design_top_wrapper.v':assert normalize(p.read_text())==normalize(s.read_text())
        else:assert sha(s)==x['SHA256'].lower()
    review=OUT/'dangling_review.json';assert read(review)['lslice']['byteaddr_sinks']==24
    artifacts += [bit,model,fw,timing,area,checks,BUILD/'source_manifest.json',review,*logs]
    artifacts += [BUILD/'phy_1/camera_to_dsi_display_exception.timing',ROOT/'models/deploy/exp7_int8_v1/deployment.json',ROOT/'models/deploy/exp7_int8_v1/board_vectors/manifest.json']
    source_paths=[Path(x['Path']) for x in frozen]
    source_paths += [*sorted((ROOT/'host').glob('*.py')),*sorted((ROOT/'tests').glob('*.py')),
                     ROOT/'run_board_test.ps1',ROOT/'run_r14_acceptance.ps1',ROOT/'check_files.ps1',
                     ROOT/'tools/build_td.ps1',ROOT/'tools/bitgen_from_routed.ps1',
                     *sorted((ROOT/'tools/validation').glob('*'))]
    source_paths=[p for p in source_paths if p.is_file()]
    report=dict(status='LOCAL_CANDIDATE_NOT_BOARD_TESTED',date=datetime.datetime.now(datetime.timezone.utc).isoformat(),
        branch='codex/r14-timing-bit-release-20261023',bit=artifact(bit),model=artifact(model),
        fullchain_cases=6,fullchain_layers=874,soc_cases=6,soc_cases_with_real_cdc_bridge=3,
        operator_cases=231,integration_cases=8,host_tests=host_tests,
        td=dict(setup_wns_ns=setup,hold_wns_ns=hold,slices=resource['slice'],dsp=resource['dsp'],eram=resource['eram'],
                sta_coverage_percent=float(re.search(r'STA coverage\s*:\s*([\d.]+)%',t)[1]),
                critical_warnings=0,errors=0,partial_sta_not_full_signoff=True),
        soc=soc,board_tested_this_revision=False,no_pc_inference_fallback=True,
        limitations=['Behavioral pAXI memory, no vendor DDR controller/PHY or postroute gate simulation',
          'Model/RGB preloaded for full-model SoC simulation; full UART upload not simulated',
          'Golden fixtures are numerical regression, not independent accuracy statistics',
          'Single-line DDR, no burst/tile ping-pong, no 1-2s guarantee',
          'Partial STA; see constraint review for dummy nodes and asynchronous I/O'],
        artifacts=[artifact(p) for p in sorted(set(artifacts))],sources=[artifact(p) for p in sorted(set(source_paths))])
    (OUT/'release.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:report[k] for k in ('status','bit','td')},indent=2))
if __name__=='__main__':main()
