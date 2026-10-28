from pathlib import Path
import struct,sys,zlib,json
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'host'));sys.path.insert(0,str(ROOT/'tools'))
import pytest
from protocol import encode,Link
from board_test import decode_result,prepare_image,artifact_stem
from bundle import ABI,bundle_crc,check_bundle
from evaluation import load_labels,write_evaluation
from check_files import check_package
from PIL import Image
from model_pack import multiplier,qshift,qpixels
from model_pack import pack_bundle
import numpy as np

def result(state,warning=0):
    w=[0]*32;w[0]=0x31424642;w[1]=state;w[2]=warning;return struct.pack('<32I',*w)
@pytest.mark.parametrize('cmd',[1,2,3,4,5,6,7,9])
def test_packet_crc(cmd):
    b=encode(cmd,65535,b'abc');assert b[:4]==b'BFP1';assert zlib.crc32(b[:-4])==struct.unpack('<I',b[-4:])[0]
def test_length_bound():
    with pytest.raises(ValueError):encode(1,0,b'x'*1025)
def test_error_never_no_warning():
    assert decode_result(result(4,0xffffffff))['warning_required'] is None
    with pytest.raises(ValueError):decode_result(result(4,0))
@pytest.mark.parametrize('state',[0,2,3])
def test_only_registered_can_warn(state):
    with pytest.raises(ValueError):decode_result(result(state,1))
def test_no_fake_identity():
    assert decode_result(result(0))['state']=='no_face'
def test_rounding():
    assert list(qshift(np.array([-3,-1,1,3]),1,1))==[-2,-1,1,2]
@pytest.mark.parametrize('ratio',[.001,.5,1.,2.,10.])
def test_multiplier(ratio):
    m,s=multiplier(ratio);assert abs(m/2**s-ratio)<max(ratio,1)*1e-8
def test_pixel_endpoints():assert list(qpixels(np.array([0,127,128,255])))==[-127,0,0,127]
def test_whole_image_letterbox(tmp_path):
    p=tmp_path/'wide.png';Image.new('RGB',(1000,200),'red').save(p)
    original,wire,t=prepare_image(p);assert original.size==(1000,200);assert wire.size==(384,384)
    assert wire.getpixel((0,192))==(255,0,0);assert wire.getpixel((0,0))==(0,0,0)

def test_policy_is_part_of_model_fingerprint():
    policy={'identity_ids':{'a':1,'b':2},'warning_identities':['a']}
    vectors=[(1,np.zeros(128,dtype=np.int16)),(2,np.ones(128,dtype=np.int16))]
    b=pack_bundle(b'net_placeholder0',b'net_placeholder1',vectors,policy,12000,0)
    assert struct.unpack_from('<I',b,4)[0]==ABI
    assert check_bundle(b)==bundle_crc(b)
    changed=bytearray(b);struct.pack_into('<I',changed,32,1<<2)
    assert bundle_crc(changed)!=bundle_crc(b)
    with pytest.raises(ValueError):check_bundle(changed)
    changed=bytearray(b);struct.pack_into('<I',changed,36,12001)
    with pytest.raises(ValueError):check_bundle(changed)
    with pytest.raises(ValueError):check_bundle(b[:-1])

def test_board_metrics_rejections_are_not_removed(tmp_path):
    labels={'a.jpg':{'has_face':1,'identity':'wangyao'},
            'b.jpg':{'has_face':1,'identity':'unknown'},'c.jpg':{'has_face':0,'identity':''}}
    results={'a.jpg':{'state':'quality_insufficient','identity_id':0,'warning_required':False},
             'b.jpg':{'state':'unknown','identity_id':0,'warning_required':False},
             'c.jpg':{'state':'no_face','identity_id':0,'warning_required':False}}
    rows=write_evaluation(results,labels,{'wangyao':2},['wangyao'],tmp_path)
    assert rows[0]['accuracy']==1
    assert rows[1]['samples']==2 and rows[1]['accuracy']==.5
    assert rows[2]['recall']==0
    results['c.jpg']['state']='system_error';results['c.jpg']['warning_required']=None
    rows=write_evaluation(results,labels,{'wangyao':2},['wangyao'],tmp_path)
    assert all(r['accuracy'] is None for r in rows)
    with pytest.raises(ValueError):write_evaluation({},labels,{'wangyao':2},[],tmp_path)

def test_label_checks(tmp_path):
    p=tmp_path/'labels.csv';p.write_text('file,has_face,identity\na.jpg,0,\nb.jpg,1,unknown\n',encoding='utf-8')
    assert len(load_labels(p))==2
    p.write_text('file,has_face,identity\na.jpg,1,\n')
    with pytest.raises(ValueError):load_labels(p)

class MockTransport:
    """Protocol fixture only, NOT a fake inference backend for the application."""
    def __init__(self,corrupt=False):self.data=bytearray();self.corrupt=corrupt
    def write(self,data):
        _,cmd,_,seq,_=struct.unpack_from('<4sBBHI',data)
        out=encode(cmd|128,seq,b'\x00'*4)
        if self.corrupt:out=out[:-1]+bytes([out[-1]^1])
        self.data.extend(out)
    def flush(self):pass
    def read(self,n):
        n=min(n,3);out=bytes(self.data[:n]);del self.data[:n];return out

