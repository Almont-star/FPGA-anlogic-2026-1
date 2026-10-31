## 2026-10-31：双板最终源码版

固定 AI L11 + VIDEO L10B；无人 AI A/B/A 通过，耗时减少约 13.5%，有人脸与视频 UPD 尚待验证。模型和协议不变。详见 [最终版](../release/FINAL_20261031/README.md)。

## 2026-10-30：L08–L10B 工程进度

新增结果保留和 LPF1 分段计时、L09 等价软件候选、SW1 AI 模式与 K1 双 bank 优先抓拍，并将 UNKNOWN 报警改成 2 kHz 五秒音调。用户已确认 SW1/K1 正常，UNKNOWN 发声和响度正常。五秒持续时间/关模式静音/十分钟运行以及 L09 正式性能 A/B/A 仍单独待验。

当前入口：[L10B 配对文件与操作](../release/L10B_20261030/README.md)。AI/模型复用，不重写模型 Flash；原封存证据未改写。

# 06 Changelog — 变更记录

## 2026-10-20 — SC500 20作为main视频基线

迁入温和RAW曲线和提亮前同色横向降噪，新增核登记.al，wrapper标识F20；5项生产输入与获用户认可的20一致。补齐5个原候选仿真夹具，归档不改动的19/20交付包、源码快照、SHA及17回退。同步版本入口、接口/架构、板测反馈与验证边界；其余旧实验及用户原目录未提交改动不纳入。

## 2026-10-06 — 保存08图像清晰矫正成功检查点

新增24号板测/复现/后续整合报告，记录用户确认和C6/C8正常/暗场HDMI统计；三张原图副本仅本地保留。授权独立`codex/image-clarity-correction`分支保存08成功bit、三候选/control4x源码、测试证据及使用说明；公开README明确最新成功入口、非自动对焦和非最新全功能版。P0.al既有改动/其他未选变更保留，不合并main、不自动上板、不实施新曲线或正式迁移。

## 2026-10-06 — 黑位/阴影提升三候选离线完成

三个control4x隔离副本同两拍RAW旁路/扣64/扣64+曲线C6/C7/C8，两仿真器各5/5及TD到bitgen正时序完成；新增23号详细报告、教程、严格资格/原子交付脚本与统一三bit证据包。保留训练首帧X与行为模型、未100%STA、编译顺序/匿名实例和继承告警边界。用户板测、画质改善和正式迁移待确认；原工程/旧文件不覆盖，不自动写芯片/暂存/提交/推送。

## 2026-10-06 — 05暗场补齐与在线性确认

用户补充暗场照片并确认F持续增加；新增第三张原图副本/哈希，22号报告和当前导航改为正常/暗场已齐。记录RAW相位暗场64/64/65/65、8帧整数均值范围，正常减暗场均值17/32/31/21；支持优先黑位/曲线对照，不把约64永久化或宣称唯一根因。复用RAW子智能体独立只读复核，不做新开发/仿真/构建/板卡写入/提交/推送，旧冻结包与保护源保留。

## 2026-10-06 — 04配置读回与05正常场景照片分析

新增22号实物报告、两张原图副本与SHA-256清单，更新README/进度/测试计划/验收导航。04在线扫描/应答和关键配置符合预期，05正常场景RAW低值有效；尚缺05暗场，未选定黑位校准或唯一根因。核对官方曝光/增益表，避免曝光越限和数字80倍率误读。本轮仅文档/照片，不改冻结交付包、RTL/约束/bit，不构建、不写板、不暂存/提交/推送。

## 2026-10-05 — 配置读回与RAW四相位诊断交付

三个子智能体分别实现I²C核心、显示/CDC、RAW统计；最终Icarus/Questa全部定向回归通过。C4 r1时序失败、r2例外扩大被拒绝，r3新增精确CDC路径上限，经完整TD/独立STA审计通过；C5 r1仅12ps setup余量，明确短时诊断限制。新增21号最终报告、04/05教程、资格/归档脚本与证据包，更新导航/接口/进度/验收。原116表、五原约束、P0、正式成功源、旧bit保持；只有副本新SDC及诊断源改变，没有烧录/暂存/提交/推送。用户下一步先04读回，再05暗场测量。

