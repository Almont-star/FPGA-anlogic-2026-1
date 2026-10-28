"""Record, do not suppress, all unique TD warnings in a completed build."""
import argparse
from datetime import datetime,timezone
import hashlib
import json
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
ap=argparse.ArgumentParser();ap.add_argument('--build-tag',required=True);args=ap.parse_args()
if not re.fullmatch(r'[A-Za-z0-9_-]+',args.build_tag):raise ValueError('invalid tag')
stages=[]
for stage in ('syn_1','phy_1'):
    p=ROOT/'build/td'/args.build_tag/stage/'console.log'
    text=p.read_text(encoding='utf-8-sig',errors='replace')
    warnings=sorted({line.strip() for line in text.splitlines() if 'WARNING:' in line})
    stages.append({'stage':stage,'log_path':str(p),'log_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),
                   'unique_warning_count':len(warnings),'warnings':warnings})
dest=ROOT/'evidence/td'/args.build_tag/'warnings.json'
dest.parent.mkdir(parents=True,exist_ok=True)
dest.write_text(json.dumps({'scope':'UNSUPPRESSED_TD_WARNINGS_NOT_PHYSICAL_SIGNOFF',
 'recorded_at_utc':datetime.now(timezone.utc).isoformat(),'build_tag':args.build_tag,
 'stages':stages},indent=2)+'\n',encoding='utf-8')
print(dest)
