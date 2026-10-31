"""Read-only local r15 integrity check. Never opens a board interface."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[2]
RELEASE=ROOT/'evidence/validation/r15_fixed_identity_20261024/release.json'
def check():
    d=json.loads(RELEASE.read_text(encoding='utf-8'))
    assert d['status']=='LOCAL_CANDIDATE_NOT_BOARD_TESTED' and d['mode']=='FIXED_ROI_IDENTITY_ONLY'
    assert d['fullchain_cases']==9 and d['fullchain_layers']==679 and d['soc_cases']==9 and d['soc_cases_full_rgb_uart_upload']==3
    assert d['integration_cases']==8 and d['host_tests']>=82 and not d['identity_weights_changed'] and not d['detector_included']
    assert d['td']['setup_wns_ns']>=0 and d['td']['hold_wns_ns']>=0
    assert d['td']['slices']<=21216 and d['td']['dsp']<=40 and d['td']['eram']<=108
    assert not d['td']['errors'] and not d['td']['critical_warnings']
    for group in ('artifacts','sources'):
        for x in d[group]:
            p=(ROOT/x['path']).resolve()
            assert ROOT in p.parents and p.is_file() and p.stat().st_size==x['bytes'],('missing/invalid file',str(p))
            assert hashlib.sha256(p.read_bytes()).hexdigest()==x['sha256'],('file drift',str(p))
    return dict(status=d['status'],bit=str(ROOT/d['bit']['path']),bit_sha256=d['bit']['sha256'],
                model=str(ROOT/d['model']['path']),mode=d['mode'],templates='DEMO_NOT_CAMERA_CALIBRATED',
                board_accessed=False,board_tested_this_revision=False,note='Local files/offline evidence only. Run user-authorized board acceptance separately.')
if __name__=='__main__':print(json.dumps(check(),ensure_ascii=False,indent=2))