## 2026-10-05 — 并行诊断实物照片与阶段分析

- 新增20号板测报告与测试包BOARD_FINDINGS.md，归档三张A版原图副本及SHA-256清单，同步进展/测试计划/入口导航。
- 记录RAW均值正常80/遮65/白纸105，三组AWB后与HDMI RGB均值相同；未见主要后级整体压暗，后续优先实际配置读回与黑位校准，不据照片盲扣64。
- 仅文档与照片，没有生产/实验RTL或bit修改、构建、上板、提交或推送；下载身份、配置成功与长期验收仍未确认。

## 2026-10-05 — P0副本多方向并行诊断交付

- 按用户要求启用RAW、AWB、Sensor三个子智能体，四个隔离目录及P0/正式源/旧bit保护哈希；唯一正式入口与原P0不变。
- 控制/B/C共同HDMI统计及禁旧AE按钮；B只改R/B gain，C只改3e08，A增加分阶段观察。四候选定向仿真/TD到bitgen、正时序及保护/IO/约束核对完成；统一测试包含四bit、教程、19号报告及验证日志。尚无本批板验或正式应用迁移，不烧录/提交/推送。Questa重复会话许可证失败单独保留，首次同源PASS有效；后续vsim串行。

## 2026-10-05 — 亮度根因第一轮审查与照片归档

- 新增md/18_brightness_cause_audit.md及桌面fpga/sim/diagnostics/20261005_brightness_cause五个夹具、Icarus/Questa脚本和日志；直接测试独立工作区真源，不改正式.al/RTL。
- 三组用户照片记录：遮镜头均值14/15/15、正常17/17/17、白纸48/50/49，均N400/V1；白纸状态行缺失需保留身份核验边界。同步RGB板测记录及进展/测试计划。
- 定向Icarus5/5、Questa4/4；复现NACK仍cfg_done和旧增益变化带入超限AE3000。尚未定位实物唯一根因，未修黑位/曝光/曲线，不构建或写入新bit，不提交/推送。

## 2026-10-04 — 工程现状总览与诊断板测记录

- 新增 `docs/PROJECT_OVERVIEW.md` 与 `docs/RGB_DIAGNOSTIC_BOARD_RECORD.md`，整理两个工作区、最新功能、候选用途、已知反馈和后续顺序；记录表为未测模板。
- 更新首页、FPGA入口与进度/验证/板验导航，将K1-only明确为基础功能回退，最新诊断使用独立候选与专属记录表。
- 保留既有文档与历史状态；仅整理文档，不修改源码、约束或bit，不合并、下载、提交或推送。

## 2026-10-04 — 独立工作区RGB诊断交付副本

新增网格RGB均值/min/max及暗/高值计数、参考灰阶块、左旁路右温和曲线；诊断关闭新增细节滤波，不直接修黑位/曝光。真实RTL/正式.al和真源md在独立wangyao-brightness工作区，桌面原代码不覆盖。Icarus27/27、Questa20/20、TD到bitgen通过；setup+322ps/hold+20ps、Slice14764。新bit/17号报告副本已放bitstream_archive/test_versions与notes；复制核对同SHA。详细报告见`bitstream_archive/notes/rgb_diagnostic_20261004.md`，仍待用户板测；旧bit/P0/队友原样保留，无自动烧录/提交/推送。

## 2026-10-03 — 亮度曲线左右对照诊断候选

