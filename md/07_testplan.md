# 07 Test Plan — 验证真源

> 当前是2026-10-02 `opt/p2_lower_resource_20261002`，测试入口 `fpga/p2_lower_resource/sim/run_iverilog.ps1`，实际Icarus **24/24 PASS**。资源/哈希/完整证据见 `12_stylefix_lower_resource_validation.md`。当前未执行Questa；RAM为行为替身、wrapper为理想输入/厂商黑盒，不等于物理视频链路验证。

## 当前实际执行（2026-10-02）

| 新增测试/阶段 | 实际结果 |
|---|---|
| HDMI精确缩放 | 两帧720p、四DEBUG_MODE、十个数字/计数回绕/32项查表逐拍新旧一致 |
| 原divider特征 | 原门级870请求与数学商一致，50级/49周期偏移 |
| AWB gain | 2346有效结果与原门级/数学模型一致，饱和/连续/空拍/在途复位 |
| AWB整链 | 新旧AWB四帧1280×6、四lane、7728有效拍/增益更新一致；RAM行为替身 |
| 行缓冲缩深 | 两帧1280×720共460800拍、1920宽三小帧17280拍，与2048深参考一致；RAM行为替身 |
| 低动态风格 | 0～255穷举＋32/64/80/96定向场景，验证S2/S5可分区、S3不中间调全黑、S4跨多个色档 |
| 目标统计等价 | 冻结旧实现，80帧、2,825次检查，随机mask/SOF空拍/valid气泡/ROI边界逐拍一致 |
| 最终冻结源回归 | 全部 **24/24**；日志/编译警告在 `release/p2_lower_resource/validation/sim/` |
| 实际TD | 综合/布局/布线/bitgen完成，最终setup+195ps、hold+20ps、TNS0、0违例、STA95.57%，原告警未关闭 |

开发中复位语义失败已按厂商门级追踪修正；ERAM加密/空模型的全X被严格断言拒绝后改用明确行为替身，没有放宽已知像素断言。新bit的实物画面/稳定性全部待验。

| 项目 | 对应 testbench | 预期 |
|---|---|---|
| 灰度转换 | `tb_gray_96.v` | 四个 RGB 像素独立得到预期灰度 |
| 模式多路选择/M3 | `tb_video_mode_mux_96.v` | M0/M1/M2/M3帧首提交，M3灰度＋红色mask绿色填充，固定延迟 |
| 红色掩码 | `tb_red_mask.v` | 三档阈值分别命中/不命中 |
| 目标统计 | `tb_target_stats_96.v`、`tb_target_stats_equivalence.v` | 全局/ROI数与边界、最终行发布；空SOF复位；新旧随机逐拍等价 |
| 按键/模式 | `tb_key_control.v`、`tb_mode_control.v` | 消抖单脉冲、K1四档清S、K2六档回M0、帧首、K1优先，K3/K4不动作/不布防 |
| 按键组 | `tb_key_bank_router.v` | 四键互斥路由到显示/备用组，复位清脉冲 |
| 拨码 | `tb_switch_control.v` | 两级同步、稳定过滤，抖动不错误切换，两个开关独立 |
| 六档风格 | `tb_style_map_96.v` | 8个输入选择码×256组×4lane；另覆盖实机低动态输入，防止剪影/双色全暗、海报压黑、伪彩挤档 |
| 对比度增强 | `tb_contrast_enhance_96.v` | 全256通道值×12通道，饱和不回绕、SOF空拍、帧中请求保持、旁路及标志同延迟 |
| 运动/报警 | `tb_motion_intrusion.v`、`tb_alert_control.v` | 独立模块仍验证 ROI 红像素连续 3 帧报警、离开/撤防解除与计数；当前顶层不布防 |
| 流集成 | `tb_xt_video_pipeline_96.v`、`tb_display_stream_96.v` | 三层处理流scoreboard、紧邻SOF/气泡/帧中请求、增强前掩码与增强后底图对齐 |
| CDC | `tb_frame_metadata_cdc.v` | 快照完整，无坐标/计数撕裂 |
| OSD | `tb_xt_osd_overlay.v` | 状态快照包含S/E/B，字符像素存在、完整计数、Logo区域不遮挡 |
| 可复用集成边界 | `tb_vision_app_top.v` | K1/K2/SW1/SW4、处理流、77位CDC快照，持续撤防 |
| 正式wrapper调用链 | `tb_design_top_wrapper_controls.v` | 实际wrapper＋isp_top＋app＋96转128；理想时钟/AWB注入，K1四档/K2六档/备用四键/长按换组/SW4、完整1280×720帧及真实CDC；厂商块黑盒 |

## 上一风格版实际执行（2026-10-01历史）

| 阶段 | 实际结果 | 日志（相对仓库根） |
|---|---|---|
| M3与原测试 | Icarus12/12 PASS | `fpga/sim/work/stage1_regression.log` |
| K2风格/SW1路由 | Icarus15/15 PASS | `fpga/sim/work/stage2_regression.log` |
| SW4增强/流scoreboard | Icarus17/17 PASS | `fpga/sim/work/stage3_regression.log` |
| 真实wrapper新增 | 正式wrapper测试PASS，累计18项 | `fpga/sim/work/formal_wrapper_regression.log` |
| 空SOF统计缺陷复现 | 修改前定向断言FAIL（预期复现） | `fpga/sim/work/sof_repro.log` |
| 修复后最终源码 | Icarus18/18 PASS | `fpga/sim/work/final_sof_fixed_regression.log` |
| TD完成后交付复跑 | Icarus18/18 PASS | `fpga/sim/work/handoff_regression.log` |