def test_fragmented_reply_and_crc_failure():
    link=Link(MockTransport(),timeout=.1);assert link.command(1)==b'\0'*4
    link=Link(MockTransport(True),timeout=.1)
    with pytest.raises(ValueError,match='CRC'):link.command(1)

def test_host_has_no_neural_inference_import():
    import ast
    prohibited={'torch','onnx','onnxruntime','tensorflow','cv2','model_pack','prepare_models'}
    for file in (ROOT/'host').glob('*.py'):
        for node in ast.walk(ast.parse(file.read_text(encoding='utf-8'))):
            if isinstance(node,ast.Import):assert all(a.name.split('.')[0] not in prohibited for a in node.names)
            if isinstance(node,ast.ImportFrom):assert (node.module or '').split('.')[0] not in prohibited


def test_package_check_without_board(tmp_path):
    import hashlib,json
    policy={'identity_ids':{'a':1,'b':2},'warning_identities':['a']}
    vectors=[(1,np.zeros(128,dtype=np.int16)),(2,np.ones(128,dtype=np.int16))]
    data=pack_bundle(b'net_placeholder0',b'net_placeholder1',vectors,policy,12000,0)
    meta={'abi':ABI,'model_sha256':hashlib.sha256(data).hexdigest(),'model_bytes':len(data),
          'bundle_crc32':bundle_crc(data),**policy,'tau_q15':12000,'delta_q15':0,
          'face_tau_q15':struct.unpack_from('<i',data,44)[0]}
    (tmp_path/'model.bfb').write_bytes(data)
    (tmp_path/'deployment.json').write_text(json.dumps(meta))
    assert check_package(tmp_path,False)['status']=='FILES_CHECKED_ONLY_NOT_BOARD_TESTED'
    meta['warning_identities']=['b']
    (tmp_path/'deployment.json').write_text(json.dumps(meta))
    with pytest.raises(ValueError,match='policy'):check_package(tmp_path,False)
    meta['warning_identities']=['a'];meta['model_sha256']='wrong'
    (tmp_path/'deployment.json').write_text(json.dumps(meta))
    with pytest.raises(ValueError,match='describe'):check_package(tmp_path,False)


def test_result_filenames_preserve_hash_with_dots_and_subfolders(tmp_path):
    digest='0123456789'+'a'*54
    a=artifact_stem(tmp_path/'group1'/'person.a.jpg',digest)
    b=artifact_stem(tmp_path/'group2'/'person.a.jpg',digest)
    assert a!=b and '0123456789' in a and a.startswith('person.a_')
    output=tmp_path/a
    assert output.with_name(output.name+'.json').name==a+'.json'


def test_selftest_cannot_silently_skip_golden(monkeypatch,tmp_path):
    from board_test import main
    monkeypatch.setattr(sys,'argv',['board_test.py','--port','NEVER_OPEN',
                                 '--selftest-only','--golden-dir',str(tmp_path)])
    with pytest.raises(SystemExit) as error:main()
    assert error.value.code==2


def test_hx1p35a_pin_profile_does_not_reuse_ethernet_as_reset():
    import re
    text=(ROOT/'fpga/xt_vision/user_source/constraints_source/pin.adc').read_text()
    actual=dict(re.findall(r'set_pin_assignment\s*\{\s*(.*?)\s*\}\s*\{\s*LOCATION\s*=\s*(\w+);',text))
    assert actual=={'I_sys_clk':'C4','I_rst_n':'B9','I_uart_rx':'J1','O_uart_tx':'H1',
                    'O_led[0]':'D10','O_led[1]':'E10','O_led[2]':'C6','O_led[3]':'D6'}
    # Documentation/profile test, NOT physical board pin verification.
    assert len(set(actual.values()))==len(actual)


def test_integrated_ddr_profile_matches_selected_device():
    import re
    # TD uses XML-like extensions (raw UsedInP&R and :: tags), not strict XML.
    project=(ROOT/'fpga/xt_vision/td_project/camera_to_dsi_display.al').read_text()
    assert re.search(r'<Device>PH1P35MDG324</Device>',project)
    assert re.search(r'<TOP_MODULE>\s*<LABEL>design_top_wrapper</LABEL>\s*<MODULE>design_top_wrapper</MODULE>',project)
    lines=(ROOT/'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/.params_ddr2.txt').read_text().splitlines()
    params={fields[0].strip():fields[1].strip() for line in lines if len(fields:=line.split(':'))>1}
    for key,value in {'PH1P_DDR_TYPE':'Integrated','PH1P_COMP_DENSITY':'512','PH1P_COMP_TYPE':'x16',
                      'PH1P_REF_CLK':'100.0000','DQ_WIDTH':'16','MC_DATA_WIDTH':'128',
                      'ROW_WIDTH':'13','COL_WIDTH':'10','BA_WIDTH':'2'}.items():
        assert params[key]==value


