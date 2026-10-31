"""Static routed connectivity / targeted timing review, NOT primitive simulation."""
from pathlib import Path
import hashlib,json,re
from make_r16_release import ROOT,OUT,BUILD
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    net=ROOT/'build/validation_r16_gate_inspection_v3/routed.v';s=net.read_text()
    dsps=[]
    for block in re.findall(r'PH1P_PHY_DSPSIOU_V2\s*#\([\s\S]*?;',s):
        name=re.search(r'\)\s*\\([^\s]+)\s*\(',block)[1]
        if not re.fullmatch(r'soc/accel/mult\d+_syn_57',name):continue
        assert '.MULT_MODE("DUAL_9X9")' in block
        p=re.search(r'\.p\((.*?)\)\);',block,re.S)[1];assert '[15:0]' in p
        dsps.append(dict(instance=name,p_connection=p,note='INT8 product consumes low16 only; y[17:16] not used'))
    assert len(dsps)==16
    constants=[]
    for block in re.findall(r'PH1P_PHY_LSLICE\s*#\([\s\S]*?;',s):
        if '.INIT_LUT5B(32\'b11111111111111111111111111111111)' not in block:continue
        m=re.search(r'\.ofb\(([^)]+)\)',block)
        if not m:continue
        sinks=len(re.findall(r'\.byteaddr\('+re.escape(m[1])+r'\)',s))
        if sinks:constants.append(dict(net=m[1],eram_byteaddr_sinks=sinks,constant=1))
    assert any(x['eram_byteaddr_sinks']==24 for x in constants)
    payload=[]
    for name,bound in [('held_wr',7.5),('held_data',7.5),('return',20.0)]:
        p=OUT/(name+'_payload_v2.timing');t=p.read_text()
        assert 'Type           :     SMD' in t and 'set_max_delay -datapath_only '+f'{bound:.3f}' in t
        assert all(int(x)==0 for x in re.findall(r'(\d+) Viol Endpoints',t))
        payload.append(dict(path=p.relative_to(ROOT).as_posix(),sha256=sha(p),bound_ns=bound,
            setup_slacks_ns=[float(x) for x in re.findall(r'Slack\s+:\s*([\d.-]+)ns',t)]))
    # Confirm the historical failing v2 endpoint really is a bridge payload FF
    # packed into a CPU-named physical slice, not an actual CPU clock migration.
    old=ROOT/'build/validation_r16_gate_inspection_v2/routed.v';o=old.read_text()
    pos=o.index('\\soc/cpu/reg_out_b1[28]_syn_34 ');a=o.rfind('PH1P_PHY_LSLICE',0,pos);e=o.index(');',pos)
    block=o[a:e+2];assert '.oqa(\\bridge/dwdata [106])' in block and '.oqb(\\bridge/dwdata [40])' in block
    report=dict(passed=True,scope='STATIC_ROUTED_CONNECTIVITY_AND_TARGETED_STA_NOT_VENDOR_PRIMITIVE_SDF_OR_BOARD',
        netlist=str(net),netlist_sha256=sha(net),mac_dsps=dsps,constant_outputs=constants,payload_timing=payload,
        historical_v2_packing=dict(netlist=str(old),sha256=sha(old),physical_instance='soc/cpu/reg_out_b1[28]_syn_34',
            actual_ff_outputs=['bridge/dwdata[106]','bridge/dwdata[40]'],old_wns_ns=-.294,
            resolution='Source-only 7.5/20ns stable-payload constraints; no clock cut, period change or budget increase'),
        residuals=['STA 98.52% partial; dummy output classes and ignored exception summary retained',
            'Vendor PHY/primitive internals not behaviorally/postroute-SDF simulated',
            'Pre-update diagnostic payload queries failed; the _v2 timing reports are after update_timing and contain real targeted paths'])
    (OUT/'routed_review.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8');print('ROUTED_STATIC_REVIEW_PASS')
if __name__=='__main__':main()
