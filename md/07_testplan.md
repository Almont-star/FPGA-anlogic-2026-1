# 07 Test Plan — 验证真源

| 项目 | 对应 testbench | 预期 |
|---|---|---|
| 灰度转换 | `tb_gray_96` | 四个 RGB 像素独立得到预期灰度 |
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

### 静态检查（2026-09-22）

- 已完成：同步复位敏感表检查、OSD 源码中无 `/` 或 `%`、TD 工程文件列表包含新增 RTL。

### 仿真环境（2026-09-26）

- 仿真器：ModelSim ASE 10.5b（Intel FPGA Edition），路径 `C:\intelFPGA\18.1\modelsim_ase`。
- 仿真入口：`fpga/sim/run_sim.bat`；每次运行重新编译并逐个执行 12 个 testbench，汇总写入 `fpga/sim/sim_results.txt`。
- 已建立 ModelSim 工程 `fpga/sim/xt_vision_sim.mpf`（26 个文件：14 个 RTL + 12 个 tb）。
- 说明：`xt_params.vh` 为 `` `include `` 头文件，不入工程文件列表；ModelSim 自动在源文件所在目录解析 include，无需额外配置 include 路径。

### 首轮仿真结果（2026-09-26）

- 编译：26 个文件，0 错误、0 警告。
- 结果：**12 个 testbench 全部 PASS**。
- 修复记录（均为 testbench 侧问题，RTL 未改动）：
  1. `tb_gray_96` / `tb_video_mode_mux_96`：连续位选 `[95:72][23:16]` 在 Verilog 与 SystemVerilog 中均非法，展开为单个位选。
  2. `tb_key_control`：消抖需 3 次采样，且 negedge 检查先于同拍 posedge 生效，等待拍数由 2 改为 4。
  3. `tb_video_mode_mux_96`：检查点早于两级流水延迟，`I_tuser` 多保持一拍并等待 3 拍。
  4. `tb_target_stats_96` / `tb_xt_video_pipeline_96`：`O_frame_done` / `O_target_valid` 为单周期脉冲，改用 `seen_done` / `seen_hit` 锁存后再判定。
  5. `tb_alert_control`：`clear` 在采样时钟沿同一 delta 内被拉低，DUT 观察不到，改为保持整周期后在 negedge 释放。
- 备份：修复前的 tb 原件保存在 `fpga/sim/_backup_tb_before_fix/`。

### 未完成

- TD 综合、布局布线、时序签核与 JTAG `PROGRAM_SRAM` 上板验收。
- `vision_app_top` 的 ISP 侧完整例化收敛（`TODO(阶段3)`）。