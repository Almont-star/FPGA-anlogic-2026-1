# 05 Progress — 当前状态

## 已完成

- P0：PH1P35MDG324 + SC500CS + HDMI 已完成一次 JTAG `PROGRAM_SRAM` 真实画面验证；此结论仅表示基础链路短时通过，不代表长期稳定性签核。
- 2026-09-23：用户报告从 `fpga/p0_baseline/td_project` 打开 TD 后再次成功验证 P0；本任务未操作板卡。实际 BitWriter 所选 bit 路径、下载日志及连续运行记录尚待用户提供，不能据此把 5 分钟/30 分钟稳定性标为通过。
- 仓库已将 P0、正式 xt_vision 工程、自定义 RTL、仿真和 release 分层。
- 赛题二资料、板卡与外设约束来源已记录。
- 自定义 RTL 已完成同步低有效复位、统一默认参数、帧级 CDC 邮箱和 HDMI 域 OSD 快照改造；候选模块已列入 `xt_vision` TD 工程。
- 新增灰度、模式、报警、流集成、CDC、OSD、app 顶层 testbench；目标统计 testbench 已改为小尺寸帧。
- 2026-09-23：Questa Starter 2024.3 已实际编译 app/ref RTL 和 12 个 testbench（0 errors、0 warnings），并完成全部 12 项行为仿真回归。所有用例均通过；其中 5 个初始断言失败均追溯为 testbench 与同步 RTL 的采样竞态或单周期帧完成脉冲检查过晚，已只修正 testbench 时序，未改动应用 RTL。
- 2026-09-23：正式 `xt_vision` 工程已由 Tang Dynasty 6.2.178840 完成综合、布局和路由；最终时序 setup WNS +13 ps / TNS 0 / 0 FEP，hold WNS +20 ps / TNS 0 / 0 FEP。候选 `camera_to_dsi_display.bit` 已生成。
- 2026-09-23：旧候选已单独保存在 `fpga/xt_vision/td_project/p1_preboard_20260923/`，bit SHA-256 为 `7462B45763B15C29C9E6B3991E3359E4B35008A170ECC702536D1FBE07D2621A`，连同旧时序、资源和 QoR 报告保留。新增 ROI 红色像素三帧确认的下一版 RTL、测试和 OSD 状态行；新版 Questa 全量回归 12/12 通过，vlog 0 errors、0 warnings。

## 进行中（本轮）

