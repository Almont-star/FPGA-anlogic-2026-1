"""Exact routed Q/capture-pin audit for the unchanged L11 CDC pairs."""

from pathlib import Path

import re, json, hashlib, argparse

def net_name(value):
    value = value.strip().lstrip('\\')
    return re.sub(r'\s+', '', value)

def cells_from_verilog(path):
    text = Path(path).read_text()
    cells, outputs = {}, {}
    pattern = r'\b(PH1P_PHY_[LM]SLICE)\s*#\((.*?)\)\s*(\\\S+)\s*\((.*?)\)\s*;'
    for match in re.finditer(pattern, text, re.S):
        kind, parameters, cell, ports = match.groups()
        cell = cell.lstrip('\\')
        params = dict(re.findall(r'^\s*\.([A-Z0-9_]+)\(([^\n]*)\),?\s*$', parameters, re.M))
        params = {k: v.strip('"') for k, v in params.items()}
        conn = {k: net_name(v) for k, v in re.findall(r'\.([a-z0-9_]+)\(([^()]*)\)', ports)}
        cells[cell] = {'kind': kind, 'parameters': params, 'ports': conn}
        for slot in ('a', 'b'):
            port = 'oq' + slot
            if params.get('OQ' + slot.upper() + 'MUX') == 'Q' + slot.upper() and port in conn:
                net = conn[port]
                if net in outputs:
                    raise ValueError('Multiple registered drivers: ' + net)
                outputs[net] = (cell, port)
    assert len(cells) > 5000 and len(outputs) > 10000, 'Incomplete physical netlist'
    return cells, outputs

def lut_inputs(cell, which):
    p = cell['parameters']
    assert p.get('LUTMODE', 'DLUT5') == 'DLUT5', 'Unsupported LUT6 data endpoint'
    value = p.get('INIT_LUT5' + which, "32'h00000000")
    m = re.fullmatch(r"32'([bh])([0-9a-fA-F_]+)", value)
    assert m, ('Nonconstant LUT table', value)
    table = int(m[2].replace('_', ''), 2 if m[1] == 'b' else 16)
    if which == 'A':
        s0, s1 = p.get('LUT5A_SD0', 'IC'), p.get('LUT5A_SD1', 'IE')
        assert s0 in ('IC', 'IMA') and s1 in ('IE', 'IMF'), ('Unsupported A LUT selector', s0, s1)
        pins = ('ia', 'ib', s0.lower(), 'id', s1.lower())
    else:
        s2 = p.get('LUT5B_SD2', 'ID')
        assert s2 in ('ID', 'IMB'), ('Unsupported B LUT selector', s2)
        pins = ('ia', 'ib', 'ic', s2.lower(), 'ie')
    return {pins[i] for i in range(5)
            if any(((table >> n) ^ (table >> (n ^ (1 << i)))) & 1 for n in range(32))}

def endpoint_outputs(cell, pin):
    """Resolve a physical capture pin by actual slot and configured LUT support."""
    p, conn = cell['parameters'], cell['ports']
    result = set()
    assert pin in conn, ('Endpoint absent from routed cell ports', pin)
    for slot in ('a', 'b'):
        q = 'oq' + slot
        if p.get('OQ' + slot.upper() + 'MUX') != 'Q' + slot.upper() or q not in conn:
            continue
        if pin == 'ce' + slot:
            assert p.get('CE' + slot.upper() + 'MUX', '0') in ('SIG', 'INV')
            result.add(q)
            continue
        if pin in ('ssr', 'asr'):
            mux = 'SSRMUX' if pin == 'ssr' else 'ASRMUX'
            if p.get(mux, '1') in ('SIG', 'INV'):
                result.add(q)
            continue
        sd = p.get('REG' + slot.upper() + '_SD', 'OFA' if slot == 'a' else 'SUM')
        if sd in ('IMA', 'IMB'):
            used = {sd.lower()}
        elif sd == 'LUT5A':
            used = lut_inputs(cell, 'A')
        elif sd == 'LUT6' and p.get('LUTMODE', 'DLUT5') == 'DLUT5':
            used = lut_inputs(cell, 'B')
        else:
            raise ValueError(('Unsupported sequential data mux', sd))
        if pin in used:
            result.add(q)
    assert result, ('No active FF consumes endpoint', pin)
    return result


def target_inputs(cell, q):
    """Check only the requested FF slot; the other slot can hold unrelated logic."""
    assert q in ('oqa','oqb')
    slot=q[-1].upper();p=cell['parameters']
    assert p['OQ'+slot+'MUX']=='Q'+slot
    assert p.get('LATCHMODE','DFF')=='DFF'
    source=p['REG'+slot+'_SD']
    if source in ('IMA','IMB'):return {source.lower()}
    if source=='LUT5A':return lut_inputs(cell,'A')
    if source=='LUT6' and p.get('LUTMODE','DLUT5')=='DLUT5':return lut_inputs(cell,'B')
    raise ValueError(('Unsupported requested capture mux',source,p.get('LUTMODE')))


