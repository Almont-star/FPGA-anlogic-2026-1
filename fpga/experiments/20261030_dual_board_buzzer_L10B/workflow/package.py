"""Seal the newly qualified VIDEO candidate; never overwrite prior releases."""
from pathlib import Path
import hashlib
import json
import shutil

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'video/builds/video_L10B_audio_r2'


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def main():
    q = load(ROOT / 'qualification/summary.json')
    assert q['passed'] and all(q['checks'].values())
    assert all(sha(p) == h for p, h in q['evidence_sha256'].items())
    for record in load(BUILD / 'source_manifest.json'):
        assert sha(record['Path']).upper() == record['SHA256'].upper()
    baseline = load(ROOT / 'BASELINE_L10.json')
    assert all(sha(p) == h for p, h in baseline['files'].items())
    release = ROOT / 'deliveries/L10B_audio_candidate_20261030_r1'
    release.mkdir(parents=True, exist_ok=False)

    def copy(source, relative):
        target = release / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        assert sha(source) == sha(target)

    copy(BUILD / 'phy_1/camera_to_dsi_display.bit', 'bits/VIDEO_L10B_2kHz.bit')
    copy(BUILD / 'phy_1/camera_to_dsi_display_compress.bit', 'bits/VIDEO_L10B_2kHz_compress.bit')
    for name in ('summary.json', 'implementation_check.log', 'slot_selftest.log'):
        copy(ROOT / 'qualification' / name, 'qualification/' + name)
    for name in ('physical_pin_audit_verified.json', 'slot_selftest.json'):
        copy(ROOT / 'qualification_tools_r6/results' / name, 'qualification/' + name)
    for name in ('source_manifest.json', 'source_after.json', 'stage_exits.json', 'build_identity.json', 'candidate_audit.json'):
        copy(BUILD / name, 'evidence/build/' + name)
    for stage in ('syn_1', 'phy_1'):
        for name in ('cdc_objects.txt', 'mailbox_objects.txt'):
            copy(BUILD / stage / name, 'evidence/build/' + stage + '/' + name)
    for name in ('camera_to_dsi_display_phy.area', 'camera_to_dsi_display_pr.timing'):
        copy(BUILD / 'phy_1' / name, 'evidence/build/' + name)
    regression = ROOT / 'tests/l10/L10_buzzer_r1'
    for p in regression.glob('*.log'):
        copy(p, 'evidence/tests/' + p.name)
    copy(regression / 'summary.json', 'evidence/tests/summary.json')
    apps = ROOT / 'video/integration/results/apps_L10_buzzer_r1'
    for name in ('summary.json', 'runner.log'):
        copy(apps / name, 'evidence/apps/' + name)
    for name in ('BASELINE_L10.json', 'BASELINE_L09.json', 'CHANGESET.json'):
        copy(ROOT / name, 'evidence/' + name)
    for relative in ('video/rtl/ai_buzzer_driver.v', 'video/rtl/ai_session_control.v',
                     'video/tests/tb_ai_buzzer_L10B.v',
                     'video/integration/video_source/fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v',
                     'video/integration/video_source/fpga/xt_vision/td_project/camera_to_dsi_display.al'):
        copy(ROOT / relative, 'sources/' + relative)
    for directory in (ROOT / 'workflow', ROOT / 'qualification_tools_r6'):
        for p in directory.glob('*.py'):
            copy(p, 'tools/' + directory.name + '/' + p.name)
    text = '''# L10B：2 kHz UNKNOWN 蜂鸣候选

本候选在 L10 基础上修正蜂鸣器的电气驱动。原先 5 秒恒定低电平改为 2 kHz、50% 占空比方波；5 秒报警包络、UNKNOWN 验证、关模式/复位停止、新 UNKNOWN 续满 5 秒的规则保持不变。

AI 报警时优先输出方波，防止旧运动报警的低电平把音调压成直流。AI 报警之外透传旧运动报警输出。SW1、K1、双 bank、显示保留与所有识别算法保持原逻辑。

## 下载

下载器接视频板，在 BitWriter 选择 PROGRAM_SRAM，加载 `bits/VIDEO_L10B_2kHz.bit` 或 `bits/VIDEO_L10B_2kHz_compress.bit` 二选一。AI 继续用原 AI_L09.bit，本候选不含新 AI 文件、不重写模型 Flash、不固化配置。

SW1 下拨进入 AI，SW5 下拨接通蜂鸣器。新 UNKNOWN 结果应立即开始可听音调，持续 5 秒；登记身份（包括 WARN）、NO FACE、QUALITY 不触发新的报警。报警期间收到非 UNKNOWN 不提前结束既有 5 秒。SW1 上拨或复位停止 AI 音调。新的 UNKNOWN 重新计满 5 秒，重复包和 LAST 不续时。

## 资格和实板记录

包内 qualification/summary.json 是本候选的新构建、新回归和新物理路径证据，未沿用 L10 的通过标记。原 TD 后检查对打包物理 FF 引脚的限制与独立的 Q 引脚/FF 槽位再验证均保留记录；全局时序和精确对象检查仍须通过。物理同步器 MTBF/完整 CDC signoff 未声称完成。

离线通过允许 SRAM 试用；下载、实板音量/音色、识别和 10 分钟运行分别记录在实验目录的 field_reports，不能由仿真推定。封存包内的 NOT_RUN 描述的是封存时状态，后续实板记录另存而不改封存包。

## 回退

临时下载原 `20261029_dual_board_ai_control_L10/deliveries/L10_sram_test_candidate_20261029_r6/bits/VIDEO_L10.bit`，SHA256 `d8cc8888cb0d182011dd5a1149960cda3c0310aee42309c8829cfed927c24ec6`。该回退版本仍是原直流报警输出。

SRAM 配置掉电丢失；掉电后按各自原文件重新加载视频板和 AI 板，模型 Flash 内容无需因本次升级重写。
'''
    (release / 'README.md').write_text(text, encoding='utf-8')
    records = {p.relative_to(release).as_posix(): {'sha256': sha(p), 'bytes': p.stat().st_size}
               for p in sorted(release.rglob('*')) if p.is_file()}
    manifest = {'schema': 1, 'candidate': 'L10B_audio_r2', 'offline_qualified': True,
                'AI_rebuilt': False, 'model_rewritten': False, 'flash_written': False,
                'physical_acceptance_at_sealing': 'NOT_RUN', 'files': records}
    assert all(sha(p) == h for p, h in q['evidence_sha256'].items())
    assert all(sha(release / name) == record['sha256'] for name, record in records.items())
    (release / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    print(json.dumps({'release': str(release), 'sealed_files': len(records),
                      'bits': {n: v for n, v in records.items() if n.startswith('bits/')}}))


if __name__ == '__main__':
    main()
