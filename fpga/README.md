# FPGA 工程入口

> 2026-10-01 当前源码为 `wangyao` 风格化/增强候选。新用法见 [`P2教程`](../docs/P2_STYLIZATION_USER_GUIDE.md)，本次Icarus18/18、正式TD结果、候选bit与SHA-256见 [`验证记录`](../md/10_stylization_validation.md)。下表的K1-only为历史短时板验对照，不含K2/SW1/SW4新功能。当前候选尚未上板。

| 目录 | 作用 | 是否可以直接下载 |
| --- | --- | --- |
| `p0_baseline/` | 官方 SC500CS MIPI → HDMI 720P 基线；已在板上验证 | 可以，使用 `release/p0_baseline/` 中的 bit |
| `xt_vision/` | 赛题二唯一正式开发工程；K1 模式切换已短时上板 | 可用 `board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit` 做 JTAG `PROGRAM_SRAM` 测试；尚非最终 release |
| `rtl/` | 自定义灰度、边缘、红色目标、告警与 OSD 模块 | 由 `xt_vision` 引用 |
| `sim/` | 自定义模块定向仿真 testbench | 离线验证 |
| `constraints/` | 项目级候选约束与说明 | 写入正式工程前需板卡复核 |

所有要在 TangDynasty 中打开的 `.al` 文件均位于本目录之下的英文路径。

当前使用说明、SHA-256、模式表与验收边界见 [`docs/P1_BASIC_USER_GUIDE.md`](../docs/P1_BASIC_USER_GUIDE.md)。`p0_baseline/` 不作为赛题二功能开发位置。
