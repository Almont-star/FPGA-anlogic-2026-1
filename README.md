# FPGA Anlogic 2026：团队工作区

这是“星瞳实时视觉系统”的唯一 Git 入口。复现当前赛题二基础功能请先阅读 [P1 使用教程](docs/P1_BASIC_USER_GUIDE.md)；[P0 快速开始](docs/QUICK_START.md)保留为历史基线参考。赛题要求以 [md/00_requirements.md](md/00_requirements.md) 为准。

## 赛题二当前基线：基础功能完成（短时板验）

截至 2026-09-30，用户确认 SC500CS 实时画面与 HDMI 显示正常，K1 模式选择正确，KEY2～KEY4 按下无反应，符合当前版本的设计。模式包括原彩、灰度、黑白边缘和画面同为原彩的预留 M3。安防报警、其余按键功能与长时间稳定性尚未验收。

本阶段唯一推荐测试文件为 [xt_k1_only_20260930.bit](fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit)，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。它属于板级检查点，尚未进入 `release/`。请从 [详细使用教程与阶段计划](docs/P1_BASIC_USER_GUIDE.md) 开始，再查看 [进度真源](md/05_progress.md) 和 [板级验收卡](md/09_board_acceptance.md)。

## 从哪里开始

- 已验证可上板的 P0 工程：`fpga/p0_baseline/td_project/camera_to_dsi_display.al`
- 已验证的 P0 下载文件：`release/p0_baseline/p0_camera_to_dsi_display.bit`
- 赛题二唯一正式开发工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`
- 当前赛题二基础功能 bit：`fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`
- 自定义 RTL：`fpga/rtl/app/`
- 仿真：`fpga/sim/`
- 项目记忆与接口真源：`md/`
- 历史板卡、下载与交接参考：`docs/`

## 当前真实状态

P0 已在 PH1P35MDG324 + SC500CS + HDMI 实际硬件上完成 JTAG `PROGRAM_SRAM` 下载与短时实时画面验证。正式开发位于 `fpga/xt_vision`；当前 K1-only 基础功能也获得用户短时板级确认，Questa 回归 12/12 通过，TD 布线 setup WNS +6 ps、hold WNS +20 ps。完整赛题与稳定性验收仍未签核，不能作为最终发布成品。

TD 工程和下载文件均位于纯英文路径下。不要从 `工程/` 这类历史归档目录启动 TangDynasty；它们只保留为历史资料。
