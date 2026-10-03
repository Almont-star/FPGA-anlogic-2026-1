# 05 Progress — 当前状态

## 当前里程碑（2026-10-02）：S2～S5风格修复＋资源再优化待上板候选

- 用户反馈旧候选S2几乎全黑、S3/S4不可辨认、S5仅少量亮区。定位为固定128阈值和按0～255均匀分档不适合实机室内低动态范围；当前S2/S5阈值72，S3展开通道0～127，S4展开亮度0～127并在高端饱和。
- 目标统计每拍四次串行计数/边界更新改为一次popcount和最左/最右比较；冻结旧实现随机80帧、2,825次逐拍对照完全一致。
- 最终Icarus **24/24 PASS**；实际TD `lower_20261002_r2_stylefix` 完成综合、布局、布线和bitgen。最终Slice **14151（66.70%）**、LUT6 **12664**、FF11563、ERAM33、DSP8；相对上一优化版再少58 Slice和144 LUT6。
- 最终setup **+195ps**、hold **+20ps**、TNS0、0违例，STA95.57%，73项IO相同、约束未放宽、原警告保留。
- 当前待验bit：`release/p2_lower_resource/p2_lower_resource_20261002_stylefix.bit`；SHA-256 `6B1261DE80D2ABD0BA7859435B9EDF553882F6BE4757531C81DE05F7D02626D5`。没有操作板卡/Flash，四种修复后的画面仍待真实上板。

## 上一里程碑（2026-10-02）：首版资源优化候选

- 用户已提交完整功能到 `b247fcf2b0827b21f378d76c95d258281d9c1aa9`，起点wangyao干净；本轮独立分支 `opt/p2_lower_resource_20261002`，未自动提交/推送。
- 全部优化代码/依赖在 `fpga/p2_lower_resource`，唯一TD入口为其中 `td_project/camera_to_dsi_display.al`，顶层design_top_wrapper；旧P0/xt_vision/RTL/仿真/脚本/约束/检查点473项保护文件未变。
- 原视频、K1/M3、K2六风格、SW1四键复用、SW4增强、统计/CDC/OSD保持，报警继续撤防；只优化HDMI精确映射、AWB精确饱和除法和512×96行缓冲。
- 分项对照通过后最终Icarus **23/23 PASS**；divider为原厂门级/公开原语，RAM为明确行为替身，wrapper理想输入/厂商黑盒，不是板级视频链路证明。
- 实际TD `lower_20261002_r1` 综合/布局/布线/bitgen成功。布线后 **Slice14209/21216（66.97%，省2653）**、LUT6 12808、FF11560、ERAM33（省7）、DSP8（省1）。名义剩余Slice7007、ERAM75、DSP32。
- 最终setup **+110ps**、hold **+20ps**、TNS0、0违例、STA **95.60%**。约束没放宽，73项IO相同，215项构建源哈希一致；原I2C/DDR/混用clock-data告警仍在，非完整时序签核。
- 待验bit：`release/p2_lower_resource/p2_lower_resource_20261002.bit`；SHA-256 `3CE02A82A1A4841854B1B02DBAFDEE0AED8619878A9086C13944C8F959367DFD`。release路径是用户指定的候选归档，不是板验通过。
- 未操作板卡/下载器、未写SRAM/Flash。新bit画面、AWB、字体/行首行尾、开关方向和5/30分钟稳定性全部待实物验收。证据见 `11_lower_resource_validation.md`，操作沿用P2教程。
- 下一步由用户先提交本轮工作区，再在本轮代码入口添加功能并逐项仿真/TD评估；本轮不恢复安防，不自动执行板验。既有像素吞吐/流水延迟不变，不宣称实测FPS提升。

## 上一里程碑（2026-10-01）：风格化/增强待上板候选（历史记录）