- 用户报告 P0 与 K1-only 在人眼已觉明亮的环境中均偏暗。独立分支 `codex/brightness-diagnostic` 在 HDMI OSD 像素末端新增左右对照：左半保持原样、右半施加近似 sRGB 曲线、中央白线；不改变摄像头曝光/增益、目标统计路径、K1 与 KEY2/3/4 逻辑。
- 新增 `tb_brightness_compare`，Questa Starter 2024.3 全量 13/13 通过，编译 0 errors/0 warnings；TD 6.2.178840 综合、布局、布线、bitgen 完成，setup +40 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.13%。候选 bit SHA-256 `3B5B5430AA69966B1732F8D99F6C5981B40A042B13EEC0AB5F4050E3ABC39294`，详见 `fpga/xt_vision/board_checkpoints/20261003_brightness_compare/README.md`。
- 生成候选时本任务未操作板卡或 Flash，未替代 2026-09-30 K1-only 基础功能检查点；需结合用户同帧左右板测证据后再决定是否纳入正式工程。
- 用户随后反馈右半明显更亮、清楚不少。此为定性板测反馈，支持显示端曲线方案继续调试；尚无下载日志和照片，不将亮度诊断版标为完整板级验收通过，也不更改原 K1-only 成功 bit。

## 2026-09-23 — P1 模式切换板级反馈与修复候选

