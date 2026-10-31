from pathlib import Path
import sys,json,shutil
R=Path.cwd();sys.path.insert(0,str(R/'host'));from performance import decode,summary
p=R/'tests/production_joint_L08_reference_r1/result.json.profile.bin';r=decode(p.read_bytes());(R/'tests/l08/rtl_reference_profile.json').write_text(json.dumps({'scope':'ONE_BEHAVIORAL_DDR_SIMULATION_NOT_PHYSICAL_BENCHMARK','record':r,'single_sample_ms':summary([r])},indent=2)+'\n');print(json.dumps(summary([r]),indent=2))
(R/'tests/l08/fused_target_build.json').write_text(json.dumps({'status':'NOT_QUALIFIED','stage':'RV32 link','reason':'Firmware overlaps reserved 8KiB stack at 32KiB BRAM; linker rejected candidate. Do not relax stack reservation or expand hardware.','numerical_equivalence':'tests/l08/numerical.json','default_path':'reference','physical_benchmark':'NOT_RUN'},indent=2)+'\n')
shutil.copytree(R/'ai_model/build_reference',R/'ai_model/build',dirs_exist_ok=True)
