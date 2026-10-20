# 正式工程板级验收卡

## 2026-10-20：SC500 20画质获认可

用户反馈“20有很大进步”，授权以此进入main和AI讨论。身份为20/F20、bit SHA `C73A7303333AF570192E2DFD8E685FFBAB8A72E7C90A2839EC0544B11776BF94`；[26号记录](26_sc500_20_board_checkpoint.md)。当前反馈不代替全部模式/按键、白纸/红目标/纹理及长时验收；未收到这批实拍原图和完整下载日志。PROGRAM_SRAM范围保持。

## 2026-10-06 C8短时图像改善获用户确认

06正常、08正常/暗場三照片，用户确认08明显提升；见[24号报告](24_clarity_correction_checkpoint.md)。保存图像清晰矫正分支，未替换正式全功能工程或main。仅验证当前场景亮度/黑底，长期稳定、色准、高光、所有模式及检测仍待测。禁止据此把本批写入release/或Flash。

## 2026-10-06 黑位/阴影提升06/07/08待板测

[统一三bit教程](../bitstream_archive/test_versions/blacklevel_tone_20261006/README.md)、[23号报告](23_blacklevel_tone_experiment.md)。两仿真器和TD当前约束内时序通过；尚无实物改善、长时稳定或正式全功能迁移。先06旁路→08提亮同场景和08遮镜头，确认版本C6/C8、N400/V1；07仅扣黑位预计更暗。保留原成功bit，用户自行PROGRAM_SRAM禁止Flash；记录偏色/噪点/灰底/高光，不把提亮等同清晰度恢复。

## 2026-10-06 隔离诊断04/05首轮反馈

04用户确认S推进，照片显示初始化和15项扫描应答/有效值符合预期；05正常与暗场有效窗口均已收到，用户确认F推进，暗场四相位均值64/64/65/65。详见[22号报告](22_config_blacklevel_board_findings.md)。本次测量齐备，不要求重拍；尚未生成黑位/曲线修复版。仍缺下载路径/成功日志和长期验收，04新I²C层不能为旧层签核；05仅12ps setup余量，只短时诊断，不代替正式工程功能验收或画质修复。

## 2026-10-05 隔离诊断04/05（尚未板测）

[21号报告](21_config_blacklevel_batch.md)跟踪04配置读回、05 RAW四相位实验副本；不代替正式工程的功能验收。[操作步骤](../fpga/experiments/20261005_config_blacklevel/BOARD_TEST_GUIDE.md)要求明确最终bit身份：先04完整15行配置表与扫描推进，再05遮镜头/正常两张有效测量。C4 r1/r2禁止下载；05仅12ps setup余量，只作短时诊断。用户亲自PROGRAM_SRAM，禁止Flash；本批尚无实物通过结论，原成功检查点保留。

## 2026-10-04 最新RGB诊断候选入口

当前下一步测试使用桌面 `bitstream_archive/test_versions/wangyao_rgb_diagnostic_20261004.bit`，SHA-256 `36FC332D097EDEB136FC6D2F5821ED67033D5D0CAA503011437065AE151E309A`。真实构建源码位于独立 `codex/wangyao-brightness` 工作区，其绝对TD入口见 [工程总览](../docs/PROJECT_OVERVIEW.md)。本候选尚未板测；用户自行JTAG `PROGRAM_SRAM`，按 [RGB板测记录表](../docs/RGB_DIAGNOSTIC_BOARD_RECORD.md)记录下载身份、三组场景、功能与稳定性。新版保持撤防，K3/K4无实际用途。

以下保留桌面基础版/历史报警候选验收卡；其中指定旧bit、KEY2布防或KEY3清计数的步骤不用于当前RGB诊断候选。

本卡适用于 `fpga/xt_vision/td_project/camera_to_dsi_display.al`。队友 2026-09-21 的 PDF 与 RAR 是另一套工程，不能用其中的 `xingtong_native.al`、17/17 测试数量或画面预期来签核本工程。

## 候选版本

