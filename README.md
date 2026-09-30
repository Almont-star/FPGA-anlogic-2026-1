# FPGA Anlogic 2026：团队工作区

这是“星瞳实时视觉系统”的唯一 Git 入口。首次接手请先阅读 [docs/QUICK_START.md](docs/QUICK_START.md)，并以 [md/00_requirements.md](md/00_requirements.md) 为项目真源。

## 2026-09-30 赛题二阶段进展

**基础功能已在板上看到画面：** 用户通过 JTAG `PROGRAM_SRAM` 测试 P1 模式修复候选，并提供照片，确认实时摄像头画面及原彩、灰度、黑白边缘画面可见。这是基础视频与模式切换的阶段成果，尚不是赛题二全部功能验收通过。

| 分支 | 内容 | 当前验证 |
|---|---|---|
| [codex/p1-basic-functions](https://github.com/Almont-star/FPGA-anlogic-2026-1/tree/codex/p1-basic-functions) | 保留上板时的源码和 [对应 bit](fpga/xt_vision/board_checkpoints/20260930_basic_video/README.md)，SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3` | 用户照片确认基础画面；改动前 Questa 12/12、TD 布线与时序完成 |
| [codex/k1-only-controls](https://github.com/Almont-star/FPGA-anlogic-2026-1/tree/codex/k1-only-controls) | 保留 K1 模式切换，暂停 KEY2/3/4 的布防、清计数和阈值操作；[板级检查点](fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/README.md) | 修改后 Questa 12/12，TD 布线 setup +6 ps、hold +20 ps；用户确认 K1 选择正确、其他三键无反应 |

旧 bit 曾出现 K1 首按画面无明显变化；新 K1-only bit 的选择行为已由用户确认正确，旧现象原因尚未查明。安防功能和长时间稳定性未验收。详细记录见 [进度](md/05_progress.md)、[变更日志](md/06_changelog.md)、[板级验收卡](md/09_board_acceptance.md)。GitHub 默认 `main` 的首页不会自动显示分支改动，请通过上面的分支链接查看当前阶段。

## 从哪里开始

- 已验证可上板的 P0 工程：`fpga/p0_baseline/td_project/camera_to_dsi_display.al`
- 已验证的 P0 下载文件：`release/p0_baseline/p0_camera_to_dsi_display.bit`
- 赛题二唯一正式开发工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`
- 自定义 RTL：`fpga/rtl/app/`
- 仿真：`fpga/sim/`
- 项目记忆与接口真源：`md/`
- 历史板卡、下载与交接参考：`docs/`

## 当前真实状态

P0 已在 PH1P35MDG324 + SC500CS + HDMI 实际硬件上完成 JTAG `PROGRAM_SRAM` 下载与短时实时画面验证。正式功能开发位于 `fpga/xt_vision`；P1 的基础画面和模式切换已有板级观察，完整上板验收尚未签核，不能作为可发布下载成品。

TD 工程和下载文件均位于纯英文路径下。不要从 `工程/` 这类历史归档目录启动 TangDynasty；它们只保留为历史资料。
