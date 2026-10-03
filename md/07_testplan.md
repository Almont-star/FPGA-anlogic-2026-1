# 07 Test Plan — 验证真源

| 项目 | 对应 testbench | 预期 |
|---|---|---|
| 灰度转换 | `tb_gray_96.v` | 四个 RGB 像素独立得到预期灰度 |
| 模式多路选择 | `tb_video_mode_mux_96.v` | raw/gray/edge 在帧首切换，无半帧 |
| 红色掩码 | `tb_red_mask.v` | 三档阈值分别命中/不命中 |
| 目标统计 | `tb_target_stats_96.v` | 小尺寸帧上全局/ROI 像素数、ROI 边界、框跨入但 ROI 内无像素、最后一行帧完成正确 |
| 按键/模式 | `tb_key_control.v`、`tb_mode_control.v` | 消抖单脉冲、K1 帧首提交、KEY2/3/4 无系统动作 |
| 运动/报警 | `tb_motion_intrusion.v`、`tb_alert_control.v` | 独立模块仍验证 ROI 红像素连续 3 帧报警、离开/撤防解除与计数；当前顶层不布防 |
| 流集成 | `tb_xt_video_pipeline_96.v` | 检测元数据与处理流时序一致 |
| CDC | `tb_frame_metadata_cdc.v` | 快照完整，无坐标/计数撕裂 |
| OSD | `tb_xt_osd_overlay.v` | ROI/目标框/状态颜色与坐标对齐 |
| 亮度左右对照 | `tb_brightness_compare.v` | 左半原样、中央白线、右半亮度曲线与黑白端点正确 |
| 顶层 | `tb_vision_app_top.v` | K1 模式、视频流、CDC 快照及 KEY2/3/4 暂停后的撤防状态符合预期 |

## TD 与上板顺序

1. 自定义模块编译与仿真。
2. xt_vision 综合。
3. 布局布线、时序报告正裕量。
4. 用户亲自核对板卡连接和器件识别，再选择对应候选 bit 做 JTAG `PROGRAM_SRAM`；禁止 Flash。
5. 用户按 `md/09_board_acceptance.md` 先确认 P0 基线，再验 P1 新版功能和 30 分钟运行；旧候选仅供异常时对照，并提供记录。

未完成签核的产物不得放入 `release/`。

## 本轮执行记录

- 2026-10-03 亮度诊断独立分支：新增 HDMI 左右对照 RTL 和 `tb_brightness_compare`，Questa Starter 2024.3 全量 13/13 通过，编译 0 errors/0 warnings。TD 完成综合、布局、布线、bitgen，setup +40 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.13%。候选 bit SHA-256 `3B5B5430AA69966B1732F8D99F6C5981B40A042B13EEC0AB5F4050E3ABC39294`；尚未写板。由用户按检查点 README 在 M0 固定光照下拍摄同帧左右比较；结果不能用仿真替代。
- 2026-09-30 K1-only 源码：`mode_control` 保留 K1 模式状态机和帧首提交，KEY2/3/4 不再改变布防、计数或阈值；`tb_mode_control` 分别施加三个按键并检查无动作，`tb_vision_app_top` 检查撤防、默认阈值、K1 模式与 CDC 元数据。Questa Starter 2024.3 全量编译 0 errors/0 warnings，12/12 通过。正式 TD 重跑综合、布局、布线和 bitgen：setup +6 ps、hold +20 ps、TNS 0、0 违例端点，STA coverage 96.12%。用户板级反馈 K1 选择正确，KEY2/3/4 无反应；本次没有下载日志或逐次状态行记录。
- 2026-09-23 用户板级反馈：18:55 的 P1 bit 实时画面和 KEY1 数字切换正常，但红色物体在 M1/M2 仍呈红色，灰度/边缘未通过。针对 AWB 帧首与有效像素错开的情形补定向测试，原 RTL 失败，修复后 Questa 全量 12/12 通过（vlog 0 errors、0 warnings）；TD 正式工程重新路由 setup +3 ps、hold +20 ps，并生成独立候选 bit。下一步由用户上板核实画面模式，当前不计为板级通过。
- 已完成：静态检查同步复位敏感表、OSD 源码中无 `/` 或 `%`、TD 工程文件列表包含新增 RTL；Questa Starter 2024.3 全量编译 0 errors、0 warnings。
- 行为仿真实际通过（12/12）：`tb_alert_control` 50 ns、`tb_gray_96` 35 ns、`tb_red_mask` 25 ns、`tb_video_mode_mux_96` 36 ns、`tb_target_stats_96` 100 ns、`tb_key_control` 95 ns、`tb_mode_control` 70 ns、`tb_motion_intrusion` 50 ns、`tb_frame_metadata_cdc` 91 ns、`tb_xt_osd_overlay` 65 ns、`tb_xt_video_pipeline_96` 60 ns、`tb_vision_app_top` 105 ns。
- 测试平台时序复核：对同步 RTL 统一在下降沿施加激励，并在上升沿非阻塞赋值稳定后检查；帧完成信号按单周期脉冲验证。该修复只改变 testbench，未修改应用 RTL。
- 2026-09-23 当时已完成 TD 综合、布局布线与正裕量时序检查；当时 JTAG `PROGRAM_SRAM` 因下载器 USB 打开失败而未完成。之后用户已报告 K1-only bit 短时上板符合模式与按键预期，详见本节首条；BitWriter 成功日志和完整板级签核仍未收到，严禁 Flash 写入。
- 下一版：2026-09-23 Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings；TD 6.2.178840 重新完成综合、布局、路由和 bitgen，setup +5 ps / hold +20 ps，TNS 0、0 FEP，STA coverage 96.13%。`xt_video_pipeline_96`、`target_stats_96`、`motion_intrusion`、`alert_control`、`frame_metadata_cdc` 和 `xt_osd_overlay` 均在正式工程 elaboration 中出现。`check_timing` 仍有原工程时钟/DDR IP 警告及被异步时钟组覆盖的 FIFO `set_max_delay`，保留风险记录。用户明确要求自己操作板级，本任务不下载 bit。
