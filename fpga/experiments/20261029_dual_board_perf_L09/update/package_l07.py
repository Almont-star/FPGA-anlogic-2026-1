"""Package only a qualified L07 candidate; no COM, programming, or Git operations."""
from pathlib import Path
import argparse,datetime,hashlib,json,shutil,subprocess,sys,zipfile
if not __debug__:raise SystemExit('Run without -O/-OO')
R=Path(__file__).resolve().parents[1]
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1048576),b''):h.update(b)
 return h.hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument('--ai-tag',default='L07_ai_r3');ap.add_argument('--name',default='L07_full_candidate_20261028');a=ap.parse_args()
 assert Path(a.name).name==a.name and a.name not in ('.','..')
 subprocess.run([sys.executable,str(R/'update/qualify_l07.py'),'--ai-tag',a.ai_tag],check=True)
 q=R/'qualification/L07_summary.json';report=json.loads(q.read_text(encoding='utf8'))
 assert report['qualified_for_test_bit_delivery'] is True and report['board_verified'] is False
 destination=R/'deliveries'/a.name;out=R/'deliveries'/('.staging_'+a.name)
 assert not out.exists() and not destination.exists();out.mkdir(parents=True)
 artifacts=[]
 def copy(p,n,role):
  p=p.resolve();assert p.is_relative_to(R) and p.is_file();target=out/n;target.parent.mkdir(parents=True,exist_ok=True)
  h=sha(p);shutil.copy2(p,target);assert sha(target)==h
  artifacts.append({'file':n,'role':role,'bytes':target.stat().st_size,'sha256':h})
 ai=R/'builds'/('ai_'+a.ai_tag)
 copy(ai/'phy_1/camera_to_dsi_display.bit','bits/AI_L07.bit','NEW_AI_FPGA_CONFIGURATION')
 for old,new in [('VIDEO_L06.bit','VIDEO_L07.bit'),('VIDEO_L06_compress.bit','VIDEO_L07_compress.bit')]:
  copy(R/'rollback/L06/bits'/old,'bits/'+new,'BYTE_IDENTICAL_L06_VIDEO')
 for n in ['model.bfb','model.json']:copy(R/'ai_model'/n,'model/'+n,'NEW_PAIRED_MODEL')
 for n in ['host/model_flash.py','config/flash_partition.json']:
  copy(R/n,n,'MODEL_PROVISIONING')
 copy(R/'update/README_L07.md','先读_L07.md','PRIMARY_RELEASE_GUIDE')
 copy(R/'update/AUTHORITATIVE_MODEL_UPDATE_20261028.md','docs/队友模型更新原说明.md','AUTHORITATIVE_INPUT')
 copy(R/'update/PROTOCOL_L07.md','docs/通信与模型联调_L07.md','CURRENT_PROTOCOL_AND_HANDOFF')
 copy(q,'qualification/L07_summary.json','CURRENT_QUALIFICATION')
 for p in sorted((R/'rollback/L06').rglob('*')):
  if p.is_file():copy(p,'rollback/L06/'+p.relative_to(R/'rollback/L06').as_posix(),'UNCHANGED_ROLLBACK')
 # Explicit full source trees; legacy reports are kept under a named reference folder.
 files={}
 ignored_parts={'__pycache__','.git','obj','validation_tools','work','results','flash_backups','deliveries','builds','evidence','build'}
 ignored_suffix={'.exe','.dll','.vvp','.o','.pyc','.vcd','.fst','.pdb','.lib','.bit','.log','.png','.jpg','.jpeg','.npy','.bin','.hex','.elf','.map'}
 def add(p):
  p=p.resolve();assert p.is_relative_to(R) and p.is_file();files[p.relative_to(R).as_posix()]=sha(p)
 roots=['config','host','scripts','ai_model','update','extracted/fpga2/firmware','extracted/fpga2/fpga','extracted/fpga2/third_party','extracted/fpga2/tests','extracted/fpga2/tools','video/rtl','video/s','video/scripts','video/integration','tests/hardware']
 for name in roots:
  for p in (R/name).rglob('*'):
   rel=p.relative_to(R/name)
   if p.is_file() and not ignored_parts.intersection(rel.parts) and p.suffix.lower() not in ignored_suffix:
    # Old JSON files are history, only fresh qualified evidence is authoritative.
    if p.suffix=='.json' and name in ('ai_model','tests/hardware'):continue
    add(p)
 for p in (R/'tests').glob('*.py'):add(p)
 for p in (R/'tests').glob('*.c'):add(p)
 # Minimal supplied model inputs and detector allow deterministic model regeneration.
 for n in ['incoming/fpga2/deploy/model.bfb','incoming/fpga2/deploy/model.json','incoming/fpga2/firmware/bface.h','incoming/fpga2/firmware/kernels.c','extracted/fpga2/models/deploy/exp7_int8_v1/detector.qnet','ai_model/model.bfb','ai_model/model.json','ai_model/identity.qnet','ai_model/detector.qnet','ai_model/build/firmware.hex','ai_model/build/build.json','ai_model/build/firmware_manifest.json','ai_model/build/firmware.elf','ai_model/build/firmware.map','ai_model/build/firmware.bin','ai_model/build/stack_usage.txt','ai_model/native_build.json','qualification/L07_summary.json']:
  p=R/n
  if p.is_file():add(p)
 for folder,pattern in [('ai_model','wire_*.npy'),('extracted/fpga2/models/deploy/exp7_int8_v1/board_vectors','*'),('update/evidence','*.bin'),('update/evidence','*.rgb')]:
  for p in (R/folder).glob(pattern):
   if p.is_file():add(p)
 for n,h in report['evidence_hashes'].items():
  p=R/n;assert sha(p)==h,'qualified evidence drift '+n;add(p)
 # Include compact simulator evidence, not large cache/executable/transient logs.
 for folder in ['tests/production_joint_L07_r2','tests/production_joint_L07_timeout_r2','tests/flash_boot_L07_r2','update/evidence/raw_joint','tests/root_checks','tests/hardware']:
  for pattern in ['*.json','*.packet','*.rgb','*.hex','*.template.v']:
   for p in (R/folder).glob(pattern):
    if p.is_file() and 'PROGRESS' not in p.name and 'IN_PROGRESS' not in p.name:add(p)
 archive=out/'source_and_evidence.zip'
 with zipfile.ZipFile(archive,'x',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
  for n,h in sorted(files.items()):
   p=R/n;assert sha(p)==h,'source drift '+n;z.write(p,n)
  z.writestr('README.md',(R/'update/README_L07.md').read_text(encoding='utf8'))
  z.writestr('SOURCE_SHA256.json',json.dumps(files,ensure_ascii=False,indent=2))
  z.writestr('HISTORY_NOTICE.md','L07 current pass evidence is qualification/L07_summary.json. L06-named tools/reports are retained for traceability and are not automatically current. No raw Flash backup or board photo is included.\n')
 with zipfile.ZipFile(archive) as z:
  assert z.testzip() is None
  for n,h in files.items():assert hashlib.sha256(z.read(n)).hexdigest()==h,n
 artifacts.append({'file':archive.name,'role':'FULL_SOURCE_AND_EVIDENCE','bytes':archive.stat().st_size,'sha256':sha(archive)})
 manifest={'status':'OFFLINE_COMPLETE_CANDIDATE_PENDING_BOARD_ACCEPTANCE','board_verified':False,'created_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'ai_build':a.ai_tag,'model_abi':5,'video_program_unchanged_from_L06':True,'qualification_sha256':sha(q),'source_files':len(files),'artifacts':artifacts,'limitations':report.get('limitations',[])}
 (out/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf8')
 for n,h in report['evidence_hashes'].items():assert sha(R/n)==h
 for item in artifacts:assert sha(out/item['file'])==item['sha256']
 (out/'SHA256SUMS.txt').write_text(''.join(sha(p)+'  '+p.relative_to(out).as_posix()+'\n' for p in sorted(out.rglob('*')) if p.is_file() and p.name!='SHA256SUMS.txt'),encoding='utf8')
 out.rename(destination)
 # A single transport ZIP for the teammate, with internal full source and paired payloads.
 transport=destination.with_suffix('.zip');assert not transport.exists()
 with zipfile.ZipFile(transport,'x',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
  for p in sorted(destination.rglob('*')):
   if p.is_file():z.write(p,destination.name+'/'+p.relative_to(destination).as_posix())
 with zipfile.ZipFile(transport) as z:assert z.testzip() is None
 transport.with_suffix('.zip.sha256.txt').write_text(sha(transport)+'  '+transport.name+'\n',encoding='utf8')
 print(destination);print(transport);print('SHA256',sha(transport))
if __name__=='__main__':main()
