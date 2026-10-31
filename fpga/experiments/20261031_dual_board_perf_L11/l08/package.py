"""Package only the qualified L08 reference-path test candidate; never program a board."""
from pathlib import Path
import hashlib, json, shutil, subprocess, sys
from datetime import datetime, timezone
ROOT=Path(__file__).resolve().parents[1]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
subprocess.run([sys.executable,str(ROOT/'l08/qualify.py')],check=True)
q=json.loads((ROOT/'qualification/L08_summary.json').read_text(encoding='utf-8'))
assert q['qualified_for_test_bit_delivery'] and not q['board_verified']
out=ROOT/'deliveries/L08_candidate_20261029'
if out.exists():raise SystemExit('Delivery already exists; verify its manifest instead of overwriting it.')
files={
 'bits/AI_L08.bit':'builds/ai_L08_ai_r1/phy_1/camera_to_dsi_display.bit',
 'bits/VIDEO_L08.bit':'video/builds/video_L08_video_r3/phy_1/camera_to_dsi_display.bit',
 'bits/VIDEO_L08_compress.bit':'video/builds/video_L08_video_r3/phy_1/camera_to_dsi_display_compress.bit',
 'README_L08.md':'README_L08.md',
 'docs/L08_performance.md':'docs/L08_performance.md',
 'docs/L08_build_and_validation.md':'docs/L08_build_and_validation.md',
 'docs/L08_program_and_rollback.md':'docs/L08_program_and_rollback.md',
 'docs/L08_board_acceptance.md':'docs/L08_board_acceptance.md',
 'qualification/L08_summary.json':'qualification/L08_summary.json',
 'evidence/AI_sta.json':'builds/ai_L08_ai_r1/sta_signoff.json',
 'evidence/VIDEO_audit.json':'video/builds/video_L08_video_r3/candidate_audit.json',
 'evidence/build_review.json':'tests/l08/build_review.json',
 'evidence/numerical.json':'tests/l08/numerical.json',
 'evidence/host_performance.json':'tests/l08/host_performance.json',
 'evidence/rtl_reference_profile.json':'tests/l08/rtl_reference_profile.json',
 'evidence/protocol_display.json':'video/tests/results/protocol_v4/summary.json',
 'evidence/video_apps.json':'video/integration/results/apps_L08_r3/summary.json',
 'evidence/video_extensions.json':'video/tests/results/summary.json',
 'evidence/CPU_GPIO_CNN.json':'tests/production_joint_L08_reference_r2/summary.json',
 'evidence/CNN_timeout.json':'tests/production_joint_L08_timeout_r1/summary.json',
 'evidence/SPI_boot.json':'tests/flash_boot_L08_reference_r2/summary.json',
 'evidence/fused_NOT_QUALIFIED.json':'tests/l08/fused_target_build.json',
 'host/performance.py':'host/performance.py',
 'host/model_flash.py':'host/model_flash.py',
 'host/result_protocol.py':'host/result_protocol.py',
}
# Resolve every source before creating any output. Model bundles and writers are
# not deployment payloads; model_flash.py is the existing UART transport module
# imported by performance.py. Only performance.py should be invoked here.
for source in files.values():assert (ROOT/source).is_file(),source
out.mkdir(parents=True)
manifest={}
for target,source in files.items():
 p=out/target;p.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(ROOT/source,p)
 manifest[target]={'sha256':sha(p),'bytes':p.stat().st_size,'source':source}
d={'schema':1,'candidate':'L08_REFERENCE_TEST_ONLY','created_utc':datetime.now(timezone.utc).isoformat(),
   'model_sha256':q['model_sha256'],'model_included':False,'model_flash_rewrite_required':False,
   'selected_compute_path':'reference','board_verified':False,'programmed':False,
   'physical_median_P95':'NOT_RUN','fused_optimization':'NOT_QUALIFIED',
   'qualification_sha256':sha(ROOT/'qualification/L08_summary.json'),
   'packager_sha256':sha(Path(__file__)),'files':manifest}
(out/'manifest.json').write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
print('TEST CANDIDATE PACKAGED:',out)
