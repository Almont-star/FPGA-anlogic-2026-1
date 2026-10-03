# FPGA 工程入口

> 2026-10-02 当前为 [`p2_lower_resource`](p2_lower_resource/README.md) 风格修复＋资源优化候选，独立分支 `opt/p2_lower_resource_20261002`。Icarus24/24、布线后Slice66.70%、bit/哈希和验证边界见 [`本轮记录`](../md/12_stylefix_lower_resource_validation.md)。本轮未上板；旧工程仅作对照。

| 目录 | 作用 | 是否可以直接下载 |
| --- | --- | --- |
| `p0_baseline/` | 官方 SC500CS MIPI → HDMI 720P 基线；已在板上验证 | 可以，使用 `release/p0_baseline/` 中的 bit |
| `p2_lower_resource/` | 本轮唯一优化工程，包含独立RTL、官方源副本、仿真和构建脚本 | 候选在 `release/p2_lower_resource/`，全部真实板验待执行 |
| `xt_vision/` | 旧风格化/增强工程，只读对照；历史K1-only曾短时板验 | 旧bit身份见历史验证记录，不与本轮混用 |
| `rtl/` | 旧自定义模块，只读对照 | 由旧 `xt_vision` 引用，不是本轮代码入口 |
| `sim/` | 旧定向测试，只读对照 | 本轮测试在 `p2_lower_resource/sim/` |
| `constraints/` | 项目级候选约束与说明 | 写入正式工程前需板卡复核 |

所有要在 TangDynasty 中打开的 `.al` 文件均位于本目录之下的英文路径。

当前操作见 [`P2教程`](../docs/P2_STYLIZATION_USER_GUIDE.md)，当前资源/哈希见 [`本轮验证`](../md/12_stylefix_lower_resource_validation.md)。用户指定的release路径不代表板验签核；P0不作为功能开发位置。本轮不操作板卡。