def test_release_file_integrity_and_scope(tmp_path):
    import hashlib
    from check_release import check_artifacts
    path=tmp_path/'candidate.bit';path.write_bytes(b'not_a_real_bit')
    entry={'path':str(path),'bytes':path.stat().st_size,
           'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
    assert path.resolve() in check_artifacts(tmp_path,[entry])
    with pytest.raises(ValueError,match='duplicated'):
        check_artifacts(tmp_path,[entry,entry])
    with pytest.raises(ValueError,match='escapes'):
        check_artifacts(tmp_path/'different',[entry])
    path.write_bytes(b'tampered_______')
    with pytest.raises(ValueError,match='mismatch'):
        check_artifacts(tmp_path,[entry])


def test_firmware_bram_stack_contract():
    # Static configuration regression; full firmware is separately RTL-tested.
    soc=(ROOT/'fpga/rtl/bface_soc.v').read_text()
    assert 'BRAM_WORDS=6144' in soc and 'STACKADDR(BRAM_WORDS*4)' in soc and 'bram[0:BRAM_WORDS-1]' in soc
    assert 'addr<BRAM_WORDS*4' in soc and 'bram[addr[14:2]]' in soc
    assert 'bram_q<=bram[addr[14:2]];' in soc
    assert 'addr<BRAM_WORDS*4?bram_q:mmio_rdata' in soc
    assert 'la sp, __stack_top' in (ROOT/'firmware/start.S').read_text()
    linker=(ROOT/'firmware/link_r16.ld').read_text()
    assert 'LENGTH = 24K' in linker and '__bss_end < 0x4000' in linker
    assert '__stack_top = ORIGIN(bram) + LENGTH(bram)' in linker
    manifest=json.loads((ROOT/'build/r16_identity_fast/firmware_manifest.json').read_text())
    assert manifest['bram_bytes']==24576 and manifest['stack_reserved_bytes']==8192
    assert manifest['memory_end']<16384


def test_committed_crc_reuse_does_not_remove_integrity_checks():
    firmware=(ROOT/'firmware/main.c').read_text()
    assert 'bf_crc32(FRAME,BF_FRAME_BYTES)' in firmware
    header=(ROOT/'firmware/bface.h').read_text()
    assert '#define BF_FRAME_BYTES (BF_FRAME*BF_FRAME*3u)' in header
    assert 'bf_run_verified(BUNDLE,FRAME,ARENA,SCRATCH,&r,progress,image_crc)' in firmware
    assert 'image_ready=0;if(off>' in firmware
    assert 'u32(packet)!=image_crc' in firmware
    assert 'crc)!=u32(tail)' in firmware
    pipeline=(ROOT/'firmware/pipeline.c').read_text()
    assert 'quality(scratch,h,valid)' in pipeline
    assert 'bf_crc32(embedding,128*2)' in pipeline


def test_bridge_owns_its_per_domain_reset_release():
    top=(ROOT/'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v').read_text()
    bridge=top.split('bf_ddr_bridge bridge(',1)[1].split(');',1)[0]
    # Startup hold qualifies the raw asynchronous button, NOT CPU-domain release.
    assert '.resetn(board_resetn)' in bridge
    assert 'wire board_resetn=I_rst_n&startup[19];' in top
    assert 'always @(posedge I_sys_clk or negedge I_rst_n)' in top
    assert 'reg [19:0] startup=0;' in top
    assert '.resetn(resetn)' not in bridge


def test_skip_upload_requires_ready_crc_size_and_healthy_firmware():
    from board_test import require_loaded_model
    info=[2,1,1,0,1833044,817350752,50000000,0]
    require_loaded_model(info,817350752,1833044)
    for index,value in [(0,1),(1,0),(1,3),(2,0),(4,1833043),(5,0)]:
        wrong=list(info);wrong[index]=value
        with pytest.raises(RuntimeError,match='specified model'):
            require_loaded_model(wrong,817350752,1833044)


def test_deployment_metadata_is_utf8_not_windows_default(tmp_path):
    from board_test import load_metadata
    import json
    expected={'gallery_sources':[{'source':'data/训练集/登记照片.jpg'}]}
    (tmp_path/'deployment.json').write_text(json.dumps(expected,ensure_ascii=False),encoding='utf-8-sig')
    assert load_metadata(tmp_path/'model.bfb')==expected

def test_accelerator_status_rejects_cpu_only_busy_and_faulted():
    from board_test import accelerator_status
    w=[0x42464131,0,2,0,123,16,101,33]
    assert accelerator_status(struct.pack('<8I',*w))['read_lines']==101
    for index,value in [(0,0),(2,1),(2,4),(2,8),(3,5)]:
        bad=list(w);bad[index]=value
        with pytest.raises(RuntimeError):accelerator_status(struct.pack('<8I',*bad))
    with pytest.raises(ValueError):accelerator_status(b'')