- 用户指定沿用独立分支 `wangyao`，起点 `fb3279864e116e03bdab284d085b3e152f7aaff2`；工作树未提交/未推送，P0 `.al` 原哈希和既有修改保持，旧文档的既有删除未撤销。
- 真实 `design_top_wrapper → isp_top → xt_video_pipeline_96` 已接入 M3 灰度＋红色像素绿色填充；K2 六档风格循环；SW1 四键统一显示/备用事件路由；SW4逐RGB通道饱和对比度增强。不新增外设/AI，不恢复报警。
- 分段Icarus实跑12/12、15/15、17/17；新增正式wrapper理想输入测试后18/18；修复独立空SOF不复位目标统计的基线缺陷，最终交付前再次18/18通过。不是本次Questa结果，也不是PHY/DDR电气仿真。
- 正式TD 6.2.178840独立 `style_20261001_r3` 综合/布局/布线/bitgen完成；setup WNS **+2 ps**、hold **+20 ps**、TNS均0、违例端点0，STA coverage **96.17%**，slices **16862/21216（79.48%）**、ERAM40、DSP9。原时钟和SDC未放宽。最差仍在HDMI mixer，正余量极小，不记长期稳定性通过。
- 候选bit：`fpga/xt_vision/board_checkpoints/20261001_stylization/xt_styles_20261001.bit`，SHA-256 `CE676E00B1D003445E3FBE2BD72AF747A54E4BDF12538E2183DF9F3ED76B7B18`。本次原71项IO映射保持，仅新增SW1 A4、SW4 D11；214项构建源码哈希在结束时复核一致。
- 当前操作以 `docs/P2_STYLIZATION_USER_GUIDE.md` 为准，完整证据见 `10_stylization_validation.md`。**未操作板卡，未写SRAM/Flash，未进入release**；SW1/SW4方向、电平识别、六档风格、M3填充、增强观感和5/30分钟运行全部待真实板验。

## 上一已短时板验里程碑（2026-09-30，历史对照）

