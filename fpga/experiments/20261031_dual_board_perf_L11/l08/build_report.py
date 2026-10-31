"""Record L08 physical-build resources and unresolved vendor warnings."""
from pathlib import Path
import hashlib, json, re
from collections import Counter
from datetime import datetime, timezone
R=Path(__file__).resolve().parents[1]
base=Path(json.loads((R/'BASELINE_L07.json').read_text())['baseline'])
reports={};sources={}
def text(p):
    sources[str(p)]=hashlib.sha256(p.read_bytes()).hexdigest()
    return p.read_text(errors='replace')
def stats(p):
    if not p.is_file(): return {}
    s=text(p)
    return {name:{'used':int(a),'available':int(b),'percent':float(c)}
            for name,a,b,c in re.findall(r'^#(IO|lut6|slice|eram|dsp|pll|gclk)\s+(\d+)\s+out of\s+(\d+)\s+([\d.]+)%',s,re.M)}
def warnings(folder):
    result={}
    for stage in ('syn_1','phy_1'):
        logs=list((folder/stage).glob('*.logw'))
        lines=[line for p in logs for line in text(p).splitlines() if 'WARNING:' in line]
        result[stage]={'counts_by_code':dict(Counter(x.split()[0] for x in lines)),
                       'unique_messages':sorted(set(lines))}
    return result
for name,new,old in [('AI',R/'builds/ai_L08_ai_r1',base/'builds/ai_L07_ai_r3'),
                     ('VIDEO',R/'video/builds/video_L08_video_r3',base/'video/builds/video_L06_v4_r4')]:
    phy=new/'phy_1';oldphy=old/'phy_1'
    check=phy/'camera_to_dsi_display_chk.timing'
    oldcheck=oldphy/'camera_to_dsi_display_chk.timing'
    issues=lambda s:{key:int(n) for key,n in re.findall(r'^\d+\. checking ([^\n(]+)\((\d+)\)',s,re.M)}
    issues_new=issues(text(check)) if check.is_file() else {}
    issues_old=issues(text(oldcheck)) if oldcheck.is_file() else {}
    reports[name]={'resources':stats(phy/'camera_to_dsi_display_phy.area'),
                   'baseline_resources':stats(oldphy/'camera_to_dsi_display_phy.area'),
                   'warnings':warnings(new),'baseline_warning_codes':
                      {k:v['counts_by_code'] for k,v in warnings(old).items()},
                   'timing_check_issues':issues_new,'baseline_timing_check_issues':issues_old}
report={'scope':'ROUTED_BUILD_REVIEW_NOT_BOARD_OR_FULL_CDC_SIGNOFF',
        'generated_utc':datetime.now(timezone.utc).isoformat(),'boards':reports,
        'resources_within_capacity':all(v['used']<=v['available'] for b in reports.values() for v in b['resources'].values()),
        'source_sha256':sources,'script_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        'limitations':['Vendor warnings and unconstrained paths remain; do not describe these builds as warning-free.',
                       'Inherited sensor I2C generated clock, dummy nodes, PLL and IO timing constraints need board-context review.',
                       'No clock, pin, DDR or CNN changes were made to conceal these baseline warnings.']}
p=R/'tests/l08/build_review.json';p.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print('resources_within_capacity:',report['resources_within_capacity'])
for k,v in reports.items():print(k,v['resources'],v['timing_check_issues'])
