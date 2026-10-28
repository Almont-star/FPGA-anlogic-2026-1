"""Inspect exported routed connections, without replacing vendor cell semantics."""
from pathlib import Path
import re,json,hashlib,argparse
ROOT=Path(__file__).resolve().parents[2]
ap=argparse.ArgumentParser();ap.add_argument('--release-root',default='evidence/validation/r14_timing_release_20261023');ap.add_argument('--netlist',default='build/validation_r14_gate_inspection/routed.v');a=ap.parse_args()
out=ROOT/a.release_root
net=ROOT/a.netlist
t=net.read_text();report=[]
for block in re.findall(r'PH1P_PHY_DSPSIOU_V2\s*#\([\s\S]*?;',t):
    name=re.search(r'\)\s*\\([^\s]+)\s*\(',block)[1]
    if not re.fullmatch(r'soc/accel/mult\d+_syn_57',name):continue
    y=re.search(r'\.y\((.*?)\),',block,re.S)[1]
    p=re.search(r'\.p\((.*?)\)\);',block,re.S)[1]
    assert '.MULT_MODE("DUAL_9X9")' in block and '[15:0]' in p
    report.append(dict(instance=name,mode='DUAL_9X9',y_connection=y,p_connection=p,
        interpretation='Only low 16 product bits consumed; flagged y[17:16] are not used by the low 9x9 result. Static mapping review, not gate simulation.'))
assert len(report)==16
name='soc/arbiter/data_reg[12]_syn_2'
ls=None
for block in re.findall(r'PH1P_PHY_LSLICE\s*#\([\s\S]*?;',t):
    if re.search(r'\)\s*'+re.escape('\\'+name)+r'\s*\(',block):ls=block;break
assert ls
m=re.search(r'\.ofb\(([^)]+)\)',ls)
connection=m[1] if m else 'PORT OMITTED / UNCONNECTED'
assert m and connection.startswith('_al_n1_')
assert '.INIT_LUT5B(32\'b11111111111111111111111111111111)' in ls and '.OFB_SD("LUTX")' in ls
sinks=len(re.findall(r'\.byteaddr\('+re.escape(connection)+r'\)',t))
assert sinks==24 and len(re.findall(r'\.ofb\('+re.escape(connection)+r'\)',t))==1
d=dict(scope='STATIC_ROUTED_NETLIST_CONNECTIVITY_REVIEW_NOT_VENDOR_PRIMITIVE_SIMULATION_OR_BOARD',
       netlist=str(net),netlist_sha256=hashlib.sha256(net.read_bytes()).hexdigest(),
       dsps=report,lslice=dict(instance=name,port='ofb',connection=connection,byteaddr_sinks=sinks,
           init_lut5b='0xffffffff',ofb_sd='LUTX',lutmode='DLUT5',
           interpretation='NOT an unused output: exported netlist uses this all-ones LUT-B as the _al_n1 constant net for 24 ERAM byteaddr sinks. No missing net driver found. Primitive behavior is not simulated.'),
       residual='Vendor primitive internals encrypted; no postroute/SDF or PHY simulation claimed. Retain as controlled candidate risk.')
(out/'dangling_review.json').write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
print('Static routed-netlist review: 16 DSP low-product mappings and 1 constant-LUT output driving 24 ERAM byteaddr sinks; NOT gate simulation')