便携Icarus14位于本机任务工作目录，不要求系统全局安装。`run_iverilog.ps1` 包含全部18项；正式wrapper使用 `-i` 容许未定义厂商模块，只验证真实自定义逻辑连接。现有 `isp_top.I_tdest` 悬空警告保留，不记为0 warnings。Questa入口准备17个app/ref测试，排除依赖Icarus黑盒行为的正式wrapper测试；本机许可证不可用，没有本次Questa运行证据。

TD6.2.178840正式r3完成，setup +2 ps、hold +20 ps、TNS0、0违例，STA96.17%。时序余量极小且覆盖率非100%，I2C/DDR/异步输入约束核查仍保留，不能据此签核长期稳定性。

## TD 与上板顺序

1. 自定义模块编译与仿真。
2. 当前本轮p2_lower_resource唯一工程综合；旧xt_vision只读对照。
3. 布局布线、时序报告正裕量。
4. 本轮代理不操作板卡；用户亲自核对板卡/器件/bit哈希后，如要板验只用JTAG `PROGRAM_SRAM`；禁止Flash。
5. 用户按 `md/09_board_acceptance.md` 当前风格化章节验收；如链路异常再用历史P0作对照。旧候选不能验证新功能，全部当前逐档画面与5/30分钟运行待用户证据。

默认未签核产物不放release；2026-10-02用户明确指定 `release/p2_lower_resource` 归档待验候选是路径例外，不代表板验签核。本轮代理不操作板卡。

## 历史执行记录（不适用于新bit）

- 2026-09-30 K1-only 源码：`mode_control` 保留 K1 模式状态机和帧首提交，KEY2/3/4 不再改变布防、计数或阈值；`tb_mode_control` 分别施加三个按键并检查无动作，`tb_vision_app_top` 检查撤防、默认阈值、K1 模式与 CDC 元数据。Questa Starter 2024.3 全量编译 0 errors/0 warnings，12/12 通过。正式 TD 重跑综合、布局、布线和 bitgen：setup +6 ps、hold +20 ps、TNS 0、0 违例端点，STA coverage 96.12%。用户板级反馈 K1 选择正确，KEY2/3/4 无反应；本次没有下载日志或逐次状态行记录。
- 2026-09-23 用户板级反馈：18:55 的 P1 bit 实时画面和 KEY1 数字切换正常，但红色物体在 M1/M2 仍呈红色，灰度/边缘未通过。针对 AWB 帧首与有效像素错开的情形补定向测试，原 RTL 失败，修复后 Questa 全量 12/12 通过（vlog 0 errors、0 warnings）；TD 正式工程重新路由 setup +3 ps、hold +20 ps，并生成独立候选 bit。下一步由用户上板核实画面模式，当前不计为板级通过。
- 已完成：静态检查同步复位敏感表、OSD 源码中无 `/` 或 `%`、TD 工程文件列表包含新增 RTL；Questa Starter 2024.3 全量编译 0 errors、0 warnings。
- 行为仿真实际通过（12/12）：`tb_alert_control` 50 ns、`tb_gray_96` 35 ns、`tb_red_mask` 25 ns、`tb_video_mode_mux_96` 36 ns、`tb_target_stats_96` 100 ns、`tb_key_control` 95 ns、`tb_mode_control` 70 ns、`tb_motion_intrusion` 50 ns、`tb_frame_metadata_cdc` 91 ns、`tb_xt_osd_overlay` 65 ns、`tb_xt_video_pipeline_96` 60 ns、`tb_vision_app_top` 105 ns。
- 测试平台时序复核：对同步 RTL 统一在下降沿施加激励，并在上升沿非阻塞赋值稳定后检查；帧完成信号按单周期脉冲验证。该修复只改变 testbench，未修改应用 RTL。
- 2026-09-23 当时已完成 TD 综合、布局布线与正裕量时序检查；当时 JTAG `PROGRAM_SRAM` 因下载器 USB 打开失败而未完成。之后用户已报告 K1-only bit 短时上板符合模式与按键预期，详见本节首条；BitWriter 成功日志和完整板级签核仍未收到，严禁 Flash 写入。
- 下一版：2026-09-23 Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings；TD 6.2.178840 重新完成综合、布局、路由和 bitgen，setup +5 ps / hold +20 ps，TNS 0、0 FEP，STA coverage 96.13%。`xt_video_pipeline_96`、`target_stats_96`、`motion_intrusion`、`alert_control`、`frame_metadata_cdc` 和 `xt_osd_overlay` 均在正式工程 elaboration 中出现。`check_timing` 仍有原工程时钟/DDR IP 警告及被异步时钟组覆盖的 FIFO `set_max_delay`，保留风险记录。用户明确要求自己操作板级，本任务不下载 bit。
