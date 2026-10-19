from pathlib import Path
import hashlib,json,subprocess
case=Path(__file__).resolve().parent
root=case/'color_tone'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
tests=['tb_style_map_96','tb_xt_video_pipeline_96','tb_vision_app_top','tb_xt_osd_overlay','tb_key_control','tb_switch_control','tb_mode_control','tb_alert_control','tb_design_top_wrapper_controls']
paths=list((root/'fpga/rtl/app').glob('*.v'))+list((root/'fpga/rtl/reference').glob('*.v'))
paths+=[root/'fpga/sim'/f'{t}.v' for t in tests]
paths+=[root/'fpga/sim/run_iverilog.ps1',root/'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v',root/'fpga/xt_vision/user_source/hdl_source/isp/isp_top.v',root/'fpga/xt_vision/user_source/hdl_source/data_96bit_to_128bit.v',Path(__file__)]
manifest={p.relative_to(case).as_posix():sha(p) for p in paths}
script=root/'fpga/sim/run_iverilog.ps1'
out=case/'app_final_r5'
assert not out.exists()
command=f"& '{script}' -IcarusBin 'C:\\iverilog\\bin' -Tests @("+','.join("'"+t+"'" for t in tests)+f") -BuildDirectory '{out}'"
with (case/'app_final_r5.log').open('w',encoding='utf-8') as f:
    subprocess.run(['pwsh','-NoProfile','-Command',command],cwd=case,stdout=f,stderr=subprocess.STDOUT,check=True,timeout=900)
assert all(sha(case/p)==h for p,h in manifest.items())
log=(case/'app_final_r5.log').read_text(encoding='utf-8-sig')
assert f'{len(tests)}/{len(tests)} PASS' in log
record=dict(result='PASS',tests=tests,sources=manifest,files={p.relative_to(case).as_posix():sha(p) for p in out.glob('*.log')},console_sha256=sha(case/'app_final_r5.log'),
            scope='Application RTL and actual wrapper with injected post-tone pixels; physical vendor IP is blackboxed',
            adapted_test='Wrapper HDMI latency oracle changed from historical 1660 to two-register edge delta 1 for P4/P5 direct display path; original application/key/alarm assertions retained')
(case/'app_result.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
print(json.dumps({'result':'PASS','tests':tests},indent=2))
