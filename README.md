# FPGA Anlogic 2026：团队工作区

这是“星瞳实时视觉系统”的唯一 Git 入口。当前风格化/增强候选请先阅读 [P2 使用教程](docs/P2_STYLIZATION_USER_GUIDE.md) 和 [实际验证记录](md/10_stylization_validation.md)。[P1 使用教程](docs/P1_BASIC_USER_GUIDE.md)仅说明 2026-09-30 已短时板验的旧版；[P0 快速开始](docs/QUICK_START.md)保留为历史基线参考。赛题要求以 [md/00_requirements.md](md/00_requirements.md) 为准。

## 当前开发候选：风格化与视觉增强（2026-10-01，待上板）

开发分支 `wangyao`，起点 `fb3279864e116e03bdab284d085b3e152f7aaff2`。正式顶层仍为 `design_top_wrapper`，唯一正式 TD 工程仍为 `fpga/xt_vision/td_project/camera_to_dsi_display.al`；修改已沿真实 ISP 调用链接入，不是只修改未例化的 `vision_app_top`。

- SW1=1：K1 原彩/灰度/黑白边缘/M3 四档；M3 改为灰度背景＋红色像素绿色填充。
- K2 循环：原彩→灰度→黑白剪影→少色海报→伪彩色→双色→原彩；K1 会清除 K2 风格。K3/K4 在显示组无动作。
- SW1=0：K1～K4 事件统一送往 RTL 预留接口，目前无第二用途，不改变显示、不恢复报警。
- SW4=1（向上）关闭增强；SW4=0（向下）开启约 1.25 倍 RGB 对比度增强，先增强再风格化。机械方向待实物复核。
- 本次实际使用 Icarus Verilog 完成 **18/18** 行为回归，包含正式 wrapper 理想输入测试；厂商 PHY/DDR 为黑盒，不能等同真实视频链路验证。bit 路径、SHA-256、TD 结果及证据见验证记录。

本版未操作板卡、未写 SRAM/Flash、未推送分支，不进入 `release/`。P0 及开始时已有的本地修改均保留。旧 K1-only bit 没有本版新功能，不能混用验收。

## 历史稳定对照：2026-09-30 基础功能（短时板验）

截至 2026-09-30，用户确认 SC500CS 实时画面与 HDMI 显示正常，K1 模式选择正确，KEY2～KEY4 按下无反应，符合当前版本的设计。模式包括原彩、灰度、黑白边缘和画面同为原彩的预留 M3。安防报警、其余按键功能与长时间稳定性尚未验收。

该历史阶段的板验文件为 [xt_k1_only_20260930.bit](fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit)，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。它属于板级检查点，尚未进入 `release/`。旧版详见 [P1 教程](docs/P1_BASIC_USER_GUIDE.md)；最新状态见 [进度真源](md/05_progress.md) 和 [板级验收卡](md/09_board_acceptance.md)。

## 从哪里开始

- 已验证可上板的 P0 工程：`fpga/p0_baseline/td_project/camera_to_dsi_display.al`
- 已验证的 P0 下载文件：`release/p0_baseline/p0_camera_to_dsi_display.bit`
- 赛题二唯一正式开发工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`
- 当前风格化候选 bit：路径及哈希见 `md/10_stylization_validation.md`
- 已短时板验的历史基础功能 bit：`fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`
- 自定义 RTL：`fpga/rtl/app/`
- 仿真：`fpga/sim/`
- 项目记忆与接口真源：`md/`
- 历史板卡、下载与交接参考：`docs/`

## 历史板级事实与当前验证边界

P0 已在 PH1P35MDG324 + SC500CS + HDMI 实际硬件上完成 JTAG `PROGRAM_SRAM` 下载与短时实时画面验证。正式开发位于 `fpga/xt_vision`；历史 K1-only 基础功能获得用户短时板级确认，当时 Questa 回归 12/12 通过，TD 布线 setup WNS +6 ps、hold WNS +20 ps。以上不适用于新风格化 bit；本版尚待实物拨码极性、逐档画面、切换与长期稳定性验证，不能作为最终发布成品。

TD 工程和下载文件均位于纯英文路径下。不要从 `工程/` 这类历史归档目录启动 TangDynasty；它们只保留为历史资料。