- 用户用 18:55 的正式 P1 bit 观察到摄像头实时视频、Logo、状态行和 ROI 框正常；KEY1 使 M0/M1/M2 数字切换，但红色物体在 M1/M2 仍保持红色，灰度/边缘板级测试未通过。
- `video_mode_mux_96` 原先仅在帧首与有效像素同时到达时更新模式。AWB 帧首可能独立于有效像素；定向仿真先复现灰度输出失败，改为帧首脉冲更新模式后通过。Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings。
- 正式 TD 6.2.178840 重跑综合、布局布线和 bitgen：setup +3 ps、hold +20 ps，TNS 0、0 FEP，STA coverage 96.12%，slices 16622/21216。模式修复候选 bit SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`，尚未上板。时序余量很小，保留原约束风险；本任务未操作板卡。

## 2026-09-23 — P1 下一版安防语义与上板交接

- 追加上板前管脚审计：新旧 P1 布线报告的 71 项 IO 映射相同。用户照片显示 HX1P35A V1.0，与官方手册第 4 页图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与约束一致。纠正此前仅凭正文 HX1P35C 文字及 HX1P35B 原理图文件名就否定手册适用性的判断；完整 A 板同修订版原理图仍待复核。
- 保存旧候选 bit 及独立报告，记录 SHA-256；生成产物加入忽略规则，保留 P0 既有本地变更。
- 四像素统计新增 ROI 内红色像素计数，并修正最后一行 `frame_done` 判断；有效目标的 ROI 像素连续 3 帧达到门限 16 后置报警，离开或撤防即解除。运动位单独表示框中心位移；KEY3 仅清累计次数，报警上升沿计数一次。
- OSD 状态移至画面右上方，显示 `M0 P1 A0 T0 V0 L0 C0000`，计数为完整 16 位十六进制，避开左上角官方 Logo；CDC 在帧统计更新后发布元数据。
- 增加 ROI 边界、静止目标、离开/重入、清零、撤防和顶层实际输出检查；Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings。
- TD 6.2.178840 对正式工程重新完成综合、布局、路由和 bitgen；新版 setup WNS +5 ps、hold WNS +20 ps，TNS 均为 0，STA coverage 96.13%，slices 16751/21216（78.95%）、ERAM 40、DSP 9。新版 bit SHA-256 为 `B07071ABDB1C6764422B0726341977E1992023FA80552AB8F09EA70D5A4C6E47`。HDMI mixer 的 +5 ps 路径及约束检查警告留作后续风险记录，板级结果待用户提供。
- 用户要求亲自进行板级实验；本轮不运行 JTAG 下载，也不写 FPGA SRAM 或 Flash。操作与验收卡见 `md/09_board_acceptance.md`。

## 2026-09-23 — 正式工程验证与 testbench 兼容修复（本轮）

- 将 `tb_gray_96.v` 与 `tb_video_mode_mux_96.v` 的嵌套位选改为扁平位段比较，兼容 ModelSim Verilog 编译器；app/ref RTL 与全部 12 个 testbench 已 `vlog` 通过（0 errors、0 warnings）。
- ModelSim 执行被本机 `Invalid license environment` 阻断，未把“可编译”误记为 testbench 已通过。
- 使用 Tang Dynasty 6.2.178840 对唯一正式工程 `fpga/xt_vision/td_project/camera_to_dsi_display.al` 完成综合、布局、路由和时序检查：最终 setup WNS +13 ps、hold WNS +20 ps，均为 TNS 0、0 FEP；已生成候选 `camera_to_dsi_display.bit`。
- 仅以 `download -mode jtag` 尝试 `PROGRAM_SRAM`；下载器 USB 打开失败且芯片校验失败，未写入 SRAM，未执行任何 Flash 操作。
- 定位到 `C:\\Users\\35087\\Documents\\Licenses\\Questa\\LR-188613_License.dat` 的 Questa Starter 节点锁定许可证；改用 `SALT_LICENSE_SERVER` 后实际执行 `tb_alert_control`，暴露 45 ns 的 `clear failed` 断言失败，待单独修复。
- 使用 Questa Starter 2024.3 完成 12/12 个 testbench 的实际回归，app/ref RTL 与全部 testbench 最终 `vlog` 为 0 errors、0 warnings。通过时间：alert 50 ns、gray 35 ns、red mask 25 ns、video mode 36 ns、target stats 100 ns、key 95 ns、mode 70 ns、motion 50 ns、metadata CDC 91 ns、OSD 65 ns、video pipeline 60 ns、app top 105 ns。
- 修正五个 testbench 的同步采样契约，未改变应用 RTL：`tb_alert_control` 在下降沿驱动 clear；`tb_video_mode_mux_96` 在非阻塞赋值稳定后检查；`tb_target_stats_96` 与 `tb_xt_video_pipeline_96` 在 `O_frame_done` 单周期脉冲时检查；`tb_key_control` 覆盖两级同步器和两拍去抖延迟。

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
## 2026-09-30 基础视频检查点与按键收敛

- `codex/p1-basic-functions` 保存用户照片确认的 P1 基础视频、K1 模式切换和对应 bit，SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`。长按未解决 K1 首按无变化的问题，原因待查。
- 后续 `codex/k1-only-controls` 保留 K1 模式逻辑，暂停 KEY2/3/4 的布防、清计数和阈值切换；默认阈值 P1，持续撤防。同步更新接口和 testbench，Questa Starter 2024.3 全量 12/12 通过、编译 0 errors/0 warnings。正式 TD 完成综合、布局、布线和 bitgen，setup +6 ps、hold +20 ps、STA coverage 96.12%；bit SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。用户反馈 K1 模式选择正确，KEY2/3/4 按下无反应，符合本版目标；完整验收仍未完成。

## 2026-09-30 — 基础功能文档交接

- 新增 `docs/P1_BASIC_USER_GUIDE.md`，明确唯一正式工程、唯一 K1-only 板验 bit、SHA-256、JTAG SRAM 使用步骤、模式预期、证据要求与后续阶段安排。
- 更新根目录、FPGA 目录与历史快速上手说明，并同步校正架构、进度、测试计划和板级验收卡中的当前状态；保留 P0 只读基线及旧候选的历史记录。


## 2026-10-24：除ai内容均已完成

上传 L04 视频扩展工程、独立 FILL、模式/风格与 HUD、处理链路延迟显示、自动曝光/增益，以及保持不变的双板通信代码。AE56 将目标改为 56±6，用户确认实机效果明显且使用检查无问题；原 r3 与原 main 历史保留。详见 [发布说明](../fpga/experiments/20261024_video_extensions_L04/REPOSITORY_RELEASE.md)。
