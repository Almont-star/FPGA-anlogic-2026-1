"""Seal an offline-qualified SRAM test candidate; never programs a board."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import shutil

ROOT = Path(__file__).resolve().parents[1]


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def main():
    qualification = json.loads((ROOT/'qualification/summary.json').read_text())
    assert qualification['offline_passed'] and all(qualification['checks'].values())
    assert all(sha(ROOT/n)==h for n,h in qualification['evidence_sha256'].items())
    out=ROOT/'deliveries/L11_sram_test_candidate_20261031_r1'
    out.mkdir(parents=True,exist_ok=False)

    def copy(source,name):
        source=Path(source);target=out/name;target.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(source,target);assert sha(source)==sha(target)

    sta=qualification['timing']
    copy(sta['bit'],'bits/AI_L11.bit')
    rollback=ROOT.parent/'20261029_dual_board_perf_L09/deliveries/L09_sram_test_candidate_20261029_r1/bits/AI_L09.bit'
    assert sha(rollback)=='d12c00ca866a50ad7218829870973848f3109370790f863fb09772a8eb97f728'
    copy(rollback,'rollback/AI_L09.bit')
    for name in ('performance.py','network_performance.py','model_flash.py'):
        copy(ROOT/'host'/name,'host/'+name)
    copy(ROOT/'config/flash_partition.json','config/flash_partition.json')
    for name in ('README_L11.md','PROTOCOL_L11.md','SOURCE_BASELINE.json'):
        copy(ROOT/name,'docs/'+name)
    selected=('qualification/summary.json','ai_model/build/build.json','ai_model/build/stack_audit.json',
              'tests/l09/math.json','tests/l09/numerical.json','tests/l11/quality.json',
              'tests/l11/network_host.json','tests/l11/system_regressions.json',
              'tests/l11/build_review.json','tests/l11/simulation_comparison.json',
              'tests/l11/L11_system_r1/joint_profile.json',
              'tests/l11/L11_system_r1/input_manifest.json',
              'tests/l11/L11_system_r1/w/update/evidence/identity_validation.json',
              'tests/l11/L11_system_r1/w/tests/ai_model_wire.json',
              'tests/l11/L11_system_r1/w/tests/production_joint_L11_rows_r1/summary.json',
              'tests/l11/L11_system_r1/w/tests/production_joint_L11_timeout_r1/summary.json',
              'tests/l11/L11_system_r1/w/tests/flash_boot_L11_rows_r1/summary.json',
              'builds/ai_L11_rows_r1/input_manifest.json','builds/ai_L11_rows_r1/sta_signoff.json',
              'builds/ai_L11_rows_r1/physical_cdc/summary.json','builds/ai_L11_rows_r1/physical_cdc/pairs.json')
    for name in selected:copy(ROOT/name,'evidence/'+name)
    for path in (ROOT/'builds/ai_L11_rows_r1/physical_cdc').glob('*.rpt'):
        copy(path,'evidence/cdc/'+path.name)
    network=ROOT/'tests/l11/L11_system_r1/w/tests/production_joint_L11_rows_r1/result.json.network.bin'
    copy(network,'evidence/joint_network.bin')
    for folder in ('extracted/fpga2/firmware','l11'):
        for p in (ROOT/folder).iterdir():
            if p.is_file():copy(p,'source/'+folder+'/'+p.name)
    readme='''# L11 AI 板 SRAM 测试候选

仅下载 `bits/AI_L11.bit` 到 AI 板，BitWriter 使用 PROGRAM_SRAM、5 MHz。视频板继续运行已确认的 L10B，不将 AI bit 下载到视频板。不使用 PROGRAM_FLASH/ERASE_FLASH，不重写模型 Flash，不自动固化配置。

模型、模板、阈值、量化语义、输入尺寸及板间协议保持原样。本版只增加维护串口 0x0C 网络计时、灰度行复用和检测未舍入水平行复用，CPU 算子描述符的内容/顺序不变。

离线资格已通过：312 检测输入、12 完整流程、6 诊断流程、质量检查 143 图/12582 组、身份 20×97 层及负例、260 裁剪、真实 CPU/GPIO/CNN/缓存、重复/CRC 冲突/复位、真实超时、SPI 四种启动与无写入、重新综合布局布线及 STA、13 组真实 Q/捕获引脚慢快角检查。保留厂商警告、时序覆盖及完整 CDC/MTBF 的既有限制。

编译使用 32 KiB BRAM、原 8 KiB 栈预留，完整栈上界 6960 字节。固件/静态数据距保留栈边界仅 12 字节，不可不经重新链接和审计直接增加功能。

同一固定输入单次行为 DDR 仿真为 L09 6.285 秒、L11 5.291 秒；这不是实板速度或准确率。封存时实际下载、板上速度、固定场景 A/B/A、视频 UPD 和长时间运行尚未登记。后续实板记录放在工作目录 field_reports，不回写本封存包。

## 查询

保持整个目录结构，在本目录运行，COM 号使用实际 AI 板维护串口：

```powershell
python -B host/network_performance.py query --port COM14
python -B host/performance.py query --port COM14
```

第一条为 0x0C，原子返回网络分段与同帧 LPF1；第二条为不变的 0x0B。UART 921600、8N1。新查询不启动推理、不写 Flash。

## 回退

保留两板供电，将 `rollback/AI_L09.bit` 以 PROGRAM_SRAM 下载到 AI 板。视频板仍使用 L10B。模型无需重传；断电后两板 SRAM 配置均需重新加载。此前陌生人误接受反馈未在本轮处理，不将软件等价优化表述为准确率修复。

文件完整性见 MANIFEST.sha256.json；候选来源与资格见 evidence/qualification/summary.json。记录中的 model_flash_written、hardware_programmed=false 指封存时，不代替之后的实际下载及实板验收记录。
'''
    (out/'README.md').write_text(readme,encoding='utf-8')
    files={p.relative_to(out).as_posix():{'bytes':p.stat().st_size,'sha256':sha(p)} for p in sorted(out.rglob('*')) if p.is_file()}
    manifest={'sealed_utc':datetime.now(timezone.utc).isoformat(),'type':'SRAM_TEST_CANDIDATE_NOT_FINAL_RELEASE',
              'offline_passed':True,'physical_acceptance_at_seal':'NOT_RUN','files':files}
    (out/'MANIFEST.sha256.json').write_text(json.dumps(manifest,indent=2)+'\n')
    assert all(sha(out/n)==v['sha256'] for n,v in files.items())
    print(json.dumps({'delivery':str(out),'files':len(files),'AI_L11_sha256':sha(out/'bits/AI_L11.bit')},indent=2))


if __name__=='__main__':main()
