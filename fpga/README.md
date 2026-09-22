# FPGA 工程入口

| 目录 | 作用 | 是否可以直接下载 |
| --- | --- | --- |
| `p0_baseline/` | 官方 SC500CS MIPI → HDMI 720P 基线；已在板上验证 | 可以，使用 `release/p0_baseline/` 中的 bit |
| `xt_vision/` | P1/P2 正式工程，基于官方 OSD 工程 | 不可以，最终时序尚未签核 |
| `rtl/` | 自定义灰度、边缘、红色目标、告警与 OSD 模块 | 由 `xt_vision` 引用 |
| `sim/` | 自定义模块定向仿真 testbench | 离线验证 |
| `constraints/` | 项目级候选约束与说明 | 写入正式工程前需板卡复核 |

所有要在 TangDynasty 中打开的 `.al` 文件均位于本目录之下的英文路径。
