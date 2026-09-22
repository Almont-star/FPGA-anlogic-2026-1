# FPGA Anlogic 2026：团队工作区

这是“星瞳实时视觉系统”的唯一 Git 入口。首次接手请先阅读 [docs/QUICK_START.md](docs/QUICK_START.md)。

## 从哪里开始

- 已验证可上板的 P0 工程：`fpga/p0_baseline/td_project/camera_to_dsi_display.al`
- 已验证的 P0 下载文件：`release/p0_baseline/p0_camera_to_dsi_display.bit`
- P1/P2 正式开发工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`
- 自定义 RTL：`fpga/rtl/app/`
- 仿真：`fpga/sim/`
- 板卡、下载与交接说明：`docs/`

## 当前真实状态

P0 已在 PH1P35MDG324 + SC500CS + HDMI 实际硬件上完成 JTAG `PROGRAM_SRAM` 下载与实时画面验证。P1/P2 的代码和工程框架已在仓库中，但 `fpga/xt_vision` 的最终时序尚未签核，不能作为可下载成品。

TD 工程和下载文件均位于纯英文路径下。不要从 `工程/` 这类历史归档目录启动 TangDynasty；它们只保留到旧资料迁移完成为止。
