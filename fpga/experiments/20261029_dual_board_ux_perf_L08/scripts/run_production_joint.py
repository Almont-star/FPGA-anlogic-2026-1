"""Actual L06 production RV32 main + GPIO + hardware CNN; behavioral DDR, absent flash boot."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,sys,time,importlib.util,zlib
import numpy as np
R=Path(__file__).resolve().parents[1];AI=R/'extracted/fpga2';RTL=AI/'fpga/rtl';VT=Path('C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261025_dual_board_full_L06/extracted/fpga2/build/validation_tools/verilator_5_040/ucrt64');VH=VT/'share/verilator/include';ZIG=Path('C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--tag',required=True);ap.add_argument('--case',default='registered_ai_test_center');ap.add_argument('--timeout',type=int,default=7200);ap.add_argument('--resume',action='store_true');ap.add_argument('--timeout-test',action='store_true');a=ap.parse_args()
 out=R/'tests'/('production_joint_'+a.tag);old_manifest=json.loads((out/'input_manifest.json').read_text()) if a.resume else None;out.mkdir(exist_ok=a.resume)
 fw=R/'ai_model/build/firmware.hex';meta=json.loads(fw.with_name('build.json').read_text());assert meta['firmware_hex_sha256']==sha(fw)
 for n,h in meta['sources'].items():assert sha(AI/'firmware'/n)==h,'stale firmware '+n
 frozen=out/'firmware.hex';frozen.write_bytes(fw.read_bytes());(out/'firmware_build.json').write_bytes(fw.with_name('build.json').read_bytes())
 top=out/'l06_joint_top.v';top.write_text((R/'tests/hardware/l06_joint_top.template.v').read_text(encoding='utf-8-sig').replace('FIRMWARE_PATH',frozen.as_posix()))
 rgb=np.load(R/'ai_model'/('wire_'+a.case+'.npy')).astype(np.uint8).tobytes();(out/'frame.rgb').write_bytes(rgb)
 case=next(x for x in json.loads((R/'tests/ai_model_wire.json').read_text())['cases'] if x['name']==a.case);w=case['words']
 spec=importlib.util.spec_from_file_location('result_protocol',R/'host/result_protocol.py');p=importlib.util.module_from_spec(spec);sys.modules[spec.name]=p;spec.loader.exec_module(p)
 s={1:1,2:2,3:3,4:6,5:0}[w[1]];box=[0]*4
 if s in [1,2]:
  trunc=lambda x:int(x/3);x0=max(0,min(1280,trunc(w[5]*10)));y0=max(0,min(720,trunc((w[6]-84)*10)));x1=max(0,min(1280,trunc(w[7]*10+2)));y1=max(0,min(720,trunc((w[8]-84)*10+2)));box=[x0,y0,x1-x0,y1-y0]
 signed=lambda x:x if x<0x80000000 else x-0x100000000
 expected=p.Result(s,w[3] if s==1 else 0,int(s==2 or (s==1 and w[3]!=1)),0x12345678,*box,min(w[4],32767),max(-32768,min(32767,signed(w[19]))),min(w[20],65534),0,zlib.crc32(rgb)).encode();(out/'expected.packet').write_bytes(expected)
 sources=[top,*[RTL/n for n in ['bface_soc.v','bf_uart.v','bf_cache.v','bf_line_arbiter.v','bf_cnn_accel.v','bf_requant_pipe.v','bf_accel_mem.v','l06_link.v','l06_gpio_byte_rx.v','image_frame_rx.v','l06_spi.v']],AI/'third_party/picorv32/picorv32.v']
 cpp=R/'tests/hardware'/('l06_production_timeout.cpp' if a.timeout_test else 'l06_production_joint.cpp');inputs=[*sources,cpp,frozen,R/'ai_model/model.bfb',R/'ai_model'/('wire_'+a.case+'.npy'),R/'tests/ai_model_wire.json',R/'host/result_protocol.py']
 hashes={str(x.relative_to(R)):sha(x) for x in inputs};assert old_manifest is None or old_manifest['sources']==hashes,'resume input mismatch';(out/'input_manifest.json').write_text(json.dumps({'sources':hashes,'production_firmware':meta,'case':a.case},indent=2))
 env=dict(os.environ,VERILATOR_ROOT=str(VT/'share/verilator'));env['PATH']=str(VT/'bin')+';C:/Windows/System32;C:/Windows';commands=[]
 def run(cmd,log,timeout=2400):
  commands.append(list(map(str,cmd)));print('RUN',log,flush=True)
  with (out/log).open('w') as f:q=subprocess.run(commands[-1],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
  q.check_returncode()
 obj=out/'obj';run([VT/'bin/verilator_bin.exe','--cc','--top-module','l06_joint_top','--Mdir',obj,'-Wno-fatal',*sources],'generate.log')
 exe=out/'simulation.exe';run([ZIG,'c++','-O2','-std=c++17','-DVL_NO_SYSTEMC','-DVERILATOR','-I'+str(obj),'-I'+str(VH),'-I'+str(VH/'vltstd'),*sorted(obj.glob('*.cpp')),VH/'verilated.cpp',VH/'verilated_threads.cpp',cpp,'-o',exe],'compile.log')
 start=time.monotonic();run([exe,R/'ai_model/model.bfb',out/'frame.rgb',out/'expected.packet',out/'result.json'],'run.log',a.timeout)
 assert hashes=={str(x.relative_to(R)):sha(x) for x in inputs},'source drift'
 result=json.loads((out/'result.json').read_text());assert result['passed'];result.update(source_sha256=hashes,executable_sha256=sha(exe),commands=commands,wall_seconds=time.monotonic()-start,limitations=['behavioral DDR line memory; physical DDR controller and board not tested','SPI absent-flash failure path; valid model loaded from preloaded DDR via production host COMMIT, not flash success boot','stalled behavioral DDR at first real CNN op; 1.4B real CPU cycles; no forced cycle counter' if a.timeout_test else 'single registered enrollment-overlap image is not accuracy evidence'])
 (out/'summary.json').write_text(json.dumps(result,indent=2));print(out,flush=True)
if __name__=='__main__':main()
