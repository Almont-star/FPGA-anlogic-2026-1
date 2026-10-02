# 10：2026-10-01 风格化/增强候选实际验证记录

## 1. 身份与边界

- 仓库：`C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1`。
- 用户指定独立分支：`wangyao`；起点/结束时HEAD：`fb3279864e116e03bdab284d085b3e152f7aaff2`。代码与文档仍为本地未提交工作树，不宣称单凭该提交就能复现新bit。
- 唯一正式TD工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`；正式顶层 `design_top_wrapper`，器件PH1P35MDG324、speed3。真实调用链为 `design_top_wrapper → isp_top → xt_video_pipeline_96 → contrast_enhance_96 / video_mode_mux_96`；`vision_app_top`仍未被wrapper例化。
- 功能：M3灰度＋红色像素绿色填充；K2六档S0～S5；SW1四键显示/备用事件路由；SW4逐RGB通道饱和对比度增强。操作与效果详见 `docs/P2_STYLIZATION_USER_GUIDE.md`。
- 不增加外设/AI，不恢复报警，不操作板卡，不写SRAM/Flash，不推送main或其他分支；候选不进入release。本文全部板级结论为待验。

## 2. 唯一交付候选bit

```text
C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1\fpga\xt_vision\board_checkpoints\20261001_stylization\xt_styles_20261001.bit
```

SHA-256：

```text
CE676E00B1D003445E3FBE2BD72AF747A54E4BDF12538E2183DF9F3ED76B7B18
```

大小 **1,789,539 bytes**。原始生成文件为：

```text
fpga/xt_vision/td_project/style_20261001_r3/phy_1/camera_to_dsi_display.bit
```

复制后完整哈希一致。正式.al的compress=on已传给TD；TD同时生成压缩副本，但本次只把标准 `camera_to_dsi_display.bit` 重命名为上述候选文件，避免混用。旧K1-only、调通脚本时的r2及任何历史Runs中的bit都不是本次交付文件。

检查点目录保留 `SHA256SUMS.txt`、`source_manifest.json`、`handoff_audit.json`、`formal_project_hash.json`、TD报告和分段/最终仿真日志。

## 3. 本次实际仿真（不是历史Questa结果）

工具：**Icarus Verilog 14.0 (devel)**，便携目录：

```text
C:\Users\Administrator\Documents\Codex\2026-09-30\w\work\fpga_task_20261001\icarus\bin
```

本机历史Questa环境不存在，旧ModelSim无有效许可证。本次没有Questa通过证据。`run_questa.ps1`准备17个app/ref测试，不包含依赖Icarus `-i` 黑盒行为的正式wrapper用例；三个PowerShell入口均通过语法解析检查，但不把语法检查当作Questa执行。

| 阶段 | 实际结果 | 原始日志（相对仓库根） |
|---|---|---|
| M3最小实现 | 12/12 PASS | `fpga/sim/work/stage1_regression.log` |
| 风格、按键组与拨码 | 15/15 PASS | `fpga/sim/work/stage2_regression.log` |
| 增强与逐拍scoreboard | 17/17 PASS | `fpga/sim/work/stage3_regression.log` |
| 正式wrapper调用链 | 新增测试PASS，总数18 | `fpga/sim/work/formal_wrapper_regression.log` |
| 统计空SOF缺陷复现 | 修改前预期FAIL：`separate SOF did not reset frame row` | `fpga/sim/work/sof_repro.log` |
| 统计修复后的最终源码 | 18/18 PASS | `fpga/sim/work/final_sof_fixed_regression.log` |
| TD完成后交付复跑 | **18/18 PASS** | `fpga/sim/work/handoff_regression.log` |

最终测试清单：

```text
tb_alert_control                 PASS
tb_contrast_enhance_96            PASS
tb_design_top_wrapper_controls   PASS
tb_display_stream_96             PASS
tb_frame_metadata_cdc            PASS
tb_gray_96                       PASS
tb_key_bank_router               PASS
tb_key_control                   PASS
tb_mode_control                  PASS
tb_motion_intrusion              PASS
tb_red_mask                      PASS
tb_style_map_96                  PASS
tb_switch_control                PASS
tb_target_stats_96               PASS
tb_video_mode_mux_96             PASS
tb_vision_app_top                PASS
tb_xt_osd_overlay                PASS
tb_xt_video_pipeline_96          PASS
```

重点覆盖：8个风格选择码×256组×4lane、增强全256值×12通道及饱和边界、空SOF/帧中请求/紧邻帧/气泡、固定三层标志和像素对齐、原RGB红掩码不受增强影响、四键复用、长按换组不重触发、实际已应用的77位CDC和S/E/B字符。

正式wrapper用例编译实际 `design_top_wrapper.v`、`isp_top.v`、app/ref以及96转128模块，使用理想时钟和AWB流注入，完成原生1280×720帧及真实CDC连接。缺失厂商模块用Icarus `-i` 黑盒处理，**不模拟MIPI电气、厂商ISP前级、DDR带宽、HDMI输出或真实端到端延迟**。原 `isp_top.I_tdest` 悬空输入产生1条编译警告；本次没有声称0 warnings。报警模块的独立能力测试继续保留，但真实顶层始终armed=0，不能把独立模块PASS解释为恢复报警。

## 4. 本次正式TD构建

TD安装：`D:\Anlogic\TD_6.2.1_SP1_6.2.178.840`；日志版本 **Tang Dynasty v6.2.178840**。

构建脚本只从正式.al派生生成.prj，保留正式源列表、原ADC/SDC和DDR/FIFO IP约束，调用TD官方 `scripts/DefaultFlow.tcl`。生成脚本/构建独立放在 `style_20261001_r3`，不保存回写.al，不覆盖原Runs，不修改P0。保留原时钟周期/时序例外，没有为取得正裕量而放宽时钟或伪造false_path。

| 项目 | 实际r3结果 |
|---|---|
| 顶层 / 器件 / speed | design_top_wrapper / PH1P35MDG324 / 3 |
| 综合 / 布局 / 布线 / bitgen | 全部完成，流程结束标记存在，退出码0 |
| 最终setup WNS / TNS / 违例端点 | **+2 ps / 0 / 0** |
| 最终hold WNS / TNS / 违例端点 | **+20 ps / 0 / 0** |
| STA coverage | **96.17%**，slow/fast、setup/hold检查 |
| slices | **16862/21216（79.48%）** |
| LUT6 / slice reg | 14960 / 14278 |
| ERAM / DSP | 40 / 9 |
| MIPI_RX_BYTE_CLK域setup | +178 ps（59.995 MHz） |
| 最差时钟域setup | HDMI_PIXEL_CLK +2 ps（75.002 MHz），路径在原HDMI mixer |
| 时序报告生成时间 | 2026-10-01 21:42:49，Asia/Shanghai |

**这是极小的正时序余量，不是有充分裕量的最终发布版本。** 新功能不能用历史+6 ps报告代替；本次不宣称真实720p@60/长期稳定性已经验证。

原始报告位于构建 `phy_1/`，副本在检查点 `reports/`：`route.qor`、`final_timing.rpt`、`camera_to_dsi_display_phy.area`、`camera_to_dsi_display_chk.timing`、`camera_to_dsi_display_exception.timing`。检查点还保存综合/物理完整控制台日志与生成settings，便于核查实际约束和警告。

### 未关闭的警告与风险

- `check_timing`：1项原I2C无时钟驱动网络，2项悬空节点检查，7项DDR PLL/时钟频率核查；0非法约束、0组合环。
- 2条FIFO `set_max_delay -datapath_only` 部分/全部被原 `set_clock_groups` 忽略（见exception报告）；未修改这些既有约束，本轮不把忽略路径称为已闭合。
- 41项无input_delay、70项无output_delay，1项部分input_delay；包含新增SW1/SW4。机械输入已有两级同步＋稳定过滤，但没有伪造同步外设时序，也没有在本轮完成异步输入/CDC电气签核。
- 综合保留厂商未驱动脚/网络归零、RAM_STYLE回退AUTO、早期时钟查询不匹配等警告，完整日志已保留。新增关键模块已在正式elaboration中出现，不能据bitgen成功概括成“0 warnings”。
- 物理日志还明确给出2条 `PHY-5060 CRITICAL-WARNING`：既有 `O_cam_24m_syn_3` 与 `u_uicfgcs500/u_i2c/scl_clk` 网络同时驱动时钟和数据/控制脚；以及PLL连接IO/时钟缓冲分析警告。综合中DDR加密源的latch、异步set/reset警告保留，不修改受保护厂商实现。本轮日志统计为综合130条含WARNING消息、物理18条（包含2条CRITICAL-WARNING），不是“所有警告已消除”。
- 以上警告和+2 ps余量必须结合真实板验及后续约束复核处理；候选不进入release。

调通构建脚本的早期两次路径失败与r2探索运行未作为验收结果；r2没有本次最终统计SOF修复，也不是交付bit。只有本节r3属于最终源码的正式构建。

## 5. 保全与来源审计

- P0 `.al` 开始/结束SHA-256均为 `533E63AF6ACB25B3AE3DA249740469837D6FF35233074FF6A08EC49C988D0497`，没有修改P0源码或重建P0。
- 正式.al开始时已有用户本地路径及 `UsedInP&R` 属性变更：只追加5个RTL条目（CompileOrder66～70）。按字节去掉这5个新增条目后，哈希恢复为开始时 `75A1BFF14CEC478780F87B65850EB86F34E064370D1D6D88919D7A7B04AA6A10`，证明原有本地内容未被格式化/改写。
- 当前正式.al SHA-256 `5962DF5B3AD1AEFE176FAF5923E8F97EE3D8795EF3DE9D27EE905B1CFF3E2D39`。构建前记录214项源码/约束文件哈希，TD完成与交付审计时逐项一致。
- 原pin.adc完整前缀保持不变，只追加SW1/SW4。与本机历史Runs.area对比，原71项IO行的名称/方向/位置/标准保持一致，新报告73行，仅新增 `I_sw1 INPUT A4 LVCMOS33`、`I_sw4 INPUT D11 LVCMOS33`；这是映射对比，不把该历史Runs当作Sept30 bit身份。
- 拨码来源：`C:\Users\Administrator\Desktop\ai用fpga\临时分享包_HX1P35A_赛题二\02_硬件资料\HX1P35A开发板手册-HDL版2604.pdf`，PDF第20页（印刷页码21）写SW1 A4/SW4 D11，拨上1、拨下0；同资料 `03_项目规划与参考代码\外设验证\8_key_sw\key_sw.adc` 第6/9行确认管脚和LVCMOS33/PULLUP。本轮未采用该例程的其他引脚，仍保留原电气风险说明。
- 旧 `文档/00_安路TD_6.2.1环境指南.md` 开始时已删除，该删除状态保持，没有擅自恢复。开始时工作树补丁和哈希另存于本机任务工作目录；没有执行reset/checkout覆盖、staging、commit、push或下载器操作。
- `git diff --check`无空白错误；三个PowerShell脚本语法检查通过。最终候选bit复制后再次核对完整SHA-256。

## 6. 从仓库根复跑（仅离线）

```powershell
Set-Location 'C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1'

