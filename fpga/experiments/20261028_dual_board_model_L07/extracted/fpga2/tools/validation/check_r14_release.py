"""Read-only local release-integrity gate. Never opens any board interface."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[2]
RELEASE=ROOT/'evidence/validation/r14_timing_release_20261023/release.json'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def check():
    d=json.loads(RELEASE.read_text(encoding='utf-8'))
    assert d['status']=='LOCAL_CANDIDATE_NOT_BOARD_TESTED'
    assert d['td']['setup_wns_ns']>=0 and d['td']['hold_wns_ns']>=0
    assert d['td']['dsp']<=40 and d['td']['eram']<=108 and d['td']['slices']<=21216
    assert d['td']['critical_warnings']==0 and d['td']['errors']==0
    assert d['fullchain_cases']==6 and d['fullchain_layers']==874 and d['soc_cases']==6
    assert d['operator_cases']==231 and d['integration_cases']==8 and d['host_tests']>=39
    for group in ('artifacts','sources'):
        for item in d[group]:
            p=ROOT/item['path'];assert p.is_file() and sha(p)==item['sha256'],('file drift',str(p))
    return dict(status=d['status'],bit=str(ROOT/d['bit']['path']),bit_sha256=d['bit']['sha256'],
                td_run=True,bit_generated=True,board_tested_this_revision=False,
                note='LOCAL FILES AND OFFLINE EVIDENCE ONLY; no live accuracy/speed claim')
if __name__=='__main__':print(json.dumps(check(),ensure_ascii=False,indent=2))
