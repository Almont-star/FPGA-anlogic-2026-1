from pathlib import Path
import hashlib,json,struct,sys,subprocess,os
import pytest
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(ROOT/'host'),str(ROOT/'tools')]
from fixed_image import prepare_fixed_image
from fixed_bundle import check_fixed_bundle,check_profile,require_fixed_model,PROFILE
from fixed_board_test import decode_fixed_result,annotate
from fixed_evaluation import write_fixed_evaluation
from bundle import bundle_crc
PKG=ROOT/'models/deploy/r15_fixed_demo_v1'
NATIVE=Path(os.environ.get('FPGA_FIXED_NATIVE',str(ROOT/'build/r15_fixed_native/fixed_native.exe')))
@pytest.mark.parametrize('size',[(384,384),(1280,720),(720,1280),(1,1),(113,219)])
@pytest.mark.parametrize('fraction',[.5,.75,1.])
def test_fixed_crop(tmp_path,size,fraction):
    p=tmp_path/'p.png';Image.new('RGB',size,(110,120,130)).save(p)
    original,wire,t=prepare_fixed_image(p,fraction)
    assert original.size==size and wire.size==(112,112) and len(wire.tobytes())==37632
    x,y,xx,yy=t['roi_xyxy'];assert xx-x==yy-y and 0<=x<xx<=size[0] and 0<=y<yy<=size[1]
    assert wire.getpixel((0,0))==(110,120,130) # no black letterbox/stretch
@pytest.mark.parametrize('fraction',[-1,0,1.01])
def test_crop_rejects_bad_fraction(tmp_path,fraction):
    with pytest.raises(ValueError):prepare_fixed_image(tmp_path/'missing.png',fraction)
def test_model_identity_weights_exact_and_no_detector():
    data=(PKG/'model.bfb').read_bytes();h=struct.unpack_from('<32I',data);check_fixed_bundle(data)
    net=(ROOT/'models/deploy/exp7_int8_v1/identity.qnet').read_bytes()
    original=(ROOT/'models/deploy/exp7_int8_v1/model.bfb').read_bytes();old=struct.unpack_from('<32I',original)
    assert original[old[5]:old[5]+len(net)]==net
    assert h[4]==0 and data[h[5]:h[6]]==net and len(data)==128+len(net)+3*260
    meta=json.loads((PKG/'deployment.json').read_text(encoding='utf-8'));assert meta['identity_weights_changed'] is False
    assert meta['model_sha256']==hashlib.sha256(data).hexdigest() and 'DEMO' in meta['status']
@pytest.mark.parametrize('word,value',[(1,2),(4,128),(17,0),(18,2),(5,0),(7,1)])
def test_wrong_or_legacy_bundle_rejected(word,value):
    data=bytearray((PKG/'model.bfb').read_bytes());struct.pack_into('<I',data,word*4,value);struct.pack_into('<I',data,12,bundle_crc(data))
    with pytest.raises(ValueError):check_fixed_bundle(data)
def test_profile_and_loaded_model():
    profile=struct.pack('<8I',PROFILE,1,112,112,3,37632,3,1);check_profile(profile)
    with pytest.raises(RuntimeError):check_profile(profile[:-1])
    good=[3,1,1,0,123,456,50000000,0];require_fixed_model(good,456,123)
    for index,value in [(0,2),(1,3),(2,0),(4,124),(5,457)]:
        bad=good.copy();bad[index]=value
        with pytest.raises(RuntimeError):require_fixed_model(bad,456,123)
def test_fixture_preprocessing_and_result_semantics():
    manifest=json.loads((PKG/'board_vectors/manifest.json').read_text())
    assert len(manifest['cases'])==9
    for c in manifest['cases']:
        _,wire,_=prepare_fixed_image(PKG/'board_vectors'/c['file'],manifest['roi_fraction'])
        assert hashlib.sha256(wire.tobytes()).hexdigest()==c['wire_rgb_sha256']
        r=decode_fixed_result(struct.pack('<32I',*c['words']));assert r['face_detected'] is None
        assert r['warning_required']==(c['tag'] in ['registered_wangyao','registered_zhoujinhao'])
    old=[0]*32;old[0]=0x31424642
    with pytest.raises(ValueError):decode_fixed_result(struct.pack('<32I',*old))
@pytest.mark.parametrize('state,warning',[(4,0),(2,1),(1,0xffffffff)])
def test_error_not_no_warning(state,warning):
    w=[0]*32;w[:4]=[0x31424642,state,warning,0]
    with pytest.raises(ValueError):decode_fixed_result(struct.pack('<32I',*w))
def test_fixed_metrics_have_no_face_presence_and_keep_rejects(tmp_path):
    labels={'a':dict(has_face=1,identity='wangyao'),'b':dict(has_face=0,identity=''),'c':dict(has_face=1,identity='unknown')}
    result={'a':dict(state='quality_insufficient',identity_id=0,warning_required=False),
            'b':dict(state='unmatched',identity_id=0,warning_required=False),'c':dict(state='unmatched',identity_id=0,warning_required=False)}
    rows=write_fixed_evaluation(result,labels,{'wangyao':2},['wangyao'],tmp_path)
    assert all('presence' not in x['task'] for x in rows) and rows[0]['recall']==0 and rows[0]['accuracy']==2/3
    result['b']=dict(state='system_error',identity_id=0,warning_required=None)
    assert all(x['accuracy'] is None for x in write_fixed_evaluation(result,labels,{'wangyao':2},['wangyao'],tmp_path))
