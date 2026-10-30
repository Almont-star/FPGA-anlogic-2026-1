# L10B：2 kHz UNKNOWN 蜂鸣候选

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