def prepare(root):
    root=Path(root).resolve();out=root/'builds/ai_L11_rows_r1/physical_cdc'
    cells,outputs=cells_from_verilog(out/'routed_identity.v')
    pairs={'REQ':('bridge/req_sync1','bridge/req_sync2'),
           'ACK':('bridge/ack_sync1','bridge/ack_sync2'),
           'HOST_UART':('soc/uart/rx1','soc/uart/rx2'),
           'CALIB':('calib_pipe[0]','calib_pipe[1]'),
           'GPIO_REQ':('link/byte_rx/req_meta','link/byte_rx/req_sync')}
    pairs.update({f'GPIO_DATA{i}':(f'link/byte_rx/data_meta[{i}]',f'link/byte_rx/data_sync[{i}]') for i in range(8)})
    results={}
    for label,(src,dst) in pairs.items():
        sc,sq=outputs[src];dc,dq=outputs[dst]
        pins=[pin for pin in target_inputs(cells[dc],dq) if cells[dc]['ports'].get(pin)==src]
        assert len(pins)==1,(label,pins)
        results[label]={'source':src,'target':dst,'source_Q':sc+'.'+sq,
                        'target_Q':dc+'.'+dq,'target_D':dc+'.'+pins[0]}
    (out/'pairs.json').write_text(json.dumps(results,indent=2)+'\n')
    db=out.parent/'phy_1/camera_to_dsi_display_pr.db'
    lines=['import_device ph1_35p.db -package PH1P35MDG324 -speed 3','import_db {'+db.as_posix()+'}']
    for corner in ('slow','fast'):
        lines.append('update_timing -mode final -check_corner '+corner)
        for label,pair in results.items():
            report=(out/(corner+'_'+label+'.rpt')).as_posix()
            lines.append('report_timing_path -file {'+report+'} -from [get_pins {'+pair['source_Q']+'}] -to [get_pins {'+pair['target_D']+'}] -ep_num 1 -path_num 1')
    lines+=['puts L11_EXACT_CDC_PATHS_DONE','exit 0']
    (out/'paths.tcl').write_text('\n'.join(lines)+'\n')
    print(json.dumps(results,indent=2))


def check(root):
    root=Path(root).resolve();out=root/'builds/ai_L11_rows_r1/physical_cdc'
    pairs=json.loads((out/'pairs.json').read_text());cells,outputs=cells_from_verilog(out/'routed_identity.v')
    evidence={};records=[]
    for label,pair in pairs.items():
        sc,sq=outputs[pair['source']];dc,dq=outputs[pair['target']]
        assert pair['source_Q']==sc+'.'+sq and pair['target_Q']==dc+'.'+dq
        assert cells[sc]['parameters']['OQ'+sq[-1].upper()+'MUX']=='Q'+sq[-1].upper()
        assert cells[sc]['parameters'].get('LATCHMODE')=='DFF'
        assert cells[dc]['parameters'].get('LATCHMODE')=='DFF'
        capture=pair['target_D'].rsplit('.',1)[1]
        assert capture in target_inputs(cells[dc],dq)
        assert cells[dc]['ports'][capture]==pair['source']
        expected_clock='u_ddr/usr_clk' if label=='REQ' else 'sys_clk_50m'
        for corner in ('slow','fast'):
            path=out/(corner+'_'+label+'.rpt');text=path.read_text()
            evidence[str(path)]=hashlib.sha256(path.read_bytes()).hexdigest()
            assert re.search(r'^From Clock\s*:\s*'+re.escape(expected_clock)+r'\s*$',text,re.M)
            assert re.search(r'^To Clock\s*:\s*'+re.escape(expected_clock)+r'\s*$',text,re.M)
            blocks=[b for b in re.split(r'(?m)(?=^Slack\s*:)',text) if 'Check Type' in b]
            assert len(blocks)==2,(label,corner,'missing setup/hold',len(blocks))
            types=set()
            for block in blocks:
                slack=float(re.search(r'^Slack\s*:\s*([\d.-]+)ns',block,re.M)[1])
                endpoint=re.search(r'^End Point\s*:\s*(\S+)',block,re.M)[1]
                source=re.search(r'^clk2q[^\n]*pin:\s*(\S+)',block,re.M)[1]
                process=re.search(r'^Process\s*:\s*(\S+)',block,re.M)[1]
                kind=re.search(r'^Check Type\s*:\s*(\S+)',block,re.M)[1]
                assert source==pair['source_Q'] and endpoint==pair['target_D'],(label,source,endpoint)
                assert process.startswith(corner+'_') and slack>=0
                types.add(kind);records.append({'pair':label,'corner':corner,'type':kind,'slack_ns':slack,'source_Q':source,'target_D':endpoint})
            assert types=={'setup','hold'}
    before=json.loads((out/'before.json').read_text())
    unchanged=all(hashlib.sha256(Path(p).read_bytes()).hexdigest()==h for p,h in before.items())
    assert unchanged
    for name in ('routed_identity.v','pairs.json','paths.tcl','paths_console.log','effective.sdc','clocks.rpt'):
        evidence[str(out/name)]=hashlib.sha256((out/name).read_bytes()).hexdigest()
    result={'passed':True,'pairs':len(pairs),'corners':['slow','fast'],'checked_setup_hold_paths':len(records),
            'worst_slack_ns':min(r['slack_ns'] for r in records),'implementation_unchanged':unchanged,
            'full_physical_CDC_MTBF_signoff':False,'records':records,'evidence_sha256':evidence,
            'scope':'13 selected first-to-second synchronizer pairs, exact routed Q and configured capture slot; original constraints retained'}
    (out/'summary.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ('records','evidence_sha256')},indent=2))


if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('action',choices=('prepare','check'));p.add_argument('root',type=Path);a=p.parse_args()
    (prepare if a.action=='prepare' else check)(a.root)
