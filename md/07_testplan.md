# 07 Test Plan — 验证真源

| 项目 | 对应 testbench | 预期 |
|---|---|---|
| 灰度转换 | `tb_gray_96.v` | 四个 RGB 像素独立得到预期灰度 |
| 模式多路选择 | `tb_video_mode_mux_96.v` | raw/gray/edge 在帧首切换，无半帧 |
| 红色掩码 | `tb_red_mask.v` | 三档阈值分别命中/不命中 |
| 目标统计 | `tb_target_stats_96.v` | 小尺寸帧上像素数、边界框、最小面积正确 |
| 按键/模式 | `tb_key_control.v`、`tb_mode_control.v` | 消抖单脉冲、帧首提交 |
| 运动/报警 | `tb_motion_intrusion.v`、`tb_alert_control.v` | ROI 外不报警、ROI 内位移报警、clear 清除 |
| 流集成 | `tb_xt_video_pipeline_96.v` | 检测元数据与处理流时序一致 |
| CDC | `tb_frame_metadata_cdc.v` | 快照完整，无坐标/计数撕裂 |
| OSD | `tb_xt_osd_overlay.v` | ROI/目标框/状态颜色与坐标对齐 |
| 顶层 | `tb_vision_app_top.v` | 控制、处理、CDC、OSD 集成无异常 |

## TD 与上板顺序

1. 自定义模块编译与仿真。
2. xt_vision 综合。
3. 布局布线、时序报告正裕量。
4. JTAG `PROGRAM_SRAM` 下载。
5. 观察连续画面、帧级模式切换、OSD、目标框与报警重复触发。

未完成签核的产物不得放入 `release/`。

## 本轮执行记录

- 已完成：静态检查同步复位敏感表、OSD 源码中无 `/` 或 `%`、TD 工程文件列表包含新增 RTL。
- 未完成：TD 仿真、综合、布局布线、时序与上板。当前机器未发现 `iverilog`/`verilator`，不得声称 testbench 已运行通过。