- 2026-09-30 K1-only 板级反馈：用户报告已测试 `xt_k1_only_20260930.bit` 候选，K1 模式选择现在正确，KEY2/3/4 按下没有可见反应，符合本分支目标。将此记为用户反馈的短时按键/模式板验通过；未收到这次的 BitWriter 下载日志、逐次 `M/A/P/C` 数值、照片或长时运行记录。旧 bit 的首按异常原因仍未定位，不能直接归因于此次禁用 KEY2/3/4。
- 2026-09-30 GitHub 检查点：`codex/p1-basic-functions` 的 `c8e5514` 保存当前用户照片确认的基础视频与 K1 原彩/灰度/黑白边缘切换，以及相同 SHA-256 的 bit。仅确认这些基础现象；K1 首按顺序、其他按键、安防及长时运行尚未通过。
- 2026-09-30 `codex/k1-only-controls` 单独生成 bit：保留 K1 请求模式和帧首提交，KEY2/3/4 不再改变布防、计数或阈值；固定默认阈值 P1、撤防 A0。Questa Starter 2024.3 编译 0 errors/0 warnings、全量 12/12 通过。正式 TD 6.2.178840 完成综合、布局、布线和 bitgen，setup +6 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.12%。文件在 `fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/`，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`；旧检查点保留在 `20260930_basic_video/`。
- 2026-09-30 接续板验准备：当前系统已枚举 `USB-JTAG Cable`（FTDI VID_0403/PID_6042，状态 OK），但尚未在 BitWriter 只读识别芯片。复核 `p1_modefix_20260923/camera_to_dsi_display.bit` 的 SHA-256 为 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`，与验收卡一致；独立时序报告为 setup +3 ps、hold +20 ps、STA coverage 96.12%。待用户亲自运行 JTAG `PROGRAM_SRAM` 并反馈灰度/边缘模式及安防验收结果。
- 2026-09-30 板级照片反馈：BitWriter 中选择了归档的模式修复候选，随后输出画面；用户观察原彩、灰度、黑白边缘画面可切换。用户报告 K1 首次按下无明显变化、再次按下才出现灰度，长按也未解决；原因待查，不能归因于短按未达到消抖门限。照片中固定青蓝色 ROI 框与绿色目标框均可见；绿色框覆盖范围较大，待用空场验证。用户反馈 KEY2/3/4 未见反应。没有收到 BitWriter 下载日志，因此只记录照片和用户反馈支持的功能观察，不记完整验收通过。该次基础视频和 K1 模式切换的检查点 bit 见 `fpga/xt_vision/board_checkpoints/20260930_basic_video/`。
- 2026-09-23 板级反馈：用户报告已亲自烧录此前提供的 18:55 正式 P1 bit 路径（`camera_to_dsi_display_Runs/best_result/camera_to_dsi_display.bit`，SHA-256 `DD67EC259AA6A737F68042D3AFBC540AE5C091954A00450D3B6ECFAAECA914B1`）；实际 BitWriter 路径与日志仍待核对。用户确认摄像头实时画面、官方 Logo、右上状态行、青色 ROI 框和 KEY1 模式数字切换；红色物体在 M1/M2 仍保持红色，故灰度/边缘板级功能未通过。其余安防功能尚未验收。
- 模式故障修复候选：`video_mode_mux_96` 原先要求 `I_tuser && I_tvalid` 才更新模式；AWB 输出的帧首脉冲可能与首个有效像素错开。新增分离帧首/像素的定向测试先复现失败，改为 `I_tuser` 更新后全量 Questa 12/12 通过、vlog 0 errors/0 warnings。正式 TD 6.2.178840 重跑完成：setup +3 ps、hold +20 ps、TNS 0、0 FEP，STA coverage 96.12%，slices 16622/21216（78.35%）。新 bit 在 `fpga/xt_vision/td_project/p1_modefix_20260923/camera_to_dsi_display.bit`，SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`；尚未上板。用户亲自操作板级，本任务不写 FPGA 或 Flash。
- 新版正式工程 TD 6.2.178840 已完成综合、布局、路由和 bitgen：setup WNS +5 ps、TNS 0、0 FEP；hold WNS +20 ps、TNS 0、0 FEP；STA coverage 96.13%。新版 bit SHA-256 为 `B07071ABDB1C6764422B0726341977E1992023FA80552AB8F09EA70D5A4C6E47`，保存在 `fpga/xt_vision/td_project/p1_v2_20260923/`。板级操作由用户亲自执行，本轮不向 FPGA 或 Flash 写入。

## 待办

1. 新 K1-only bit 的模式选择和 KEY2/3/4 无动作已由用户反馈符合预期；如继续研究旧版首按异常，需对旧 bit 和本版分别记录状态行 `M` 的逐次变化，避免混淆两份配置。
2. 安防、LED、蜂鸣器及长时运行尚未验收；KEY2/3/4 的物理键与管脚问题留待恢复这些功能时单独排查。
3. 在 RTL/上板验收后再评估 `vision_app_top` 的完整 ISP 重接；当前不可将任何候选作为 release 成品。

## 已知问题

- 旧 ModelSim 10.7 仍无许可证环境；Questa Starter 2024.3 使用 `SALT_LICENSE_SERVER` 已完成 12/12 用例回归。本开发环境未发现 `iverilog`/`verilator`。
- JTAG `PROGRAM_SRAM` 已以 `download -mode jtag` 对下载器 0 发起一次验证，报 `PRG-9505 USB device open error` 并以 `PRG-9525 Chip validation failed` 结束；未写入 SRAM，未触及 Flash。
- `vision_app_top` 已建成并被列入工程；为避免在未编译的状态下冒险重接 ISP，正式 wrapper 目前只先接入 CDC/OSD，完整例化收敛为阶段 3 待办。
- P0 的 `.al` 有用户未提交工作树状态，必须保持原样，不能纳入本轮提交。
- 新版 HDMI 像素时钟最差路径仍在官方 `hdmi_mixer`，setup 裕量仅 +5 ps；`check_timing` 还报告原工程 I2C 派生时钟及 DDR IP PLL 频率核查项，FIFO 的两条 `set_max_delay` 被现有异步时钟组覆盖。STA coverage 未达 100%，这些是进入 release 前需要结合板级与约束复核的残余风险。
- 2026-09-23 管脚审计：P1 新旧布线报告的 71 项 IO 名称、方向、位置和标准完全相同。用户照片显示 HX1P35A V1.0，与手册第 4 页图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与约束相符。正文一处 HX1P35C 是文字差异，另有 HX1P35B 原理图不得套用。完整 A 板同修订版原理图仍待取得；本任务未写板卡，见 `03_pinmap.md` 与 `09_board_acceptance.md`。