- 赛题二基础功能检查点已形成：正式工程 `fpga/xt_vision/td_project/camera_to_dsi_display.al` 对应 K1-only 配置，板验文件为 `fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。
- 用户短时上板反馈：摄像头实时画面可显示，K1 模式选择正确，KEY2/3/4 按下无可见反应，符合此版约定。M0 原彩、M1 灰度、M2 黑白边缘、M3 原彩外观的安防占位模式；此版持续撤防，不宣称报警功能完成。
- Questa Starter 2024.3 全量仿真 12/12 通过；TD 6.2.178840 完成综合、布局、布线和 bitgen，setup WNS +6 ps、hold WNS +20 ps，TNS 0、0 违例端点，STA coverage 96.12%。
- 该结论仅为基础功能的短时验证，不是赛题完整验收或 `release/` 发布。仍缺 BitWriter 成功日志、逐次模式状态记录、5/30 分钟运行与误报测试；原工程时钟/DDR 约束警告及很小的时序余量尚待复核。使用说明见 `docs/P1_BASIC_USER_GUIDE.md`。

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

## 阶段记录（历史至今）

- 2026-09-30 K1-only 板级反馈：用户报告已测试 `xt_k1_only_20260930.bit` 候选，K1 模式选择现在正确，KEY2/3/4 按下没有可见反应，符合本分支目标。将此记为用户反馈的短时按键/模式板验通过；未收到这次的 BitWriter 下载日志、逐次 `M/A/P/C` 数值、照片或长时运行记录。旧 bit 的首按异常原因仍未定位，不能直接归因于此次禁用 KEY2/3/4。
- 2026-09-30 GitHub 检查点：`codex/p1-basic-functions` 的 `c8e5514` 保存当前用户照片确认的基础视频与 K1 原彩/灰度/黑白边缘切换，以及相同 SHA-256 的 bit。仅确认这些基础现象；K1 首按顺序、其他按键、安防及长时运行尚未通过。
- 2026-09-30 `codex/k1-only-controls` 单独生成 bit：保留 K1 请求模式和帧首提交，KEY2/3/4 不再改变布防、计数或阈值；固定默认阈值 P1、撤防 A0。Questa Starter 2024.3 编译 0 errors/0 warnings、全量 12/12 通过。正式 TD 6.2.178840 完成综合、布局、布线和 bitgen，setup +6 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.12%。文件在 `fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/`，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`；旧检查点保留在 `20260930_basic_video/`。
- 2026-09-30 接续板验准备：当前系统已枚举 `USB-JTAG Cable`（FTDI VID_0403/PID_6042，状态 OK），但尚未在 BitWriter 只读识别芯片。复核 `p1_modefix_20260923/camera_to_dsi_display.bit` 的 SHA-256 为 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`，与验收卡一致；独立时序报告为 setup +3 ps、hold +20 ps、STA coverage 96.12%。待用户亲自运行 JTAG `PROGRAM_SRAM` 并反馈灰度/边缘模式及安防验收结果。
- 2026-09-30 板级照片反馈：BitWriter 中选择了归档的模式修复候选，随后输出画面；用户观察原彩、灰度、黑白边缘画面可切换。用户报告 K1 首次按下无明显变化、再次按下才出现灰度，长按也未解决；原因待查，不能归因于短按未达到消抖门限。照片中固定青蓝色 ROI 框与绿色目标框均可见；绿色框覆盖范围较大，待用空场验证。用户反馈 KEY2/3/4 未见反应。没有收到 BitWriter 下载日志，因此只记录照片和用户反馈支持的功能观察，不记完整验收通过。该次基础视频和 K1 模式切换的检查点 bit 见 `fpga/xt_vision/board_checkpoints/20260930_basic_video/`。
- 2026-09-23 板级反馈：用户报告已亲自烧录此前提供的 18:55 正式 P1 bit 路径（`camera_to_dsi_display_Runs/best_result/camera_to_dsi_display.bit`，SHA-256 `DD67EC259AA6A737F68042D3AFBC540AE5C091954A00450D3B6ECFAAECA914B1`）；实际 BitWriter 路径与日志仍待核对。用户确认摄像头实时画面、官方 Logo、右上状态行、青色 ROI 框和 KEY1 模式数字切换；红色物体在 M1/M2 仍保持红色，故灰度/边缘板级功能未通过。其余安防功能尚未验收。
- 模式故障修复候选：`video_mode_mux_96` 原先要求 `I_tuser && I_tvalid` 才更新模式；AWB 输出的帧首脉冲可能与首个有效像素错开。新增分离帧首/像素的定向测试先复现失败，改为 `I_tuser` 更新后全量 Questa 12/12 通过、vlog 0 errors/0 warnings。正式 TD 6.2.178840 重跑完成：setup +3 ps、hold +20 ps、TNS 0、0 FEP，STA coverage 96.12%，slices 16622/21216（78.35%）。新 bit 在 `fpga/xt_vision/td_project/p1_modefix_20260923/camera_to_dsi_display.bit`，SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`；尚未上板。用户亲自操作板级，本任务不写 FPGA 或 Flash。
- 新版正式工程 TD 6.2.178840 已完成综合、布局、路由和 bitgen：setup WNS +5 ps、TNS 0、0 FEP；hold WNS +20 ps、TNS 0、0 FEP；STA coverage 96.13%。新版 bit SHA-256 为 `B07071ABDB1C6764422B0726341977E1992023FA80552AB8F09EA70D5A4C6E47`，保存在 `fpga/xt_vision/td_project/p1_v2_20260923/`。板级操作由用户亲自执行，本轮不向 FPGA 或 Flash 写入。

## 上一风格版待办（2026-10-01历史；当前新bit按11/09记录验收）

1. 用户按当前候选路径与SHA-256自行核对下载文件/器件；保存下载日志，不选择Flash。本轮代理不操作板卡。
2. 按 `09_board_acceptance.md` 当前章节核实SW1/SW4机械方向、K1四档、K2六档、SW1=0四键无显示动作及长按换组不重复触发；记录状态行M/S/E/B和逐档图像。
3. 空场、红物体、亮暗区检查M3绿色填充的像素对应关系、增强前后目标判定一致性和目标框；分别5分钟、30分钟运行并记录异常恢复。
4. 在独立任务中复核I2C/DDR约束、被clock_groups覆盖的max_delay、新异步拨码输入和+2 ps余量。未完成真实板验及约束复核前不进入release；不自动开展报警恢复。

