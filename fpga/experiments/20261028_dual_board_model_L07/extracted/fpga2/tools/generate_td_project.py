"""Build native .al from the inspected TD schema, no A-project changes."""
from pathlib import Path
import hashlib,json,re
ROOT=Path(__file__).resolve().parents[1]
ref=Path(r'C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1-main\fpga\xt_vision\td_project\camera_to_dsi_display.al')
dest=ROOT/'fpga/xt_vision/td_project/camera_to_dsi_display.al'
original=ref.read_text(encoding='utf-8')
prefix,tail=original.split('<Source_Files>',1)
_,suffix=tail.split('</Source_Files>',1)
prefix=re.sub(r'Path="[^"]+"','Path="'+dest.parent.as_posix()+'"',prefix,count=1)
lines=['<Source_Files>']
groups={'Verilog':['../../../third_party/picorv32/picorv32.v','../../rtl/bf_uart.v','../../rtl/bf_cache.v','../../rtl/bf_ddr_bridge.v','../../rtl/bf_requant_pipe.v','../../rtl/bf_accel_mem.v','../../rtl/bf_line_arbiter.v','../../rtl/bf_cnn_accel.v','../../rtl/bface_soc.v','../user_source/hdl_source/design_top_wrapper.v'],
        'ADC_FILE':['../user_source/constraints_source/pin.adc'],
        'SDC_FILE':['camera_to_dsi_display.sdc'],
        'IP_FILE':['../user_source/hdl_source/ph1p35_ddr/ddr2/ddr2.xml','../user_source/ip_source/PLL/PLL.xml']}
order=0
for group,files in groups.items():
    lines.append('        <'+group+'>')
    for n,name in enumerate(files):
        order+=1
        if not (dest.parent/name).resolve().is_file():raise FileNotFoundError(name)
        lines.append('            <File Path="'+name+'"><FileInfo>')
        for key,value in [('UsedInSyn','true'),('UsedInP&R','true'),('BelongTo','constraint_1' if group in ('ADC_FILE','SDC_FILE') else 'design_1'),('CompileOrder',str(order))]:
            lines.append('                <Attr Name="'+key+'" Val="'+value+'"/>')
        lines.append('            </FileInfo></File>')
    lines.append('        </'+group+'>')
# Native TD dialect has unescaped '&' and :: tags; it is not strict XML.
lines.append('    </Source_Files>')
dest.write_text(prefix+'\n'.join(lines)+suffix,encoding='utf-8')
cpu=ROOT/'third_party/picorv32';records=[]
for name in ['picorv32.v','COPYING']:
    records.append({'file':name,'sha256':hashlib.sha256((cpu/name).read_bytes()).hexdigest()})
(cpu/'UPSTREAM.json').write_text(json.dumps({'repository':'https://github.com/YosysHQ/picorv32','commit':'ef203c2b0a3fb793280f5114941416c425c5b461','license':'ISC','files':records},indent=2)+'\n')
ddr=ROOT/'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr'
(ROOT/'evidence/reference_sources.json').write_text(json.dumps({'reference_project':str(ref),'reference_sha256':hashlib.sha256(ref.read_bytes()).hexdigest(),
 'ddr_source':'READ-ONLY COPY from A reference; original not modified; Anlogic All Rights Reserved',
 'ddr_files':{p.relative_to(ddr).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(ddr.rglob('*')) if p.is_file()}},indent=2)+'\n')
pll=ROOT/'fpga/xt_vision/user_source/ip_source/PLL'
(ROOT/'evidence/pll_reference.json').write_text(json.dumps({'reference_directory':str(ref.parents[1]/'user_source/ip_source/PLL'),
 'use':'unchanged vendor-generated 50->100MHz C0 for DDR ref_clk; other outputs unused',
 'files':{p.relative_to(pll).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(pll.rglob('*')) if p.is_file()}},indent=2)+'\n')
print(dest)
