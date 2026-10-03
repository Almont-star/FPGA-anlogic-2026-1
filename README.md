# FPGA Anlogic 2026：团队工作区

这是“星瞳实时视觉系统”的唯一 Git 入口。当前为 **2026-10-02 风格修复＋资源优化候选**：先读 [优化工程说明](fpga/p2_lower_resource/README.md)、[本次实际验证记录](md/12_stylefix_lower_resource_validation.md)，按键和画面操作见 [P2 使用教程](docs/P2_STYLIZATION_USER_GUIDE.md)。[P1 使用教程](docs/P1_BASIC_USER_GUIDE.md)仅说明 2026-09-30 已短时板验的旧版；[P0 快速开始](docs/QUICK_START.md)保留为历史基线参考。赛题要求以 [md/00_requirements.md](md/00_requirements.md) 为准。

## 当前开发候选：风格修复＋资源优化（2026-10-02，待上板）

基线是用户已提交的 `b247fcf`；独立分支 `opt/p2_lower_resource_20261002`。本轮唯一 TD 入口为 `fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`，顶层仍为 `design_top_wrapper`，全部代码/依赖独立放在该目录。旧 P0、xt_vision、RTL、仿真和检查点不变。

- 修复实机反馈的低动态范围问题：S2/S5阈值从128降到72，S3低亮度量化展开，S4把0～127展开到完整8色色带；S0/S1、K1、SW1、SW4等操作不变。
- 目标统计改成一次popcount和一对边界比较，80帧/2,825拍新旧逐拍一致；不增加帧缓存、乘除法或DSP。
- **布线后 Slice 16,862→14,151（79.48%→66.70%）**，释放 **2,711 Slice**；LUT6 14,960→12,664，FF 14,278→11,563，ERAM 40→33，DSP 9→8。相对上一优化bit再少58 Slice和144 LUT6。
- Icarus **24/24 PASS**；实际 TD 综合/布局/布线/bitgen完成，最终 setup **+195 ps**、hold **+20 ps**、TNS0、0违例。约束未放宽；STA95.57%和原I2C/DDR警告保留。
- 当前候选 bit：[p2_lower_resource_20261002_stylefix.bit](release/p2_lower_resource/p2_lower_resource_20261002_stylefix.bit)，完整 SHA-256 和证据见 [本次验证记录](md/12_stylefix_lower_resource_validation.md)。旧bit保留作对照。
- RGB96每拍四像素和既有流水延迟保持；不声称提高实测FPS。RAM使用明确的行为仿真模型、wrapper含厂商黑盒；新bit全部实物画面/长期稳定性待验。

`release/p2_lower_resource` 是用户明确指定的**待上板候选**路径例外，不代表验收通过。未操作板卡、未写SRAM/Flash、未自动提交或推送。

## 上一开发候选：风格化与视觉增强（2026-10-01，历史对照）

开发分支 `wangyao`，起点 `fb3279864e116e03bdab284d085b3e152f7aaff2`。正式顶层仍为 `design_top_wrapper`，唯一正式 TD 工程仍为 `fpga/xt_vision/td_project/camera_to_dsi_display.al`；修改已沿真实 ISP 调用链接入，不是只修改未例化的 `vision_app_top`。

- SW1=1：K1 原彩/灰度/黑白边缘/M3 四档；M3 改为灰度背景＋红色像素绿色填充。
- K2 循环：原彩→灰度→黑白剪影→少色海报→伪彩色→双色→原彩；K1 会清除 K2 风格。K3/K4 在显示组无动作。
- SW1=0：K1～K4 事件统一送往 RTL 预留接口，目前无第二用途，不改变显示、不恢复报警。
- SW4=1（向上）关闭增强；SW4=0（向下）开启约 1.25 倍 RGB 对比度增强，先增强再风格化。机械方向待实物复核。
- 本次实际使用 Icarus Verilog 完成 **18/18** 行为回归，包含正式 wrapper 理想输入测试；厂商 PHY/DDR 为黑盒，不能等同真实视频链路验证。bit 路径、SHA-256、TD 结果及证据见验证记录。

上述为2026-10-01历史交付记录，当时未操作板卡/写SRAM/Flash/推送、不进入release；源码已于2026-10-02由用户提交。P0及当时已有的本地修改均保留。旧K1-only bit没有这些新功能，不能混用验收。

## 历史稳定对照：2026-09-30 基础功能（短时板验）

截至 2026-09-30，用户确认 SC500CS 实时画面与 HDMI 显示正常，K1 模式选择正确，KEY2～KEY4 按下无反应，符合当前版本的设计。模式包括原彩、灰度、黑白边缘和画面同为原彩的预留 M3。安防报警、其余按键功能与长时间稳定性尚未验收。

该历史阶段的板验文件为 [xt_k1_only_20260930.bit](fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit)，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。它属于板级检查点，尚未进入 `release/`。旧版详见 [P1 教程](docs/P1_BASIC_USER_GUIDE.md)；最新状态见 [进度真源](md/05_progress.md) 和 [板级验收卡](md/09_board_acceptance.md)。

## 从哪里开始

- 已验证可上板的 P0 工程：`fpga/p0_baseline/td_project/camera_to_dsi_display.al`
- 已验证的 P0 下载文件：`release/p0_baseline/p0_camera_to_dsi_display.bit`
- 本轮唯一资源优化工程：`fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`
- 本轮 bit：`release/p2_lower_resource/p2_lower_resource_20261002_stylefix.bit`，路径/哈希/资源见 `md/12_stylefix_lower_resource_validation.md`
- 旧风格化工程（只读对照）：`fpga/xt_vision/td_project/camera_to_dsi_display.al`，旧 bit 见 `md/10_stylization_validation.md`
- 已短时板验的历史基础功能 bit：`fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`
- 本轮自定义 RTL：`fpga/p2_lower_resource/rtl/app/`；旧 `fpga/rtl/app/` 为对照
- 本轮仿真：`fpga/p2_lower_resource/sim/`；旧 `fpga/sim/` 为对照
- 项目记忆与接口真源：`md/`
- 历史板卡、下载与交接参考：`docs/`

## 历史板级事实与当前验证边界

P0 已在 PH1P35MDG324 + SC500CS + HDMI 实际硬件上完成 JTAG `PROGRAM_SRAM` 下载与短时实时画面验证。历史开发位于 `fpga/xt_vision`；K1-only 基础功能获得用户短时板级确认，当时 Questa 回归12/12通过，TD布线setup+6ps、hold+20ps。以上不适用于2026-10-01风格化或2026-10-02资源优化bit；当前候选待实物拨码、AWB/各档画面、对齐与长期稳定性验证，不能作为最终验收成品。

TD 工程和下载文件均位于纯英文路径下。不要从 `工程/` 这类历史归档目录启动 TangDynasty；它们只保留为历史资料。
