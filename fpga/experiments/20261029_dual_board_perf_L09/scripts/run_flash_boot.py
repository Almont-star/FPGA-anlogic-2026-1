"""Pin-level read-only SPI cold boot of unchanged production firmware; no board access."""
from pathlib import Path
import argparse, datetime, hashlib, json, os, struct, subprocess, time, zlib
ROOT=Path(__file__).resolve().parents[1]
AI=ROOT/"extracted/fpga2"
VT=Path('C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261025_dual_board_full_L06/extracted/fpga2/build/validation_tools/verilator_5_040/ucrt64')
VH=VT/"share/verilator/include"
ZIG=Path("C:/Users/35087/Desktop/FPGA-local-tools/toolchains/zig-windows-x86_64-0.13.0/zig.exe")
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument("--tag",required=True);ap.add_argument("--rtl-dir",required=True,type=Path)
 ap.add_argument("--case",action="append",choices=["valid","bad_header","bad_payload","unknown"])
 ap.add_argument("--timeout",type=int,default=3600)
 a=ap.parse_args();rtl=a.rtl_dir.resolve();obj=rtl/"obj"
 out=ROOT/"tests"/("flash_boot_"+a.tag);out.mkdir(exist_ok=False)
 manifest=json.loads((rtl/"input_manifest.json").read_text())
 assert manifest["production_firmware"]["firmware_hex_sha256"]==sha(ROOT/"ai_model/build/firmware.hex")
 for n,h in manifest["sources"].items():assert sha(ROOT/n)==h,"stale source "+n
 meta=json.loads((ROOT/"ai_model/build/build.json").read_text())
 for n,h in meta["sources"].items():assert sha(AI/"firmware"/n)==h,"stale firmware "+n
 layout=json.loads((ROOT/"config/flash_partition.json").read_text());model=(ROOT/"ai_model/model.bfb").read_bytes()
 header=bytearray(64)
 struct.pack_into("<6I",header,0,layout["header_magic"],layout["format"],len(model),zlib.crc32(model),layout["model_abi"],layout["model_generation"])
 header[24:56]=hashlib.sha256(model).digest();struct.pack_into("<I",header,60,zlib.crc32(header[:60]))
 flash=bytearray(b"\xff"*layout["flash_capacity"]);base=layout["partition_base"];offset=layout["model_offset"]
 flash[base:base+64]=header;flash[base+offset:base+offset+len(model)]=model
 image=out/"simulated_flash.bin";image.write_bytes(flash)
 cpp=ROOT/"tests/hardware/l06_flash_boot.cpp"
 inputs=[cpp,ROOT/"scripts/run_flash_boot.py",ROOT/"config/flash_partition.json",ROOT/"ai_model/model.bfb",rtl/"firmware.hex",rtl/"l06_joint_top.v",*sorted(obj.glob("*.cpp")),*sorted(obj.glob("*.h"))]
 inputs=[x for x in inputs if x.is_file()]
 hashes={x.relative_to(ROOT).as_posix():sha(x) for x in inputs}
 (out/"input_manifest.json").write_text(json.dumps({"sources":hashes,"reused_rtl_manifest_sha256":sha(rtl/"input_manifest.json"),"production_firmware":meta},indent=2))
 env=dict(os.environ,VERILATOR_ROOT=str(VT/"share/verilator"));env["PATH"]=str(VT/"bin")+";C:/Windows/System32;C:/Windows"
 commands=[]
 def run(command,log,timeout):
  commands.append([str(x) for x in command]);print("RUN",log,flush=True)
  with (out/log).open("w") as f: result=subprocess.run(commands[-1],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
  result.check_returncode()
 exe=out/"flash_boot_simulation.exe"
 run([ZIG,"c++","-O2","-std=c++17","-DVL_NO_SYSTEMC","-DVERILATOR","-I"+str(obj),"-I"+str(VH),"-I"+str(VH/"vltstd"),*sorted(obj.glob("*.cpp")),VH/"verilated.cpp",VH/"verilated_threads.cpp",cpp,"-o",exe],"compile.log",2400)
 start=time.monotonic();cases=[]
 for case in a.case or ["valid","bad_header","bad_payload","unknown"]:
  result=out/(case+".json")
  run([exe,image,ROOT/"ai_model/model.bfb",case,result],case+".log",a.timeout)
  report=json.loads(result.read_text());assert report["passed"] is True;cases.append(report)
 assert hashes=={n:sha(ROOT/n) for n in hashes},"source drift during test"
 summary={"passed":True,"scope":"unchanged production RV32 main + mode0 SPI pins + actual cache/DD R line transactions".replace("DD R","DDR"),"cases":cases,"source_sha256":hashes,"firmware_hex_sha256":sha(ROOT/"ai_model/build/firmware.hex"),"model_sha256":sha(ROOT/"ai_model/model.bfb"),"commands":commands,"executable_sha256":sha(exe),"wall_seconds":time.monotonic()-start,"limitations":["Behavioral SPI Flash is not an actual JEDEC/capacity/partition observation.","DDR line memory does not test physical DDR initialization or board timing.","Cold boot runs model validation and RX enable/fail-closed behavior; CNN inference is a separate joint simulation."]}
 (out/"summary.json").write_text(json.dumps(summary,indent=2));print(out,flush=True)
if __name__=="__main__":main()
