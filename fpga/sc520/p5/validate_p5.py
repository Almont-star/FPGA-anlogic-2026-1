from pathlib import Path
import hashlib,json,re,subprocess,sys,tempfile,zipfile
case=Path(__file__).resolve().parent
workspace=case.parents[2]
out=workspace/'bitstream_archive/test_versions/sc520_P5_pre_tone_20261013'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
release=read(out/'release.json')
assert release['identity']=='P5' and release['osd']=='F60' and not release['measurement_panel']
assert release['timing']['SWNS']>=0 and release['timing']['HWNS']>=0
assert release['timing']['STNS']==release['timing']['HTNS']==0
assert release['hardware']=='NOT_RUN' and release['actual_fps']=='NOT_MEASURED'
manifest=read(out/'package_manifest.json')
listed={p['path'] for p in manifest}
actual={p.relative_to(out).as_posix() for p in out.rglob('*') if p.is_file()}
assert actual==listed|{'package_manifest.json','SHA256SUMS.txt'}
for p in manifest:
    path=(out/p['path']).resolve()
    assert path.is_relative_to(out.resolve()) and path.stat().st_size==p['bytes'] and sha(path)==p['sha256']
for line in (out/'SHA256SUMS.txt').read_text().splitlines():
    digest,name=line.split('  ',1)
    assert sha(out/name)==digest
assert sha(out/release['bit'])==release['sha256']
assert sha(out/release['bit'])==sha(case/'color_tone/fpga/xt_vision/td_project'/release['build_tag']/'phy_1/camera_to_dsi_display.bit')
for name,parent in [('sc520_P4_temporal.bit','sc520_P4_temporal_20261013'),('sc520_P3_frame_awb.bit','sc520_P3_frame_awb_20261012')]:
    assert sha(out/'rollback'/name)==sha(workspace/'bitstream_archive/test_versions'/parent/name)
protected=read(out/'reports/protected_parents.json')
assert all(sha(Path(p))==h for p,h in protected.items())
inputs=read(out/'reports/source_manifest.json')
assert len(inputs)==231
archive=out/'sources/sc520_P5_sources.zip'
with zipfile.ZipFile(archive) as z:
    names=set(z.namelist())
    assert len(names)==len(z.namelist())
    for name in names:assert not Path(name).is_absolute() and '..' not in Path(name).parts,name
    for p in inputs:assert hashlib.sha256(z.read('color_tone/'+p['Path'])).hexdigest()==p['SHA256'].lower()
    def evidence_source(path,digest):
        path=Path(path)
        name=path.relative_to(case).as_posix() if path.is_absolute() else path.as_posix()
        if name in names:actual_hash=hashlib.sha256(z.read(name)).hexdigest()
        else:actual_hash=sha(out/'validation'/name)
        assert actual_hash==digest,name
    unit=read(out/'validation/pre_tone_tests/result.json')
    assert unit['result']=='PASS'
    for p,h in unit['sources'].items():evidence_source(p,h)
    for test in unit['tests']:
        for p,h in test['files'].items():assert sha(out/'validation/pre_tone_tests'/p)==h
    for p in read(out/'validation/temporal_integration/Questa_p5_final/inputs.json'):evidence_source(p['path'],p['sha256'])
    assert read(out/'validation/temporal_integration/Questa_p5_final/summary.json')['result']=='PASS'
    app=read(out/'validation/app_result.json')
    assert app['result']=='PASS' and len(app['tests'])==9
    for p,h in app['sources'].items():evidence_source(p,h)
    for p,h in app['files'].items():assert sha(out/'validation'/p)==h
    assert sha(out/'validation/app_final_r5.log')==app['console_sha256']
    with tempfile.TemporaryDirectory(prefix='p5_zip_check_',dir=case) as temp:
        extracted=Path(temp).resolve()
        assert extracted.is_relative_to(case.resolve()) and extracted!=case.resolve()
        z.extractall(extracted)
        project=extracted/'color_tone/fpga/xt_vision/td_project/camera_to_dsi_display.al'
        for reference in re.findall(r'<File Path="([^"]+)"',project.read_text(encoding='utf-8-sig')):
            target=(project.parent/reference).resolve()
            assert target.is_relative_to(extracted) and target.is_file(),reference
        result=subprocess.run([sys.executable,str(extracted/'relocate_project.py')],capture_output=True,text=True,timeout=60)
        assert result.returncode==0 and 'P5 project paths verified' in result.stdout,result.stdout+result.stderr
        for p in inputs:
            if not p['Path'].endswith('/camera_to_dsi_display.al'):assert sha(extracted/'color_tone'/p['Path'])==p['SHA256'].lower()
record=dict(result='PASS',files=len(actual),source_inputs=len(inputs),zip_members=len(names),protected_parent_files=len(protected),
            bit_sha256=release['sha256'],hardware='NOT_RUN',actual_fps='NOT_MEASURED')
(case/'delivery_validation_p5.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
print(json.dumps(record,indent=2))
