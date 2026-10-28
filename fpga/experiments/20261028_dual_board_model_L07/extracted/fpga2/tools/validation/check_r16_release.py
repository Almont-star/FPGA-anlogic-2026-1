"""Read-only local r16 release integrity. Never opens any board interface."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[2]
RELEASE=ROOT/'evidence/validation/r16_identity_fast_20261024/release.json'
def check():
    d=json.loads(RELEASE.read_text(encoding='utf-8'))
    assert d['status']=='LOCAL_CANDIDATE_NOT_BOARD_TESTED' and d['abi']==3
    assert d['fullchain_cases']==9 and d['fullchain_layers']==679 and d['soc_cases']==9
    assert d['operator_cases']==231 and d['integration_cases']==9 and d['host_tests']>=82
    assert not d['identity_weights_changed'] and not d['detector_included']
    assert d['td']['setup_wns_ns']>=0 and d['td']['hold_wns_ns']>=0
    assert d['td']['slices']<17564 and d['td']['eram']<38 and d['td']['dsp']<=40
    assert d['performance']['registered_wangyao']['r16_cycles']<d['performance']['registered_wangyao']['r15_cycles']
    for group in ('sources','artifacts'):
        for x in d[group]:
            p=(ROOT/x['path']).resolve()
            assert ROOT in p.parents and p.is_file() and p.stat().st_size==x['bytes'],('missing/invalid',str(p))
            assert hashlib.sha256(p.read_bytes()).hexdigest()==x['sha256'],('file drift',str(p))
    return dict(status=d['status'],bit=str(ROOT/d['bit']['path']),bit_sha256=d['bit']['sha256'],
                model=str(ROOT/d['model']['path']),td=d['td'],mode='FIXED_ROI_IDENTITY_ONLY',
                board_accessed=False,templates='DEMO_NOT_CAMERA_CALIBRATED',
                note='Only offline/TD evidence. User must manually program SRAM and run r16 acceptance.')
if __name__=='__main__':print(json.dumps(check(),ensure_ascii=False,indent=2))
