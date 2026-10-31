"""Prepare the final AI L11 + VIDEO L10B source checkpoint in a clean worktree."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import json
import shutil
import zipfile

AI = '20261031_dual_board_perf_L11'
VIDEO = '20261030_dual_board_buzzer_L10B'
DELIVERY = 'L11_sram_test_candidate_20261031_r1'
FINAL = 'FINAL_20261031'
TAG = 'dual-board-final-20261031'
MODEL_SHA = 'c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66'
AI_SHA = '001c36aed86336521984f7165b616a1e2d17864fe6779e73ab554fc6c41e173a'
VIDEO_SHA = '963f1b98cdc1b15c090a62d52f4a5435632d5a6ef14cb06b3a948df459ca9ef8'
ALLOWED = {'.py', '.ps1', '.sh', '.c', '.cpp', '.h', '.s', '.ld', '.v', '.sv', '.vh',
           '.vhd', '.tcl', '.xml', '.al', '.adc', '.sdc', '.md', '.txt', '.json',
           '.jsonl', '.log', '.rpt', '.timing', '.area', '.mif', '.qnet', '.bfb', '.f'}
SKIP = {'__pycache__', 'obj_dir', 'assembly', 'results', 'work', 'w'}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def read(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding='utf-8', newline='\n')


def public_bytes(source):
    """Keep face-derived embeddings local; preserve a verifiable public summary."""
    body = source.read_bytes()
    changed = []
    if source.suffix.lower() != '.json':
        return body, changed
    value = json.loads(body.decode('utf-8-sig'))

    def visit(item, key):
        if isinstance(item, list):
            if len(item) == 128 and all(isinstance(v, (int, float)) for v in item):
                encoded = json.dumps(item, separators=(',', ':'), allow_nan=False).encode('utf-8')
                changed.append(key)
                return {'private_feature_vector_omitted': True, 'elements': len(item),
                        'canonical_json_sha256': hashlib.sha256(encoded).hexdigest()}
            return [visit(child, key + '/' + str(i)) for i, child in enumerate(item)]
        if isinstance(item, dict):
            return {name: visit(child, key + '/' + name) for name, child in item.items()}
        return item

    derived = visit(value, '')
    if changed:
        assert isinstance(derived, dict)
        derived['_publication_redactions'] = {'original_sha256': hashlib.sha256(body).hexdigest(),
            'reason': 'Raw face-derived feature vectors retained only in the local original evidence',
            'fields': changed, 'new_qualification_claimed': False}
        return (json.dumps(derived, ensure_ascii=False, indent=2) + '\n').encode('utf-8'), changed
    return body, changed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--workspace', type=Path, required=True)
    parser.add_argument('--publication', type=Path, required=True)
    args = parser.parse_args()
    base, pub = args.workspace.resolve(), args.publication.resolve()
    assert base != pub and (pub / '.git').exists()
    src = base / 'fpga/experiments' / AI
    dst = pub / 'fpga/experiments' / AI
    assert not dst.exists() and not (pub / 'release' / FINAL).exists()
    qualified = read(src / 'qualification/summary.json')
    assert qualified['offline_passed'] and all(qualified['checks'].values())
    assert all(sha(src / p) == digest for p, digest in qualified['evidence_sha256'].items())
    sealed = src / 'deliveries' / DELIVERY
    assert all(sha(sealed / p) == item['sha256'] for p, item in read(sealed / 'MANIFEST.sha256.json')['files'].items())
    field = src / 'field_reports'
    field_manifest = read(field / 'L11_field_manifest.sha256.json')
    assert all(sha(field / p) == item['sha256'] for p, item in field_manifest['files'].items())
    performance = read(field / 'L11_performance.json')
    assert performance['NO_FACE_AI_timing_gate_passed'] and performance['restored_L11_verified']
    video = base / 'fpga/experiments' / VIDEO
    vq = read(video / 'qualification/summary.json')
    assert vq['passed'] and all(vq['checks'].values())
    assert all(sha(p) == digest for p, digest in vq['evidence_sha256'].items())
    assert sha(pub / 'release/L07_20261028/model/model.bfb') == MODEL_SHA
    files, omitted, redacted = {}, [], []

    def copy(source, target):
        target.parent.mkdir(parents=True, exist_ok=True)
        content, changed = public_bytes(source)
        digest = hashlib.sha256(content).hexdigest()
        if not target.exists() or sha(target) != digest:
            target.write_bytes(content)
        assert sha(target) == digest
        files[target.relative_to(pub).as_posix()] = {'sha256': digest, 'bytes': target.stat().st_size}
        if changed:
            redacted.append({'path': target.relative_to(pub).as_posix(), 'original_sha256': sha(source),
                             'public_sha256': digest, 'fields': changed})

    def tree(source, target):
        if not source.exists():
            return
        for p in sorted(source.rglob('*')):
            if not p.is_file():
                continue
            relative = p.relative_to(source)
            allowed = (p.suffix.lower() in ALLOWED or p.name in ('LICENSE', 'COPYING', 'Makefile')
                       or p.name in ('firmware.hex', 'firmware_bram.hex'))
            if any(part in SKIP or part.startswith(('compile_', 'obj_')) for part in relative.parts) or not allowed:
                omitted.append({'path': p.relative_to(base).as_posix(), 'bytes': p.stat().st_size,
                                'reason': 'Private fixture, memory dump, generated executable/database or scratch build; retained locally'})
                continue
            assert p.stat().st_size < 20_000_000, str(p)
            copy(p, target / relative)

    for p in src.iterdir():
        if p.is_file() and p.suffix in ('.md', '.json'):
            copy(p, dst / p.name)
    for name in ('ai_model', 'config', 'host', 'l08', 'l09', 'l11', 'scripts', 'update',
                 'qualification', 'baseline', 'incoming'):
        if name == 'ai_model':
            for p in (src / name).iterdir():
                if p.is_file():
                    if p.suffix.lower() in ALLOWED:
                        copy(p, dst / name / p.name)
                    else:
                        omitted.append({'path': p.relative_to(base).as_posix(), 'bytes': p.stat().st_size,
                                        'reason': 'Private image fixture or generated native binary; retained locally'})
            for filename in ('firmware.hex', 'build.json', 'stack_audit.json', 'stack_usage.txt'):
                copy(src / name / 'build' / filename, dst / name / 'build' / filename)
        else:
            tree(src / name, dst / name)
    for name in ('firmware', 'fpga', 'third_party', 'tools'):
        tree(src / 'extracted/fpga2' / name, dst / 'extracted/fpga2' / name)
    tree(src / 'tests/hardware', dst / 'tests/hardware')
    for name in ('l08', 'l09'):
        tree(src / 'tests' / name, dst / 'tests' / name)
    for p in (src / 'tests/l11').iterdir():
        if p.is_file() and p.suffix in ('.json', '.log'):
            copy(p, dst / 'tests/l11' / p.name)
    tree(field, dst / 'field_reports')
    for p in sealed.rglob('*'):
        if p.is_file():
            assert p.suffix.lower() not in {'.png', '.npy', '.rgb', '.dmp', '.dll', '.exe'}
            if p.suffix == '.bin':
                assert p.name == 'joint_network.bin' and p.stat().st_size == 164 and p.read_bytes()[:4] == b'LPF1'
            copy(p, dst / 'deliveries' / DELIVERY / p.relative_to(sealed))
    for name in ('input_manifest.json', 'sta_signoff.json'):
        copy(src / 'builds/ai_L11_rows_r1' / name, dst / 'builds/ai_L11_rows_r1' / name)
    for p in (src / 'builds/ai_L11_rows_r1/phy_1').iterdir():
        if p.is_file() and p.suffix in ('.timing', '.area', '.json', '.log'):
            copy(p, dst / 'builds/ai_L11_rows_r1/phy_1' / p.name)
    for p in (src / 'builds/ai_L11_rows_r1/physical_cdc').iterdir():
        if p.is_file() and p.suffix in ('.json', '.rpt', '.tcl', '.log'):
            copy(p, dst / 'builds/ai_L11_rows_r1/physical_cdc' / p.name)
    # Reconcile the production VIDEO source with the existing published L10B tree.
    for name in ('rtl', 'scripts', 'integration/video_source'):
        tree(video / 'video' / name, pub / 'fpga/experiments' / VIDEO / 'video' / name)
    for p in (video / 'video/integration').iterdir():
        if p.is_file() and p.suffix in ALLOWED:
            copy(p, pub / 'fpga/experiments' / VIDEO / 'video/integration' / p.name)
    note = '''# L11 公开源码快照范围

本目录是 2026-10-31 最终源码版的 AI 侧实现，配套视频板为 L10B；统一入口见仓库 release/FINAL_20261031/README.md。原封存候选、历史失败和 NOT_RUN 记录按原字节保留，最终源码标记不代表所有实板项目已验收。

人脸图片、RGB/NumPy 张量、进程内存转储、Flash 备份、编译器/仿真可执行文件与大型路由数据库留在本机。报告中的原始 128 维特征向量在公开副本中替换为规范 JSON 哈希，并附 _publication_redactions 及原文件 SHA256；比较结论和计时数值保留。完整原始封存包留在本机，不被改写。公开副本因此不再是完整原字节封存包，不能直接用旧清单校验其隐私摘要；本次公开子集及派生报告以根 PUBLICATION_FINAL_20261031.json 为准。代码、模型、bit 和其余未脱敏文件保持原字节。

AI 构建源码在 extracted/fpga2/{firmware,fpga,third_party}；构建入口为 ai_model/build_firmware.py 和 scripts/build_ai.py。完整数值回归需要原私有图像夹具、Zig/GCC、Verilator/Icarus 和 TD 工具；公开检出不能沿用历史通过标记，也不附带受许可约束的工具二进制。

field_reports 包含前后基线、候选及失败轮次，不能拼接重启前后的数据。无人 A/B/A 为每轮预热 5 次、正式 30 次；未测有人脸耗时或视频 UPD。field_reports 中 .py.txt/.tcl 为历史取证，不是新的下载入口；正式下载只按统一说明使用 BitWriter PROGRAM_SRAM。
'''
    write(dst / 'PUBLICATION_NOTE.md', note)
    write(dst / '.gitignore', '''__pycache__/
*.pyc
*.dll
*.exe
*.dmp
*.npy
*.npz
*.png
*.jpg
*.rgb
*.raw
*.vvp
*.vcd
*.db
ai_model/build/compile_*/
ai_model/build/assembly/
builds/*/syn_1/
builds/*/phy_1/*.db
''')
    release = pub / 'release' / FINAL
    release.mkdir(parents=True)
    paired = [(sealed / 'bits/AI_L11.bit', 'AI_L11.bit', AI_SHA),
              (video / 'deliveries/L10B_audio_candidate_20261030_r1/bits/VIDEO_L10B_2kHz.bit', 'VIDEO_L10B_2kHz.bit', VIDEO_SHA),
              (video / 'deliveries/L10B_audio_candidate_20261030_r1/bits/VIDEO_L10B_2kHz_compress.bit', 'VIDEO_L10B_2kHz_compress.bit', None)]
    for source, filename, expected in paired:
        if expected:
            assert sha(source) == expected
        copy(source, release / 'bits' / filename)
    copy(sealed / 'rollback/AI_L09.bit', release / 'rollback/AI_L09.bit')
    copy(pub / 'release/L07_20261028/model/model.bfb', release / 'model/model.bfb')
    for name in ('performance.py', 'network_performance.py', 'model_flash.py', 'result_protocol.py'):
        copy(src / 'host' / name, release / 'host' / name)
    copy(src / 'config/flash_partition.json', release / 'config/flash_partition.json')
    tree(field, release / 'board_records/AI_L11')
    copy(video / 'field_reports/20261030_audio_acceptance.json', release / 'board_records/VIDEO_L10B_audio_acceptance.json')
    copy(src / 'qualification/summary.json', release / 'qualification/AI_L11.json')
    copy(video / 'qualification/summary.json', release / 'qualification/VIDEO_L10B.json')
    source_map = {'AI': {'experiment': 'fpga/experiments/' + AI, 'bit_sha256': AI_SHA,
                        'firmware': 'extracted/fpga2/firmware', 'RTL_and_constraints': 'extracted/fpga2/fpga',
                        'build': ['ai_model/build_firmware.py', 'ai_model/audit_stack.py', 'scripts/build_ai.py']},
                  'VIDEO': {'experiment': 'fpga/experiments/' + VIDEO, 'bit_sha256': VIDEO_SHA,
                            'video_source': 'video/integration/video_source', 'AI_mode_and_snapshot': 'video/rtl',
                            'workflow': 'workflow', 'reused_without_rebuild_in_L11': True}}
    write(release / 'SOURCE_MAP.json', json.dumps(source_map, indent=2) + '\n')
    guide = '''# 双板工程最终源码版：AI L11 + VIDEO L10B

版本日期：2026-10-31（Asia/Shanghai）；固定标签：`dual-board-final-20261031`。本次冻结两板当前代码和配对文件作为最终源码版；实板验证范围按下面的证据记录，未补写未执行项目。

## 两板源码

- [AI L11 源码与构建说明](../../fpga/experiments/20261031_dual_board_perf_L11/README_L11.md)：firmware、硬件 RTL、DDR/IP、引脚/时钟约束、模型打包、维护串口、数值和系统验证工具一并提供。
- [视频板 L10B 源码](../../fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)：video/integration/video_source 是视频顶层、ISP、IP 与工程约束；video/rtl 是 AI 模式、双 bank 快照、显示、协议和蜂鸣实现；workflow 是构建及资格入口。
- [源码位置与 bit 对应关系](SOURCE_MAP.json)。L11 本轮只重建 AI，视频 bit 复用既有 L10B，不冒充重新构建。

## 下载和操作

1. 两块 FPGA 同型号，先确认下载器接哪块板。AI 板加载 `bits/AI_L11.bit`；视频板加载 `bits/VIDEO_L10B_2kHz.bit` 或同目录压缩版，二选一。BitWriter 使用 **PROGRAM_SRAM**，5 MHz；不使用 PROGRAM_FLASH/ERASE_FLASH，不自动固化。
2. 模型/模板/阈值/量化参数未改，ABI5 模型 SHA256 为 `c7f2d040a82e786cc7fbf402ec4783670cb39ac601a34f53d52213fd96694e66`。已有正确模型时不用重传，也不要擦写模型 Flash。首次部署模型与原写入流程见 [L07](../L07_20261028/README.md)；本目录 model 为相同原文件。
3. SRAM 配置掉电丢失，重新上电需要重新加载两板正确 bit；模型 Flash 内容不会因 SRAM 下载被重写。AI 回退文件为 rollback/AI_L09.bit；视频历史回退见 [L10B](../L10B_20261030/README.md)。
4. 视频板 SW1 下拨开启 AI 自动识别，K1 请求下一完整帧；忙时只保留最新一张手动快照，当前事务结束后优先识别。K1 不会中断推理。SW1 上拨停止新事务、隐藏 AI 显示并停止 AI 蜂鸣；SW4 保留增强，SW5 下拨接通蜂鸣器。
5. 新鲜结果保持 2 秒，之后以琥珀虚线、LAST 和接收年龄保留，10 秒清除；LAST 不表示实时跟踪。当前会话有效新 UNKNOWN 触发 2 kHz 音调、5 秒计时；新 UNKNOWN 续时，重复/坏包和 LAST 不续时。

## 构建和复现

在 AI L11 实验目录，使用原工具链 Zig 0.13、GCC 和 TD，编译 `ai_model/build_firmware.py --fused-preprocess --accel-opt Oz`，运行 `ai_model/audit_stack.py`，再用 `scripts/build_ai.py --tag 新标签 --firmware ai_model/build/firmware.hex --bram-kib 32 --td-home 本机TD目录` 重新综合布局布线。`--zig`/`--gcc`/`--td-home` 使用实际安装位置。保留 32 KiB BRAM 和 8 KiB 栈预留，原链接断言不变；当前代码/静态数据只剩 12 字节边界余量，不能直接增加代码而跳过链接与完整栈审计。

视频重建从既有 video/integration/video_source 和 video/rtl 出发，按 L10B workflow/qualification_tools_r6 使用新构建目录；不要覆盖封存输入，也不要重跑用于从旧基线生成初始目录的 prepare_video.py。依赖外部 TD、Verilator/Icarus 及原私有夹具；公开子集省略项见 [PUBLICATION_NOTE](../../fpga/experiments/20261031_dual_board_perf_L11/PUBLICATION_NOTE.md)。不把历史资格标记当作新机器上的重跑通过。

维护串口为 AI 板实际 COM，921600/8N1。`python host/network_performance.py query --port COM14` 是新增只读 0x0C；`python host/performance.py query --port COM14` 是保持兼容的 0x0B/LPF1。两板图像 v2、结果 v4 与原耗时含义不变。

## 验证范围

AI L11 通过新数值回归、身份逐层/裁剪验证、真实 CPU/GPIO/CNN/缓存联合验证、重复/CRC 冲突/超时/复位/模型启动负例、新综合布局布线与 STA，以及所选真实 CDC Q/捕获引脚核对。setup +0.104 ns、hold +0.020 ns；完整物理 CDC/MTBF 未宣称签核。视频 L10B 沿用其已封存的 49 项回归及时序，用户已确认 SW1/K1 正常、UNKNOWN 能发声且响度正常。

本次无人场景完成 L09 → L11 → L09 A/B/A，每轮预热 5 次、正式 30 次，90 条均完整无故障。AI 总处理 median 为 6.156889 / 5.327719 / 6.161925 秒，P95 为 6.156910 / 5.327766 / 6.161975 秒；减少约 0.829–0.834 秒（13.47–13.54%）。检测预处理约 1.970 → 1.137 秒，减少 42.3%。原始记录、失败轮次和恢复凭据见 [性能报告](board_records/AI_L11/L11_performance.md)。

对照后已恢复 AI L11 SRAM，模型状态和 0x0C 完整记录通过检查。视频板最近一次重新上电后的运行版本未核实，本轮没有重刷视频板；仓库最终配对明确指定 L10B。有人脸完整识别耗时、各身份/陌生人/质量场景正式对照、屏幕 CAP/TX/WAIT/UPD、冷启动及至少 10 分钟完整功能验收仍待完成。既有陌生人误接受反馈未在本轮修复；软件等价提速不代表准确率提高。

原封存包中 NOT_RUN/测试候选字段描述封存当时状态，保持其历史含义。公开的数值报告已将原始人脸特征向量替换为哈希，并标注原文件 SHA256；本机完整封存包不变。最终源码标签不把这些历史记录改写为全面实板验收通过。SHA256SUMS.txt 与 RELEASE_MANIFEST.json 校验本目录。
'''
    write(release / 'README.md', guide)
    write(release / 'VERSION.json', json.dumps({'date': '2026-10-31', 'timezone': 'Asia/Shanghai',
          'tag': TAG, 'type': 'FINAL_SOURCE_CHECKPOINT', 'AI': 'L11', 'VIDEO': 'L10B',
          'model_sha256': MODEL_SHA, 'model_changed': False, 'full_board_acceptance_completed': False,
          'NO_FACE_AI_ABA_passed': True, 'video_UPD_measured': False}, indent=2) + '\n')
    paths = {p.relative_to(release).as_posix(): {'sha256': sha(p), 'bytes': p.stat().st_size}
             for p in sorted(release.rglob('*')) if p.is_file()}
    write(release / 'RELEASE_MANIFEST.json', json.dumps({'schema': 1, 'type': 'FINAL_SOURCE_CHECKPOINT', 'files': paths}, indent=2) + '\n')
    write(release / 'SHA256SUMS.txt', ''.join(sha(p) + '  ' + p.relative_to(release).as_posix() + '\n'
          for p in sorted(release.rglob('*')) if p.is_file()))
    archive = pub / 'release' / (FINAL + '_runtime.zip')
    with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for p in sorted(release.rglob('*')):
            if p.is_file():
                z.write(p, FINAL + '/' + p.relative_to(release).as_posix())
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
    write(archive.with_suffix('.zip.sha256.txt'), sha(archive) + '  ' + archive.name + '\n')
    header = '''# 星瞳双板视觉系统：最终源码版

2026-10-31 固定配对：**AI L11 + 视频 L10B**。两板代码、约束、构建与验证工具、bit、原始性能记录已统一归档；模型内容不变。

- [最终版下载、操作、两板源码入口与验收范围](release/FINAL_20261031/README.md)
- [配对 bit、相同模型及主机工具 ZIP](release/FINAL_20261031_runtime.zip)
- [AI L11 源码](fpga/experiments/20261031_dual_board_perf_L11/README_L11.md)
- [视频 L10B 源码](fpga/experiments/20261030_dual_board_buzzer_L10B/README.md)
- [无人场景 A/B/A 原始性能报告](release/FINAL_20261031/board_records/AI_L11/L11_performance.md)

固定标签 `dual-board-final-20261031` 可下载两板完整公开源码快照。无人 AI 处理约 6.16 → 5.33 秒，耗时减少约 13.5%；有人脸完整识别与视频更新间隔未实测，完整实板验收尚未完成。最终版指源码冻结范围，详细证据和省略项见发布说明。升级先用 PROGRAM_SRAM，不重写模型 Flash。

<details>
<summary>历史 L07–L10B 版本记录（当前入口以以上最终版为准）</summary>

'''
    write(pub / 'README.md', header + (pub / 'README.md').read_text(encoding='utf-8-sig') + '\n</details>\n')
    write(pub / 'FINAL_VERSION.json', json.dumps({'tag': TAG, 'release': 'release/' + FINAL,
          'source_map': 'release/' + FINAL + '/SOURCE_MAP.json', 'AI': AI, 'VIDEO': VIDEO,
          'full_board_acceptance_completed': False}, indent=2) + '\n')
    for name in ('05_progress.md', '06_changelog.md'):
        path = pub / 'md' / name
        write(path, '## 2026-10-31：双板最终源码版\n\n固定 AI L11 + VIDEO L10B；无人 AI A/B/A 通过，耗时减少约 13.5%，有人脸与视频 UPD 尚待验证。模型和协议不变。详见 [最终版](../release/FINAL_20261031/README.md)。\n\n' + path.read_text(encoding='utf-8-sig'))
    attributes = pub / '.gitattributes'
    write(attributes, attributes.read_text(encoding='utf-8-sig') + '\n# Preserve final source, frozen evidence and paired artifact bytes.\n/fpga/experiments/' + AI + '/** -text\n/release/' + FINAL + '/** -text\n/release/' + FINAL + '_runtime.zip -text\n/release/' + FINAL + '_runtime.zip.sha256.txt -text\n/FINAL_VERSION.json -text\n/PUBLICATION_FINAL_20261031.json -text\n/tools/prepare_L11_final_publication.py -text\n/tools/verify_L11_final_publication.py -text\n/.gitattributes text eol=lf\n')
    copy(Path(__file__), pub / 'tools/prepare_L11_final_publication.py')
    copy(Path(__file__).with_name('verify_L11_final_publication.py'), pub / 'tools/verify_L11_final_publication.py')
    public = set(pub / p for p in files)
    public.update(p for p in dst.rglob('*') if p.is_file())
    public.update(p for p in release.rglob('*') if p.is_file())
    public.update([pub / 'README.md', pub / '.gitattributes', pub / 'FINAL_VERSION.json',
                   pub / 'md/05_progress.md', pub / 'md/06_changelog.md', archive,
                   archive.with_suffix('.zip.sha256.txt')])
    inventory = {p.relative_to(pub).as_posix(): {'sha256': sha(p), 'bytes': p.stat().st_size} for p in sorted(public)}
    write(pub / 'PUBLICATION_FINAL_20261031.json', json.dumps({'schema': 1, 'created_utc': datetime.now(timezone.utc).isoformat(),
          'tag': TAG, 'base_commit': 'abeb0c31a2033fd372a908e23f976c06f38dac13', 'files': inventory,
          'omissions': omitted, 'redacted_reports': redacted, 'model_changed': False, 'full_board_acceptance_completed': False}, ensure_ascii=False, indent=2) + '\n')
    assert all(sha(pub / name) == item['sha256'] for name, item in inventory.items())
    print(json.dumps({'files': len(inventory), 'bytes': sum(v['bytes'] for v in inventory.values()),
                      'omitted_files': len(omitted), 'runtime_zip_bytes': archive.stat().st_size,
                      'tag': TAG}, indent=2))


if __name__ == '__main__':
    main()