| 版本 | 用途 | 已知状态 |
|---|---|---|
| P0 官方视频基线 | 先确认板卡和摄像头链路健康 | `release/p0_baseline/p0_camera_to_dsi_display.bit`；SHA-256 `F6813EF7C3722D5C9F0E74336E9A27E51E2FDF2EB3F30EB337AA09ADD0AC5604`，与本机另两份历史副本相同；TD 6.2.168116 setup +1.408 ns、hold +20 ps；用户报告 2026-09-23 从 P0 TD 工程再次成功验证，实际所选 bit 与日志待核对 |
| P1 旧候选 | 仅在新版异常时排障对照 | `td_project/p1_preboard_20260923/camera_to_dsi_display.bit`；SHA-256 `7462B45763B15C29C9E6B3991E3359E4B35008A170ECC702536D1FBE07D2621A`；Questa 12/12；TD 6.2.178840 setup +13 ps、hold +20 ps；未完成上板 |
| P1 下一版 | 静止目标报警 | `td_project/p1_v2_20260923/camera_to_dsi_display.bit`；SHA-256 `B07071ABDB1C6764422B0726341977E1992023FA80552AB8F09EA70D5A4C6E47`；Questa 12/12；TD 6.2.178840 setup +5 ps、hold +20 ps、STA coverage 96.13%；未完成上板 |
| P1 模式修复候选 | 基础视频与模式切换检查点 | `board_checkpoints/20260930_basic_video/camera_to_dsi_display.bit`；SHA-256 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`；与 `td_project/p1_modefix_20260923/` 中 bit 相同；Questa 12/12；TD 6.2.178840 setup +3 ps、hold +20 ps、STA coverage 96.12%；用户照片确认原彩、灰度、黑白边缘画面 |
| P1 K1-only 板级检查点 | 保留 K1 模式，暂停 KEY2/3/4 | `board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`；SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`；Questa 12/12；TD 6.2.178840 setup +6 ps、hold +20 ps、STA coverage 96.12%；用户反馈 K1 模式选择正确、其余三键无反应 |

2026-09-23 板级反馈：用户报告已亲自烧录此前提供的 `camera_to_dsi_display_Runs/best_result/camera_to_dsi_display.bit` 路径（18:55 生成，SHA-256 `DD67EC259AA6A737F68042D3AFBC540AE5C091954A00450D3B6ECFAAECA914B1`）；实际 BitWriter 路径与日志仍待核对。实时摄像头画面、Logo、状态行、ROI 框和 KEY1 数字切换已观察到；红色物体在 M1/M2 仍保持红色，模式画面判未通过。安防和长时测试未完成。该 bit 与上表列出的 P1 版本哈希均不同；下一次板验请明确选择上表的模式修复候选，并记录实际 BitWriter 路径。

2026-09-30 板级反馈：BitWriter 文件表截图中选择了 `p1_modefix_20260923/camera_to_dsi_display.bit`，随后用户提供四张显示器照片。原彩、灰度、黑白边缘画面可见；用户报告 K1 首按无明显变化、再按才出现灰度，长按也未解决。模式顺序和首按原因待单独排查。青蓝框为固定 ROI；绿色框为红色像素统计得到的目标包围框，照片里框范围偏大，需在无红色目标场景核验 `T` 是否仍为 1。KEY2/3/4 未见响应，按用户决定暂停其功能。未收到 BitWriter 下载日志，因此本条只确认基础视频与 K1 画面模式切换的用户观察，安防、按键顺序和完整验收仍未通过。

2026-09-30 K1-only 板级反馈：用户报告本版模式选择正确，KEY2/3/4 按下没有可见反应，均符合预期。本次没有提供逐次 `M/A/P/C` 数值、BitWriter 下载日志或长时间运行记录，因此仅签记用户反馈的短时模式与按键行为；不签记安防或完整板级验收。旧版首按无变化与本版结果分别保留，原因尚不能确定。复测时仍按上表路径和哈希选择本版文件，仅用 JTAG `PROGRAM_SRAM`。

## 下载前

1. 用户照片显示实物丝印 `HX1P35A V1.0`，与官方手册第 4 页实物图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与 `camera_to_dsi_display_phy.area` 相符。手册正文一处写 `HX1P35C`，应以图中丝印及实际管脚表为准，不使用文件名为 HX1P35B 的原理图代替 A 板。R10/R11 沿用已实测的 P0，但完整同修订版原理图仍未取得，不能保证零风险。断电时连接或调整 SC500CS 排线；确认触点方向，不接未知排针或飞线，也不把 5V 外设直接接到 3.3V GPIO 扩展口。
2. 只读检查 AL-Link/FTDI 是否在系统中枚举，确认驱动状态和 TD 能否识别下载器与 PH1P35MDG324 器件。2026-09-30 系统已枚举 `USB-JTAG Cable` 与 FTDI B 通道，状态均为 OK；BitWriter 的下载器和芯片识别仍待用户核对。连接失败先记录设备管理器现象、USB 端口、线缆和报错；不要按旧 PDF 自动改写 FTDI EEPROM。
3. 板卡连接、芯片识别和后续下载均由用户亲自操作；本任务不控制下载器，也不向 FPGA 写入。用户核对器件型号与 bit 所属工程后，只选择 JTAG `PROGRAM_SRAM`，严禁任何 Flash 选项。P0 基线成功后直接验证 P1 新版；旧候选仅在新版异常时作排障对照，记录实际使用的 bit 哈希。
4. P1 可沿用用户成功验证 P0 的 TD/BitWriter 操作方式；TD 工程只认 `fpga/xt_vision/td_project/camera_to_dsi_display.al`。本次在 BitWriter 中手动选择 `fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`，核对上表 SHA-256。其他目录有旧 bit；该候选已经完成编译和 bitgen，切换 bit 不需要再次综合。

