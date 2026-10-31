"""Summarize preserved board evidence without changing the sealed candidate."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
FIELD = ROOT / 'field_reports'
sys.path.insert(0, str(ROOT / 'host'))
import performance
import network_performance


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def samples(path, extended=False):
    rows = []
    roles = {}
    for line in Path(path).read_text(encoding='utf-8').splitlines():
        item = json.loads(line)
        role = item.get('sample_role', 'invalid')
        roles[role] = roles.get(role, 0) + 1
        if role == 'sample':
            raw = bytes.fromhex(item['raw_hex'])
            rows.append(network_performance.decode(raw) if extended else performance.decode(raw))
    return rows, roles


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--before', default='A1_r2')
    parser.add_argument('--candidate', default='B')
    parser.add_argument('--after', default='A2')
    args = parser.parse_args()
    result = {'updated_utc': datetime.now(timezone.utc).isoformat(),
              'scope': 'AI internal timing, NO FACE only',
              'physical_end_to_end_qualified': False, 'video_UPD_measured': False,
              'full_identity_board_comparison_completed': False,
              'ten_minute_functional_acceptance_completed': False,
              'video_version': 'NOT_VERIFIED_AFTER_POWER_EVENT',
              'scene_pixel_identical': False, 'model_changed': False,
              'model_Flash_write_command_sent': False,
              'configuration_Flash_write_command_sent': False,
              'hardware_RTL_clocks_pins_changed': False,
              'phases': {}, 'gates': {}, 'NO_FACE_AI_timing_gate_passed': False}
    result['model_sha256'] = sha(ROOT / 'ai_model/model.bfb')
    preliminary = FIELD / 'L11_live_r1_raw.jsonl'
    if preliminary.exists():
        rows, roles = samples(preliminary, True)
        result['pre_interruption_exploratory_L11'] = {
            'raw_sha256': sha(preliminary), 'roles': roles,
            'summary': network_performance.summaries(rows),
            'same_session_ABA_qualified': False}
    records = []
    for label, name, kind in [('before', args.before, 'L09'), ('candidate', args.candidate, 'L11'), ('after', args.after, 'L09')]:
        folder = FIELD / name
        path = folder / 'report.json'
        if not path.exists():
            result['phases'][label] = {'phase': name, 'complete': False, 'status': 'NOT_COMPLETED'}
            continue
        report = json.loads(path.read_text(encoding='utf-8'))
        assert report['kind'] == kind
        assert sha(folder / 'raw.jsonl') == report['raw_sha256']
        result['phases'][label] = report
        if report['complete']:
            rows, roles = samples(folder / 'raw.jsonl', kind == 'L11')
            basic = [r['profile'] for r in rows] if kind == 'L11' else rows
            assert len(basic) == 30 and roles['warmup'] == 5
            assert all(r['state'] == 0 and r['complete'] and not r['fault'] for r in basic)
            assert performance.summary(basic) == report['summary']
            records.append(basic)
    if len(records) == 3:
        a, b, c = records
        for stage in ('det_preprocess', 'ai_total'):
            stats = [performance._exact_stats([r['cycles'][stage] for r in rows]) for rows in (a, b, c)]
            x, y, z = stats
            variation = abs(x['median_x2'] - z['median_x2'])
            gains = [x['median_x2'] - y['median_x2'], z['median_x2'] - y['median_x2']]
            median_pass = all(g > variation for g in gains)
            p95_limit = max(x['p95_x20'], z['p95_x20'])
            p95_pass = y['p95_x20'] <= p95_limit
            result['gates'][stage] = {
                'baseline_variation_ms': variation / 100000,
                'gain_vs_before_after_ms': [g / 100000 for g in gains],
                'reduction_vs_before_after_percent': [100 * gains[0] / x['median_x2'], 100 * gains[1] / z['median_x2']],
                'median_pass': median_pass, 'p95_limit_ms': p95_limit / 1000000,
                'p95_pass': p95_pass, 'pass': median_pass and p95_pass}
        result['NO_FACE_AI_timing_gate_passed'] = all(g['pass'] for g in result['gates'].values())
    result['attempts'] = {
        'downloads': {p.name: json.loads(p.read_text(encoding='utf-8')) for p in sorted(FIELD.glob('*_download.json'))},
        'collections': {str(p.parent.name): json.loads(p.read_text(encoding='utf-8')) for p in sorted(FIELD.glob('*/report.json'))}}
    qualification = json.loads((ROOT / 'qualification/summary.json').read_text(encoding='utf-8'))
    result['offline_passed'] = qualification['offline_passed']
    package = ROOT / 'deliveries/L11_sram_test_candidate_20261031_r1'
    manifest = json.loads((package / 'MANIFEST.sha256.json').read_text(encoding='utf-8'))
    entries = manifest['files']
    if isinstance(entries, dict):
        bindings = entries.items()
    else:
        bindings = [(item['path'], item['sha256']) for item in entries]
    checked = []
    for name, expected in bindings:
        if isinstance(expected, dict):
            expected = expected['sha256']
        assert sha(package / name) == expected, name
        checked.append(name)
    result['sealed_package_unchanged'] = True
    result['sealed_files_verified'] = len(checked)
    result['sealed_manifest_sha256'] = sha(package / 'MANIFEST.sha256.json')
    verification = FIELD / 'L11_final_verification.json'
    result['restored_L11_verified'] = False
    if verification.exists():
        result['post_comparison_restore'] = json.loads(verification.read_text(encoding='utf-8'))
        result['restored_L11_verified'] = result['post_comparison_restore']['status'] == 'PASS'
    (FIELD / 'L11_performance.json').write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    text = ['# L11 实板性能记录', '',
            '本轮保持模型、模板、阈值、量化语义及硬件逻辑不变，仅重建 AI 板固件；不写模型或配置 Flash。', '',
            '当前验收范围：NO FACE 的 AI 内部分段计时。视频板重新上电后的 bit 版本未核实，本轮没有重刷视频板。', '',
            f'离线验证：PASS；封存包 {len(checked)} 个文件重新核对哈希一致。', '']
    if len(records) == 3:
        text += ['每轮先预热 5 次，再连续采 30 个不同帧号、完整、无故障的 NO FACE 记录。重复查询全部保留，未计为新样本。', '',
                 '| 区间（ms） | L09 前基线 median / P95 | L11 median / P95 | L09 后基线 median / P95 |',
                 '|---|---:|---:|---:|']
        summaries = [result['phases'][label]['summary']['timings_ms'] for label in ('before', 'candidate', 'after')]
        labels = {'read_crc': '图像读取与 CRC', 'det_preprocess': '检测预处理',
                  'det_network': '检测网络区间', 'post_crop_quality': '检测后处理／裁剪／质量',
                  'id_network': '身份网络区间', 'embedding': '特征后处理', 'match': '特征匹配',
                  'ai_total': 'AI 总处理', 'return_transport': '结果回传（AI 总计时外）'}
        for stage in summaries[0]:
            text.append('| ' + labels[stage] + ' | ' + ' | '.join(f'{s[stage]["median"]:.5f} / {s[stage]["p95"]:.5f}' for s in summaries) + ' |')
        text += ['']
        for stage, gate in result['gates'].items():
            gains = gate['gain_vs_before_after_ms']
            percentages = gate['reduction_vs_before_after_percent']
            text += [f'{stage}：相对前／后基线减少 {gains[0]:.5f} / {gains[1]:.5f} ms（{percentages[0]:.3f}% / {percentages[1]:.3f}%）；前后基线中位数波动 {gate["baseline_variation_ms"]:.5f} ms；中位数及 P95 门槛：{"PASS" if gate["pass"] else "FAIL"}。', '']
        counters = result['phases']['candidate']['network_summary']['networks']['detector']
        wait_ms = counters['completion_wait_cycles']['median'] / 50000
        network_ms = summaries[1]['det_network']['median']
        text += [f'检测网络区间中位数 {network_ms:.5f} ms，其中完成等待 {wait_ms:.5f} ms；检测网络完成 {counters["completed_ops"]["median"]:g} 个算子。加速器计数包含内存等待，不能据此分离纯计算与 DDR 停顿。', '']
    else:
        text += ['重新上电后的 A/B/A 尚未完成，不能据此宣布正式对照通过。重启前 L11 的 30 条记录独立保留，不拼入新的对照。', '']
    text += ['本轮 NO FACE 不执行身份网络，不能把无人耗时当作有人脸时的完整识别耗时。有人、陌生人、质量不足、屏幕 CAP/TX/WAIT/UPD、冷启动加载和至少 10 分钟完整功能验收尚未完成。', '',
             '失败尝试均保留：首个 CLI 脚本路径解析失败、随后原生命令行 USB 打开失败、首轮 A1 因进入人脸流程而停止。之后改用 BitWriter 的 AL-LINK-FT 连接。首次 GUI 基线日志记录两次成功下载，采样从最后一次完成后开始；额外请求来源未确定。', '',
             '用户报告断电／复位／移线后，0x0C 不再被当前固件接受；重启前 L11 数据因此单独保存。相关下载连接失败与版本变化原始日志也保留，未将不连续会话拼接。后续三轮从重新确认的 AI 下载目标、明确文件哈希及稳定 NO FACE 场景开始。', '',
             '原始记录、每轮完成状态、全部下载凭据、失败原因及哈希见 [L11_performance.json](L11_performance.json)。封存交付包保持封存时状态，实际下载与板测证据另存于本目录。', '']
    if result['restored_L11_verified']:
        text += ['对照结束后已将 AI 板 SRAM 恢复为 AI_L11.bit；0x01 模型就绪、大小、CRC 与 50 MHz 检查通过，0x0C 已返回有效完整记录。视频板未重刷，模型无需重传。此配置未固化，掉电后需重新下载 bit。', '']
    (FIELD / 'L11_performance.md').write_text('\n'.join(text), encoding='utf-8')
    print(json.dumps({'complete_phases': len(records), 'NO_FACE_AI_timing_gate_passed': result['NO_FACE_AI_timing_gate_passed'], 'sealed_files_verified': len(checked)}))


if __name__ == '__main__':
    main()
