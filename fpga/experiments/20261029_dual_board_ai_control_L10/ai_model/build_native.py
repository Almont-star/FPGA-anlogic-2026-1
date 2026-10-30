"""Build offline CPU integer oracle only; never linked into board firmware."""
from pathlib import Path
import argparse,hashlib,json,subprocess
ROOT=Path(__file__).resolve().parents[1];FW=ROOT/'extracted/fpga2/firmware'
def main():
 p=argparse.ArgumentParser();p.add_argument('--gcc',default='gcc');p.add_argument('--fused-preprocess',action='store_true');a=p.parse_args()
 sources=[FW/'l08_profile.c',FW/'l08_preprocess.c',FW/'kernels.c',FW/'pipeline.c',FW/'l06_image.c',FW/'l06_result.c',ROOT/'ai_model/native_cnn.c',ROOT/'ai_model/native_entry.c']
 command=[a.gcc,'-shared','-O3','-fno-strict-aliasing','-DL06_NATIVE_ORACLE=1','-DL08_FUSED_PREPROCESS='+str(int(a.fused_preprocess)),'-I'+str(FW),*[str(s) for s in sources],'-o',str(ROOT/('ai_model/l08_fused.dll' if a.fused_preprocess else 'ai_model/l06_native.dll'))]
 subprocess.run(command,check=True)
 report={'scope':'OFFLINE_CPU_ORACLE_ONLY_NOT_HARDWARE','compiler':subprocess.check_output([a.gcc,'--version'],text=True).splitlines()[0],'command':command,'sources':{str(s.relative_to(ROOT)):hashlib.sha256(s.read_bytes()).hexdigest() for s in sources},'dll_sha256':hashlib.sha256((ROOT/('ai_model/l08_fused.dll' if a.fused_preprocess else 'ai_model/l06_native.dll')).read_bytes()).hexdigest()}
 (ROOT/('ai_model/native_fused_build.json' if a.fused_preprocess else 'ai_model/native_build.json')).write_text(json.dumps(report,indent=2)+'\n');print(report['scope'])
if __name__=='__main__':main()