def test_native_validation_and_fixed_pipeline():
    exe=NATIVE
    subprocess.run([str(exe),str(PKG/'model.bfb'),'--validate'],check=True)
    # Every independently prepared fixture is replayed by the integer pipeline.
    for case in json.loads((PKG/'board_vectors/manifest.json').read_text())['cases']:
        p=PKG/'board_vectors'/case['tag'];out=exe.parent/('test_'+case['tag']+'.words')
        subprocess.run([str(exe),str(PKG/'model.bfb'),str(p.with_suffix('.rgb')),str(out)],check=True)
        assert out.read_bytes()==p.with_suffix('.words').read_bytes()

@pytest.mark.parametrize('field,value',[(1,2),(4,128),(17,0),(18,9),(5,0),(7,1),(9,32768),(10,65535),(15,32768)])
def test_native_refuses_malformed_fixed_package(tmp_path,field,value):
    data=bytearray((PKG/'model.bfb').read_bytes());struct.pack_into('<I',data,field*4,value);struct.pack_into('<I',data,12,bundle_crc(data))
    p=tmp_path/'bad.bfb';p.write_bytes(data)
    result=subprocess.run([str(NATIVE),str(p),'--validate'],capture_output=True)
    assert result.returncode!=0

@pytest.mark.parametrize('missing_activity',[False,True])
def test_full_host_cli_using_protocol_fixture_only(tmp_path,monkeypatch,missing_activity):
    # TEST FIXTURE ONLY, never import/install this transport in the production host.
    import types,zlib
    from protocol import encode
    import fixed_board_test
    package=(PKG/'model.bfb').read_bytes();crc=check_fixed_bundle(package)
    manifest=json.loads((PKG/'board_vectors/manifest.json').read_text())
    expected={x['wire_rgb_sha256']:x for x in manifest['cases']}
    class FixtureSerial:
        def __init__(self,port,*args,**kwargs):
            assert port=='TEST_ONLY_NO_REAL_DEVICE';self.out=bytearray();self.model=bytearray();self.image=bytearray();self.ready=False;self.iready=False;self.reads=self.writes=0
        def __enter__(self):return self
        def __exit__(self,*args):pass
        def flush(self):pass
        def read(self,n):
            n=min(n,7);b=bytes(self.out[:n]);del self.out[:n];return b
        def write(self,data):
            assert zlib.crc32(data[:-4])==struct.unpack_from('<I',data,len(data)-4)[0]
            _,cmd,_,seq,length=struct.unpack_from('<4sBBHI',data);payload=data[12:-4];assert len(payload)==length
            response=struct.pack('<I',0)
            if cmd==1:response=struct.pack('<8I',3,1,self.ready,self.iready,len(package) if self.ready else 0,crc if self.ready else 0,50000000,0)
            elif cmd==10:response=struct.pack('<8I',PROFILE,1,112,112,3,37632,3,1)
            elif cmd==8:response=struct.pack('<8I',0x42464131,0,2,0,1,1,self.reads,self.writes)
            elif cmd in (2,4):
                offset=struct.unpack_from('<I',payload)[0];target=self.model if cmd==2 else self.image
                if offset==0:target.clear()
                assert len(target)==offset;target.extend(payload[4:])
            elif cmd==3:
                assert bytes(self.model)==package;self.ready=True
            elif cmd==9:
                assert len(self.image)==37632 and zlib.crc32(self.image)==struct.unpack('<I',payload)[0];self.iready=True
            elif cmd==5:
                case=expected[hashlib.sha256(self.image).hexdigest()];words=case['words'].copy();words[21]=75000000
                if words[1]!=3 and not missing_activity:self.reads+=100;self.writes+=50
                response=struct.pack('<32I',*words)
            elif cmd!=7:raise AssertionError('Unexpected command '+str(cmd))
            self.out.extend(encode(cmd|128,seq,response));return len(data)
    monkeypatch.setitem(sys.modules,'serial',types.SimpleNamespace(Serial=FixtureSerial))
    monkeypatch.setattr(sys,'argv',['fixed_board_test','--port','TEST_ONLY_NO_REAL_DEVICE','--golden','--output-dir',str(tmp_path)])
    if missing_activity:
        with pytest.raises(RuntimeError,match='No RTL CNN activity'):fixed_board_test.main()
    else:
        fixed_board_test.main();out=Path((tmp_path/'LATEST.txt').read_text().strip())
        parity=json.loads((out/'golden_parity.json').read_text());assert parity['completed'] and parity['passed'] and len(parity['cases'])==9
        assert len(list(out.glob('*_roi112.png')))==9
