# 06 Changelog — 变更记录

## 2026-09-22 — 文档真源和工程规范（本轮）

- 新增 `md/` 的九份项目记忆文件，建立赛题、架构、接口、约束、决策、进度、测试和风险真源。
- 明确 P0 只读、xt_vision 唯一正式开发工程、JTAG-only 验证策略。
- 影响：后续任何接口与状态变更必须同步更新 `02_interfaces.md` 与 `05_progress.md`。

## 2026-09-22 — RTL 参数化、CDC 与 OSD 重构（本轮）

- `key_control`、`mode_control`、`motion_intrusion`、`alert_control`、`target_stats_96`、`video_mode_mux_96` 改为同步低有效复位，并参数化图像/阈值/ROI/消抖/蜂鸣器设置。
- 新增 `frame_metadata_cdc`、`xt_status_formatter`、`vision_app_top`；OSD 改为仅使用 HDMI 时钟域快照，删除像素路径除法与取模。
- 新增七个缺失 testbench，并将目标统计 testbench 缩小为 8×4 帧。
- `xt_vision` wrapper 已接入 CDC/OSD；尚未 TD 编译和上板，禁止将该版本视为 release 成品。

## 2026-09-21 — P0 基础链路实测（历史）

- SC500CS MIPI 到 HDMI 经 BitWriter `PROGRAM_SRAM` 成功。
- 影响：P0 可做回归基线；不作为扩展功能开发或 Flash 固化依据。
