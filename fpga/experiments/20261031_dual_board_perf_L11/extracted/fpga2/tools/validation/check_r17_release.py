"""Read-only r17 file integrity. Does NOT contact or identify the running board."""
from pathlib import Path
import hashlib,json
ROOT=Path(__file__).resolve().parents[2]
RELEASE=ROOT/'evidence/validation/r17_board_parity_20261024/release.json'
def check():
    d=json.loads(RELEASE.read_text(encoding='utf-8'))
    if d['revision']!='r17' or d['abi']!=3:raise ValueError('Wrong release')
    for group in ('sources','artifacts'):
        for x in d[group]:
            p=(ROOT/x['path']).resolve()
            if ROOT not in p.parents or not p.is_file() or p.stat().st_size!=x['bytes'] or hashlib.sha256(p.read_bytes()).hexdigest()!=x['sha256']:
                raise RuntimeError('r17 file drift/missing: '+str(p))
    return dict(status='LOCAL_R17_INTEGRITY_PASS',bit=str(ROOT/d['bit']['path']),bit_sha256=d['bit']['sha256'],
        model=str(ROOT/d['model']['path']),td=d['td'],
        recorded_board_validation=d['board_validation'],board_contacted_by_this_check=False,
        note='Historical board numerical parity is NOT camera accuracy. This check cannot identify the bit currently running on your board.')
if __name__=='__main__':print(json.dumps(check(),ensure_ascii=False,indent=2))
