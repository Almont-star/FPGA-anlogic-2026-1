# 当前工程入口（2026-10-24）

本次 main 检查点：**除ai内容均已完成**。最新工程见 [L04 AE56](experiments/20261024_video_extensions_L04/README.md)，正式构建入口为该目录 integration/build_video.ps1，已板测 bit 位于 delivery/L04_r4_AE56/。AI 板程序不替换。下方旧工程介绍作为历史资料保留，不代表当前入口。

# FPGA 工程入口

2026-10-20当前正式源码已迁入用户确认画质改善的SC500 20。TD入口仍为`xt_vision/td_project/camera_to_dsi_display.al`，上板使用[20 bit](../bitstream_archive/test_versions/sc500_quality_20261019/20_sc500_mild_raw_denoise.bit)。版本、验证和回退以[26号检查点](../md/26_sc500_20_board_checkpoint.md)为准；下方旧基础版表格是历史参考。

| 目录 | 作用 | 是否可以直接下载 |
| --- | --- | --- |
| `p0_baseline/` | 官方 SC500CS MIPI → HDMI 720P 基线；已在板上验证 | 可以，使用 `release/p0_baseline/` 中的 bit |
| `xt_vision/` | 赛题二唯一正式开发工程；K1 模式切换已短时上板 | 可用 `board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit` 做 JTAG `PROGRAM_SRAM` 测试；尚非最终 release |
| `rtl/` | 自定义灰度、边缘、红色目标、告警与 OSD 模块 | 由 `xt_vision` 引用 |
| `sim/` | 自定义模块定向仿真 testbench | 离线验证 |
| `constraints/` | 项目级候选约束与说明 | 写入正式工程前需板卡复核 |

所有要在 TangDynasty 中打开的 `.al` 文件均位于本目录之下的英文路径。

当前使用说明、SHA-256、模式表与验收边界见 [`docs/P1_BASIC_USER_GUIDE.md`](../docs/P1_BASIC_USER_GUIDE.md)。`p0_baseline/` 不作为赛题二功能开发位置。