## 上轮待办（2026-09-30历史，非本轮授权）

1. 固化基础功能证据：保存 BitWriter `PROGRAM_SRAM` 成功日志、文件路径及哈希、M0→M1→M2→M3→M0 的逐次状态行/视频，并至少连续运行 5 分钟。若研究旧版首按异常，必须分别记录旧 bit 和本版，不混用结论。
2. 用空场、红色目标在 ROI 内/外及不同光照检查青色 ROI 框、绿色目标框、`T` 状态，确认大绿框是否由聚合统计或误检造成；记录重现条件。
3. 在**新分支**逐个恢复 KEY2/3/4 与布防、阈值、清计数，先核查物理按键/管脚和单键仿真，再做报警、LED、蜂鸣器板验；不破坏本次 K1-only 检查点。
4. 复核正式顶层连接、时钟/DDR 约束与 +6 ps 的 setup 余量，完成 30 分钟稳定性、误报测试和完整验收后，才能考虑 `release/` 产物与最终交付。

## 上一风格版验证边界（2026-10-01历史；当前结果见11记录）

- 本机没有历史Questa有效环境；旧ModelSim许可证失败。本次用便携Icarus14实际回归18/18，未全局安装或修改PATH。Questa入口仅准备17个app/ref测试，未宣称执行通过。
- 正式wrapper测试用理想时钟/注入AWB流并将缺失厂商块黑盒化，已包含完整1280×720帧和真实CDC连接；未证明相机PHY、DDR带宽、HDMI信号或端到端延迟。
- TD成功不表示0 warnings：原工程I2C无时钟、DDR PLL频率核查、悬空节点/厂商未驱动脚和RAM_STYLE警告仍在；SW1/SW4为两级同步机械输入，未加入虚假input_delay/false_path以换取结果。详见验证记录。
- 对比度映射可能使暗部/亮部饱和；伪彩色只表示亮度，不是温度/类别/AI输出。M3像素高亮不依赖全局目标300像素门限，绿色框仍依赖原统计门限。

## 历史已知问题（原始记录保留）

- 旧 ModelSim 10.7 仍无许可证环境；Questa Starter 2024.3 使用 `SALT_LICENSE_SERVER` 已完成 12/12 用例回归。本开发环境未发现 `iverilog`/`verilator`。
- JTAG `PROGRAM_SRAM` 已以 `download -mode jtag` 对下载器 0 发起一次验证，报 `PRG-9505 USB device open error` 并以 `PRG-9525 Chip validation failed` 结束；未写入 SRAM，未触及 Flash。
- `vision_app_top` 已建成并被列入工程，但正式 `design_top_wrapper` 未例化它；正式工程直接接入 `key_control`、`mode_control`、`isp_top`、统计/报警、CDC 和 OSD。后续若要整合顶层，须单独验证，不能以 `tb_vision_app_top` 通过代替正式顶层验证。
- P0 的 `.al` 有用户未提交工作树状态，必须保持原样，不能纳入本轮提交。
- 新版 HDMI 像素时钟最差路径仍在官方 `hdmi_mixer`，setup 裕量仅 +5 ps；`check_timing` 还报告原工程 I2C 派生时钟及 DDR IP PLL 频率核查项，FIFO 的两条 `set_max_delay` 被现有异步时钟组覆盖。STA coverage 未达 100%，这些是进入 release 前需要结合板级与约束复核的残余风险。
- 2026-09-23 管脚审计：P1 新旧布线报告的 71 项 IO 名称、方向、位置和标准完全相同。用户照片显示 HX1P35A V1.0，与手册第 4 页图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与约束相符。正文一处 HX1P35C 是文字差异，另有 HX1P35B 原理图不得套用。完整 A 板同修订版原理图仍待取得；本任务未写板卡，见 `03_pinmap.md` 与 `09_board_acceptance.md`。
