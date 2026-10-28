"""Immutable r17 publication from saved offline/TD/real-board evidence only.
No hardware access. Original r16 releases/failures are never edited.
"""
from pathlib import Path
import csv,datetime,hashlib,json,re,struct,xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'evidence/validation/r17_board_parity_20261024'
DEBUG=ROOT/'evidence/board_debug/r17_parity_20261024'
BUILD=ROOT/'build/td/b_board_r17_identity_parity_v1_20261024'
PKG=ROOT/'models/deploy/r15_fixed_demo_v1'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def item(p):return dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p))
def fresh(d):
    for name,h in d.get('sources',d.get('inputs',{})).items():
        assert sha(ROOT/name)==h,('stale input',name)
def main():
    assert not (OUT/'release.json').exists(),'Use a new revision; do not rewrite a release'
    fm=read(ROOT/'build/r17_identity_parity/firmware_manifest.json');fresh(fm)
    assert fm['abi']==3 and fm['bram_bytes']==24576 and fm['memory_end']<16384
    assert sha(ROOT/'build/r17_identity_parity/firmware.hex')==fm['hex_sha256']
    source_paths=set()
    for row in read(BUILD/'source_manifest.json'):
        p,q=Path(row['Path']),Path(row['Snapshot']);assert sha(p)==row['SHA256'].lower()
        if p.name=='design_top_wrapper.v':
            normalize=lambda s:re.sub(r'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"',s)
            assert normalize(p.read_text())==normalize(q.read_text())
        else:assert sha(q)==row['SHA256'].lower()
        source_paths.add(p)
    expected={x['tag']:x['words'] for x in read(PKG/'board_vectors/manifest.json')['cases']}
    soc_count=0
    for directory in ['fullchain_v1','soc_bridge_v1','soc_direct_v1']:
        m=read(OUT/directory/'manifest.json');fresh(m);assert m['passed']
        if directory.startswith('soc'):
            for name in m['cases']:
                result=read(OUT/directory/(name+'.json'));assert result['passed']
                assert all(x==y for i,(x,y) in enumerate(zip(result['result_words'],expected[name])) if i not in (21,22))
                soc_count+=1
    assert soc_count==9
    layers=list(csv.DictReader((OUT/'fullchain_v1/layers.csv').open()));assert len(layers)==679 and all(x['pass']=='1' for x in layers)
    op=read(ROOT/'evidence/accel/20261024T153752Z_k512/summary.json');fresh(op);assert op['passed']==op['cases']==231
    for name,h in op['vectors'].items():assert sha(ROOT/name)==h
    module=read(ROOT/'evidence/accel/integration_20261024T153731Z/summary.json');fresh(module)
    assert module['passed'] and len(module['tests'])==9 and all(x['passed'] for x in module['tests'])
    suites=list(ET.parse(OUT/'host_tests_final.xml').getroot().iter('testsuite'))
    assert sum(int(x.get('tests','0')) for x in suites)==82
    assert not sum(int(x.get('failures','0'))+int(x.get('errors','0')) for x in suites)
    model=PKG/'model.bfb';assert sha(model)=='608a41716cb3392532e1ff9bcbb922b6bf8db38f0be05589f4443caee6634de2'
    h=struct.unpack_from('<32I',model.read_bytes());assert model.read_bytes()[h[5]:h[6]]==(ROOT/'models/deploy/exp7_int8_v1/identity.qnet').read_bytes()
    bit=BUILD/'phy_1/camera_to_dsi_display.bit';assert sha(bit)=='aab63654cd78e5b191e0749d2d7eea49a315e9e71ff36038d1e58c49a9ac5248'
    timing=(BUILD/'phy_1/camera_to_dsi_display_pr.timing').read_text();area=(BUILD/'phy_1/camera_to_dsi_display_phy.area').read_text()
    setup,hold=map(float,re.search(r'SWNS:\s*([\d.-]+)ns[\s\S]*?HWNS:\s*([\d.-]+)ns',timing).groups());assert min(setup,hold)>=0
    td=dict(slices=int(re.search(r'^#slice\s+(\d+)',area,re.M)[1]),lut6=int(re.search(r'^#lut6\s+(\d+)',area,re.M)[1]),
        dsp=int(re.search(r'^#dsp\s+(\d+)',area,re.M)[1]),eram=int(re.search(r'^#eram\s+(\d+)',area,re.M)[1]),
        setup_wns_ns=setup,hold_wns_ns=hold,sta_coverage_percent=float(re.search(r'STA coverage\s*:\s*([\d.]+)',timing)[1]),partial_sta_not_full_signoff=True)
    assert td['slices']<=21216 and td['dsp']<=40 and td['eram']<=108
    for f in [BUILD/'syn_1/console.log',BUILD/'phy_1/console.log',BUILD/'phy_1/bitgen_console.log']:
        assert not re.search(r'ERROR:|CRITICAL-WARNING:',f.read_text()),f
    payload={}
    for name,bound in [('held_wr',7.5),('held_data',7.5),('return',20.0)]:
        t=(OUT/(name+'_payload.timing')).read_text()
        assert 'Type           :     SMD' in t and f'set_max_delay -datapath_only {bound:.3f}' in t
        assert all(int(v)==0 for v in re.findall(r'(\d+) Viol Endpoints',t))
        payload[name]=min(map(float,re.findall(r'Slack\s+:\s*([\d.-]+)ns',t)))
    board=read(OUT/'board_acceptance.json')
    assert board['passed_runs']==36 and board['rounds']==4 and board['bit_sha256']==sha(bit)
    assert board['quant_probe_channels']==192 and board['prefix_compared_bytes']==401408 and board['crc_rejection_recovery']
    for directory in board['result_directories']:
        p=read(Path(directory)/'golden_parity.json');assert p['passed'] and p['completed'] and len(p['cases'])==9
    for folder in ['host','tests']:
        source_paths.update(p for p in (ROOT/folder).glob('*') if p.is_file())
    source_paths.update(ROOT.glob('*.ps1'))
    source_paths.update((ROOT/'tools').glob('*.py'));source_paths.update((ROOT/'tools/validation').glob('*.py'))
    source_paths.add(ROOT/'tools/validation/r17_export_reference.c')
    source_paths.update([ROOT/'README.md',ROOT/'docs/P1_BASIC_USER_GUIDE.md',ROOT/'docs/B板r17实板验证指南.md',ROOT/'docs/B板r17数值修复与实测报告_20261025.md',ROOT/'docx/B板r17实板验证记录_20261025.md'])
    source_paths.update((ROOT/'md').glob('*.md'))
    artifacts=set()
    folders=[OUT,ROOT/'build/r17_identity_parity',PKG,ROOT/'evidence/accel/20261024T153752Z_k512',ROOT/'evidence/accel/integration_20261024T153731Z',
        ROOT/'evidence/td/b_board_r17_identity_parity_v1_20261024/postroute',*[Path(p) for p in board['result_directories']]]
    for folder in folders:artifacts.update(p for p in folder.rglob('*') if p.is_file() and '__pycache__' not in p.parts)
    artifacts.update(p for p in DEBUG.rglob('*') if p.is_file() and 'before' not in p.relative_to(DEBUG).parts and p.suffix!='.exe')
    artifacts.update(p for p in BUILD.rglob('*') if p.is_file() and p.suffix in ('.timing','.area','.json','.log','.cfg','.bit'))
    release=dict(revision='r17',abi=3,status='OFFLINE_TD_AND_RECORDED_BOARD_NUMERICAL_PASS_NOT_CAMERA_ACCURACY',published_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),
        bit=item(bit),model=item(model),td=td,payload_min_setup_ns=payload,
        board_validation=dict(scope=board['status'],port='COM6',rounds=4,passed_runs=36,normal_inference_seconds=board['timing']['normal_run_seconds'],
            report='evidence/validation/r17_board_parity_20261024/board_acceptance.json',physical_power_cycle_tested=False),
        model_weights_templates_thresholds_changed=False,host_neural_fallback=False,flash_written=False,
        sources=[item(p) for p in sorted(source_paths)],artifacts=[item(p) for p in sorted(artifacts)])
    (OUT/'release.json').write_text(json.dumps(release,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(dict(sources=len(source_paths),artifacts=len(artifacts),td=td,board=release['board_validation']),indent=2))
if __name__=='__main__':main()