## P0 当前板卡健康门槛

1. 断电连接 SC500CS 排线、HDMI 和板载 USB JTAG UART；确认排线触点方向、板卡供电方式和电源开关位置。连接完成后再上电。不要把 5V 外设接到 3.3V GPIO 排针。
2. BitWriter 先只读识别下载器和 `PH1P35MDG324`。若 USB 打开失败、芯片校验失败或型号不符，停止，不运行下载，也不改写下载器 EEPROM。
3. 用户选择表中 P0 bit，确认哈希和 `PROGRAM_SRAM` 模式后亲自运行；成功日志应包含 `Chip validation success: PH1P35MDG324`、`Downloading succeeded!`、`PROGRAM_SRAM success!`。不选择 Flash。
4. 确认 HDMI 为实时画面：移动或遮挡镜头时图像随之变化；连续观察至少 5 分钟，没有反复黑屏、花屏、USB 掉线、异常气味或明显异常发热。记录显示器分辨率/刷新率、供电方式、下载日志与短视频。任一项异常就停在 P0 排障，不进入 P1。
5. P0 通过只证明当前基础视频链路健康，不等于 P1 功能或长时稳定性通过。P0 `.al` 仍只读；本次不重新综合、不修改、不提交它。P0 通过后继续 P1 新版；旧候选只在需要定位新版异常时使用。

## 旧候选排障参考（可选）

旧候选用于记录真实硬件表现，不按下一版的安防规则判失败。先观察连续原色画面、官方 mixer 的“安路”标识与状态数字，再逐个按 KEY1 检查原色、灰度、边缘、安防四模式。KEY2 布防；KEY4 在三档红色阈值间切换；KEY3 清除旧候选的锁存报警与计数。旧候选的报警条件是有效目标框与 ROI 相交且框中心跨帧移动达到门限；触发后保持至清除或撤防。记录画面、OSD 对齐、目标框位置、LED 与蜂鸣器表现，拍照或录像保存失败现象。

若黑屏，先用当前工程的 `hdmi_mixer` 调试模式分级定位 HDMI、摄像头和 DDR 链路；每次只改变一个原因并保留上一个可运行候选。不得把黑屏直接归因于检测 RTL。

## 历史完整功能验收（K1-only 分支暂停）

以下 KEY2/3/4、布防和报警项目仅用于日后恢复完整功能时的验收。当前 K1-only 检查点不执行这些按键动作；该检查点已由用户短时上板确认模式选择正确，不能按本节的完整安防预期判定。

新版预期状态行在画面右上方，格式 `M0 P1 A0 T0 V0 L0 C0000`，`C` 为四位十六进制累计次数；官方 Logo 位于画面左上方，两者不能互相遮挡。KEY1 模式在下一帧首切换；KEY2 布防/撤防、KEY3 清计数、KEY4 三档预设即时生效。

| 场景 | 预期 |
|---|---|
| 无红色目标，已布防 | T=0、L=0、蜂鸣器静音 |
| 红色目标在 ROI 外，目标框跨过 ROI | T=1，但 ROI 内红色像素不足时 L=0 |
| 有效目标静止在 ROI 内 1 或 2 帧 | L=0 |
| 有效目标静止在 ROI 内连续 3 帧 | L=1、LED4 亮、蜂鸣器间歇鸣叫，C 仅增加一次 |
| 目标保持不动 | L 保持 1，V 可为 0，C 不继续增加 |
| 目标离开或撤防 | L 解除、LED4 灭、蜂鸣器停止 |
| 目标再次进入并连续 3 帧 | C 再增加一次 |
| 报警仍有效时按 KEY3 | C 清零，L 不受影响 |

目标有效门限为全局红色像素不少于 300、包围框宽高各不少于 12；ROI 内红色像素门限为 16。ROI 为闭区间 x=320..959、y=180..539。红色阈值三档为 `(Rmin, Δ)=(120,40)、(150,60)、(180,80)`，上电默认中档。算法做全局像素聚合，不是多目标识别或帧差法。

新版 setup 裕量仅 +5 ps，最差路径位于官方 `hdmi_mixer`。TD `check_timing` 另有原工程时钟/DDR IP 警告，FIFO 的两条 `set_max_delay` 被异步时钟组覆盖；因此上板时尤其记录闪黑、花屏和长时间稳定性，未完成板级与约束复核前不得视为 release。

## 稳定性记录

新版功能通过后，在布防状态下连续运行至少 30 分钟，记录 0、5、10、15、20、25、30 分钟的画面连续性、花屏/闪黑、目标与报警状态。中途改变光照、遮挡再恢复，记录是否恢复及所需时间；空场保持 1 分钟，记录误报次数。保留照片、短视频、显示器时序信息和异常发生时间。未完成这些记录前不得将 bit 放入 `release/`。
