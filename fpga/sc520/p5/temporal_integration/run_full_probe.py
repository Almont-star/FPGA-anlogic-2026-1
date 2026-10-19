from pathlib import Path
import argparse
import hashlib
import json
import subprocess

here = Path(__file__).resolve().parent
case = here.parent
parser = argparse.ArgumentParser()
parser.add_argument('--engine', choices=['Icarus', 'Questa'], default='Questa')
parser.add_argument('--tag', required=True)
parser.add_argument('--compile-only', action='store_true')
parser.add_argument('--run-existing', action='store_true')
args = parser.parse_args()
out = here / (args.engine + '_' + args.tag)
root = case / 'color_tone'
hdl = root / 'fpga/xt_vision/user_source/hdl_source'
app = root / 'fpga/rtl/app'
ip = root / 'fpga/xt_vision/user_source/ip_source'
fixtures = case / 'test_fixtures'
dem = hdl / 'isp/demosaic_4x_2_0'
q = Path(r'C:\intelFPGA_lite\24.1std\questa_fse\win64')

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def run(command, name):
    with (out / name).open('w', encoding='utf-8') as stream:
        subprocess.run([str(x) for x in command], cwd=out, stdout=stream,
                       stderr=subprocess.STDOUT, timeout=900, check=True)

summary = {'result': 'RUNNING', 'engine': args.engine}
if not args.run_existing:
    out.mkdir(exist_ok=False)
    (out / 'demosaic.v').write_bytes((dem / 'demosaic.v').read_bytes()
                                  .replace(b'/*//input', b'//input')
                                  .replace(b'/*//output', b'//output'))
    sources = [hdl / 'isp/isp_top.v', out / 'demosaic.v',
               *[dem / p for p in ['raw_matrix_3x3_buffer.v', 'mipi_to_raw_converter.v', 'zhenghe.v',
                 'line_buffer_demosaic.v', 'bilinear_interpolation.v',
                 'blk_mem_gen_zhenghe/blk_mem_gen_zhenghe.v', 'blk_mem_gen_zhenghe/RTL/ram_d32970204f32.v',
                 'blk_mem_gen_demosaic/blk_mem_gen_demosaic.v', 'blk_mem_gen_demosaic/RTL/ram_c36c2ca3b3a7.v']],
               hdl / 'isp/data128_96/data128_96.v', hdl / 'awb.v', hdl / 'signal_delay.v',
               hdl / 'data_96bit_to_128bit.v',
               ip / 'blk_mem_gen_awb_delay_signal/blk_mem_gen_awb_delay_signal.v',
               ip / 'blk_mem_gen_awb_delay_signal/ram_f84573da5ab5.v',
               fixtures / 'audit/models/ph1p_logic_eram_behavior.v',
               fixtures / 'audit/models/divider_math_50.v',
               *app.glob('*.v'), *(root / 'fpga/rtl/reference').glob('*.v'), here / 'tb_probe_isp.v']
    manifest = [{'path': str(p), 'sha256': digest(p)} for p in sources]
    (out / 'inputs.json').write_text(json.dumps(manifest, indent=2))
else:
    manifest = json.loads((out / 'inputs.json').read_text())
    sources = [Path(x['path']) for x in manifest]

try:
    assert all(digest(Path(x['path'])) == x['sha256'] for x in manifest), 'Build inputs changed'
    if not args.run_existing:
        if args.engine == 'Icarus':
            run([r'C:\iverilog\bin\iverilog.exe', '-g2012', '-Wall', '-Wno-timescale', '-I', app,
                 '-s', 'tb_probe_isp', '-o', out / 'probe.vvp', *sources], 'compile.log')
        else:
            run([q / 'vlib.exe', 'work'], 'library.log')
            run([q / 'vlog.exe', '-sv', '+incdir+' + str(app), *sources], 'compile.log')
    if args.compile_only:
        summary['result'] = 'COMPILED'
    else:
        if args.engine == 'Icarus':
            run([r'C:\iverilog\bin\vvp.exe', out / 'probe.vvp'], 'run.log')
        else:
            run([q / 'vsim.exe', '-c', 'work.tb_probe_isp', '-do', 'run -all; quit -f'], 'run.log')
        log = (out / 'run.log').read_text(errors='replace')
        assert 'tb_probe_isp PASS' in log
        assert not any(x in log for x in ['FATAL', '** Error', '** Fatal'])
        assert all(digest(Path(x['path'])) == x['sha256'] for x in manifest), 'Inputs changed during run'
        summary.update(result='PASS', temporal_snapshots_checked=True, native_frames=4, repeated_synthetic_RAW_frames=3,
                       repeated_synthetic_RAW_mode=4,
                       repeat_oracle_scope='Fixed unity AWB: repeated native RAW/real ISP frames are bit-identical; auto frames may change during convergence',
                       auto_gain_coverage='One native frame plus short tone-bypass section; delayed SOF atomic gain stability and non-unity gain checked; math/convergence covered separately by frame_awb_tests',
                       repeat_pixels=1280 * 720, posttone_RGB_gold_pixels=1280 * 720,
                       short_sections={'fixed_synthetic': 8, 'fixed_live': 8, 'untone_live': 8, 'filter_bypass_auto':8,'filter_bypass_unity':8},
                       pre_tone_filter_mode_routing_checked=True,awb_boundaries=9,
                       physical_DDR_test=False)
        print(log.strip())
except Exception as error:
    summary.update(result='FAIL', error=str(error))
    raise
finally:
    (out / 'summary.json').write_text(json.dumps(summary, indent=2))