& .\fpga\sim\run_iverilog.ps1 `
  -IcarusBin 'C:\Users\Administrator\Documents\Codex\2026-09-30\w\work\fpga_task_20261001\icarus\bin' `
  -BuildDirectory "$PWD\fpga\sim\work\my_style_regression"

# 每次使用新BuildTag，脚本会拒绝覆盖已有目录；不调用BitWriter。
& .\fpga\scripts\build_td.ps1 `
  -TDHome 'D:\Anlogic\TD_6.2.1_SP1_6.2.178.840' `
  -BuildTag 'style_my_new_run'

Get-FileHash .\fpga\xt_vision\board_checkpoints\20261001_stylization\xt_styles_20261001.bit -Algorithm SHA256
```

重新构建受工具/实现结果影响，不要求生成相同bit哈希；新产物必须重新记录报告与哈希，不能冒充本次已归档候选。

## 7. 仍等待真实上板的结论

全部待验：相机实时画面与HDMI时序；SW1/SW4机械方向/电平可靠性；K1四档/K2六档画面；M3绿色填充像素对齐/误检；SW1备用组四键隔离；SW4增强观感和回到旁路；帧边界切换、OSD响应与DDR端到端延迟；5分钟/30分钟稳定性及光照/遮挡恢复。

由用户自行保存候选bit完整路径与哈希、PROGRAM_SRAM成功日志、各档M/S/E/B照片/视频与运行记录，再更新 `09_board_acceptance.md`。本任务没有替用户进行任何真实板级测试。
