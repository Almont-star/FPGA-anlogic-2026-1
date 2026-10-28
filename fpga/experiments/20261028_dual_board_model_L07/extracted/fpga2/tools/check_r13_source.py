"""Read-only r13 source/firmware/model checks. NOT a release/TD/board/performance approval."""
from pathlib import Path
import hashlib,json,re,sys
ROOT=Path(__file__).resolve().parents[1]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def check():
 sys.path.insert(0,str(ROOT/'host'));from check_files import check_package
 package=check_package(ROOT/'models/deploy/exp7_int8_v1')
 model=ROOT/'models/deploy/exp7_int8_v1/model.bfb'
 assert sha(model)=='daa8dfb231db895b4de16987f18c0cfaf13d36958d018d0fa360056b289c4837','original model changed'
 bit=ROOT/'build/td/b_board_r12_regfile_r1_20261023/phy_1/camera_to_dsi_display.bit'
 assert sha(bit)=='5e2d6b4ec34a528b9290ef0dcdffe0d725ff334162954ec161cc79989153d585','r12 rollback bit changed'
 fw=ROOT/'build/r13_accelerator';m=json.loads((fw/'firmware_manifest.json').read_text(encoding='utf-8'))
 assert sha(fw/'firmware.hex')==m['hex_sha256'] and sha(fw/'firmware.bin')==m['bin_sha256']
 for p,h in m['sources'].items():assert sha(ROOT/p)==h,('stale firmware',p)
 assert len((fw/'firmware.hex').read_text().split())==8192 and m['stack_reserved_bytes']==8192
 project=ROOT/'fpga/xt_vision/td_project/camera_to_dsi_display.al';s=project.read_text(encoding='utf-8')
 assert '<MODULE>design_top_wrapper</MODULE>' in s and '<Device>PH1P35MDG324</Device>' in s
 for p in re.findall(r'<File Path="([^"]+)"',s):assert (project.parent/p).is_file(),p
 for p in ('bf_cnn_accel.v','bf_accel_mem.v','bf_requant_pipe.v','bf_line_arbiter.v'):assert p in s
 top=(ROOT/'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v').read_text(encoding='utf-8');assert 'build/r13_accelerator/firmware.hex' in top
 assert 'ram_style = "none"' in (ROOT/'third_party/picorv32/picorv32.v').read_text(encoding='utf-8') or 'ram_style="none"' in (ROOT/'third_party/picorv32/picorv32.v').read_text(encoding='utf-8')
 snap=ROOT/'evidence/history/pre_r13_accelerator_20261023'
 for item in json.loads((snap/'manifest.json').read_text(encoding='utf-8')):assert sha(snap/item['path'])==item['sha256'],('snapshot changed',item['path'])
 frozen=ROOT/'build/td/b_board_r12_regfile_r1_20261023'
 frozen_entries=json.loads((frozen/'source_manifest.json').read_text(encoding='utf-8-sig'))
 for entry in frozen_entries:
  fp=Path(entry['Snapshot']);assert (frozen/'inputs').resolve() in fp.resolve().parents
  if fp.name=='design_top_wrapper.v':
   old=snap/'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v'
   normalize=lambda x:re.sub(r'parameter FIRMWARE="[^"]+"','parameter FIRMWARE="FROZEN"',x)
   assert normalize(fp.read_text(encoding='utf-8'))==normalize(old.read_text(encoding='utf-8')),'r12 frozen top modified'
  else:assert sha(fp)==entry['SHA256'].lower(),('r12 frozen input changed',fp)
 current=[]
 for file in sorted((ROOT/'evidence/accel').glob('*/summary.json')):
  d=json.loads(file.read_text(encoding='utf-8'));inputs=d.get('sources',d.get('inputs',{}))
  matching=bool(inputs) and all((ROOT/p).is_file() and sha(ROOT/p)==h for p,h in inputs.items())
  passed=d.get('passed');ok=passed is True or (isinstance(passed,int) and passed==d.get('cases',-1))
  if matching and ok:current.append(str(file.relative_to(ROOT)))
 assert any('integration_' in p for p in current),'no current integration regression'
 assert any('integration_' not in p for p in current),'no current operator regression'
 return dict(status='SOURCE_AND_TEST_INPUT_CHECKS_PASS_NOT_RELEASE',model_sha256=sha(model),r12_bit_sha256=sha(bit),r12_frozen_inputs_verified=len(frozen_entries),snapshot_files_verified=len(json.loads((snap/'manifest.json').read_text(encoding='utf-8'))),matching_test_evidence=current,firmware_bytes=m['bin_bytes'],golden_package_cases=package['golden_cases_checked'],td_run=False,board_accessed=False,seconds_level_verified=False)
if __name__=='__main__':print(json.dumps(check(),ensure_ascii=False,indent=2))
