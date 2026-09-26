# 06 Changelog — 变更记录

## 2026-09-26 — ModelSim 仿真环境与全量 testbench 通过

- 建立 ModelSim ASE 10.5b 仿真流程：`fpga/sim/run_sim.bat`（一键重新编译 + 逐个运行 12 个 tb + 汇总结果到 `sim_results.txt`）、工程 `fpga/sim/xt_vision_sim.mpf`。
- 26 个文件（14 RTL + 12 tb）编译 0 错误；**12 个 testbench 全部通过**。
- 修复 6 个 testbench 的时序/语法问题（**RTL 未改动**）：连续位选非法语法（`tb_gray_96`、`tb_video_mode_mux_96`）、单周期脉冲未锁存（`tb_target_stats_96`、`tb_xt_video_pipeline_96`）、检查点早于流水延迟（`tb_video_mode_mux_96`、`tb_key_control`）、驱动信号与采样沿同 delta 竞态（`tb_alert_control`）。
- 新增 `fpga/sim/.gitignore`，排除 `work/`、`*.mpf`、`*.mti`、`*.log`、`sim_results.txt` 与 `_backup_tb_before_fix/` 等仿真产物。
- 影响：`07_testplan.md` 中「自定义模块编译与仿真」一步已可签核；下一步为 TD 综合与布局布线。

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
