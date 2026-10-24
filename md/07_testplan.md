# 07 Test Plan — 验证真源

## 2026-10-20：20检查点

用户已确认画质有很大进步，原离线证据保留：Icarus27/27、Questa20/20、24组合与4项真实顶层集成、独立RAW和两个模拟器原生720p。原生ISP限M0/S0，不扩大为24组合全帧通过。main迁入核验220项构建输入SHA，并在正式路径重新运行冻结RAW金值。两角时序+0.330/+0.020ns、TNS/违例0、STA96.27%，新增1条匿名网命名告警有精确技术审查。仍按[测试说明](../bitstream_archive/test_versions/sc500_quality_20261019/BOARD_TEST_GUIDE.md)补高光、红目标、弱纹理/全部模式及5分钟稳定性；未做Flash或AI功能测试。

## 2026-10-06 C8首次实物明显改善，待整合验证

[24号报告](24_clarity_correction_checkpoint.md)记录06/C6正常与08/C8正常/暗场、N400/V1、均值显著提升且暗底接近零，用户确认。静态照片不证明连续帧/长期稳定；07/白纸/06恢复、下载身份/日志和5/30分钟待补。现源/bit SHA和原两仿真器/TD证据不变。本轮不重编/写板；建议后续最小迁移保留全功能逻辑、关闭旧提亮叠加，再验K1/风格/开关/OSD/检测阈值/元数据CDC/打包和TD、实际板测。噪点/色准/高光随后独立调参。

## 2026-10-06 黑位/曲线对照离线通过，待板测

[23号报告](23_blacklevel_tone_experiment.md)记录两仿真器各5/5：核心303184检查、三版真实ISP各1训练+3完整720p、零通道AWB15360像素。训练X243保留，测量有效输出无X；C7/C8全黑921600像素。RAW/四lane/单调端点/间隙/帧首/last/dest/复位、converter高8顺序、逐字节打包通过，RAM/divider行为模型不代实物。TD三版setup/hold正、TNS/违例0、62IO/五原约束同SHA；STA约95.7%非全签核，保护源/旧包不变。用户按[测试教程](../bitstream_archive/test_versions/blacklevel_tone_20261006/README.md)先06→08同场景和08遮镜头，再补07/白纸/06恢复，短时PROGRAM_SRAM禁止Flash。尚无画质实物通过结论，不从临时build目录下载。

## 2026-10-06 04/05实物测量更新

[22号报告](22_config_blacklevel_board_findings.md)记录04完整15项有效读回及用户确认S推进，初始化/扫描NACK和超时为0，曝光/增益解码符合预期。05正常/补充暗场均V1/E0、W8V1，用户确认F持续增加；暗场四相位均值64/64/65/65，8帧整数均值稳定，正常减暗场均值17/32/31/21。不要求重拍或重新下载；后续优先隔离黑位/曲线对照，钳位/高光/黑背景均需验证，不能永久盲扣64或把均值稳定当无噪声。C4新传输层结果不外推为旧控制器无隐患。下载身份/日志、长期验收仍未完成，05仅短时诊断。本轮只记录数据，不运行仿真/TD/JTAG/Flash。

## 2026-10-05 配置读回/四相位测量批次（离线通过，待短时板测）

详见[21号报告](21_config_blacklevel_batch.md)：04外部I²C116写/15读、repeated-start/ACK/NACK/STOP/超时/无复位恢复/复位及完整显示/CDC，Icarus6/6、Questa5/5；05四相位/末采样/完整720p/partial/malformed/8帧/停钟复位/显示，两者各5/5。最终TD/源冻结/62IO/五原约束/保护核验通过；C4第六SDC另审计249+1+1精确跨域10ns，第二级正常13.333/42ns及正hold，本地路径不含例外。C4 r1/r2拒交付；05仅12ps setup裕量，STA未100%，不称长期/完整签核。两bit副本与证据/教程在[测试包](../bitstream_archive/test_versions/config_blacklevel_20261005/README.md)。用户先04拍15行表并确认扫描推进，再05完全遮/正常各一图，W8/V1/E0；不调镜头/曝光、不盲扣64。实物尚未测，本轮未运行JTAG/Flash。

## 2026-10-05 并行批次已收板测数据与下一轮边界

详见[20号报告](20_parallel_board_findings.md)：A版三场景均V1/E0/N2000/B38400/L2D0，RAW均值65→80→105（遮/正常/白纸），W/H RGB均值三组相同。确认样本响应及未见主要后级整体压暗，不等于Sensor寄存器正确或唯一根因确定。后续优先独立副本的真实ACK/NACK、失败地址与关键寄存器读回验证，同时建立黑位分颜色/稳定性校准；不能直接固定扣64。新实现/仿真/bit尚未开始，仍缺下载路径/哈希/成功日志、00回测、5/30分钟记录，不替代正式应用验收。本组三张照片不要求重复拍摄。

## 2026-10-05 P0派生并行批次

19号报告记录四版定向仿真、源冻结、TD到bitgen、正时序及62物理IO/五约束核验已完成。共用统计Icarus/Questa1/1；A各4/4及末点补强；B Icarus完整流/divider2/2、Questa同源首次完整流1/1；控制/C各2/2变体并含ACK/NACK。A的CDC/8192采样、B的720行逐字节打包、C的116项独立表与外部SCL/SDA波形分别验证，模型/运行告警和单会话许可失败保留。尚不替代正式应用全量回归或本批板验。用户保持镜头/光照/目标固定按00→03→00复测→02→01，遮镜头/正常/白纸每版等2秒拍完整屏幕；A比较静态阶段数据而非异帧逐点等值。禁止Flash，仍待板测与有效方案迁回正式工程。

## 2026-10-05 根因定向验证与下一轮测量

新增桌面diagnostics/20261005_brightness_cause夹具，Icarus5/5、Questa4/4通过；不替代原全量回归、TD或板验。覆盖RAW全码/四位置、插值全灰阶/两Bayer行、AWB低值及端点、打包/跨字选择、真实I²C ACK/NACK与旧AE请求。DDR注入夹具只测字节逻辑，厂商FIFO黑盒；AWB使用行为RAM替身。失败预期均修在新TB，生产源不改，运行告警保留。详见[18号报告](18_brightness_cause_audit.md)。

已收遮镜头、正常、白纸三张照片及有效RGB统计；尚缺下载日志、白纸完整状态行和长期稳定性。下一轮在独立观察候选中增加RAW/插值后/AWB后统计、帧号/有效拍计数及I²C错误/关键寄存器读回，先仿真、唯一正式入口TD，再由用户PROGRAM_SRAM；未生成该候选，禁止Flash或未经证据固定扣黑位。

## 2026-10-04 当前板测记录入口

本次工程整理新增 [RGB诊断板测记录表](../docs/RGB_DIAGNOSTIC_BOARD_RECORD.md)。用户记录实际候选路径/哈希/下载日志后，先在 `M0 S0 E0 B1`、`N400 V1` 下取得正常、遮镜头、恢复场景，再做K1/K2、拨码、OSD、红色统计与5/30分钟检查。所有结果目前未测；现有离线通过记录不等于新板测通过。新版固定撤防，不执行下文历史报警候选的完整安防预期。后续路线见 [工程总览](../docs/PROJECT_OVERVIEW.md)。

## 2026-10-04 当前独立RGB诊断候选

真实源/日志在独立wangyao-brightness工作区，桌面只是副本。七完整720p帧与局部帧/恢复/复位、1024采样独立模型、均值/min/max/D/H、帧内冻结、文字/参考块/同步通过；正式wrapper验证六层路由、全HDMI帧提亮前tap和原按键/模式/风格/撤防。Icarus27/27、Questa20/20、TD到bitgen通过，setup+322ps/hold+20ps/TNS0/0违例/STA95.62%；厂商黑盒/行为RAM及原约束告警限制保留。

下一步由用户自行JTAG PROGRAM_SRAM选择明确新诊断bit，禁止Flash；M0 S0 E0 B1、N400 V1后拍遮镜头和正常场景全屏，读取A/L/H和D/H、比较左右及纯黑参考块，记录下载日志和5分钟稳定性。所有数字是处理后HDMI RGB，不是RAW黑位。详见`bitstream_archive/notes/rgb_diagnostic_20261004.md`。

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

- 2026-10-03 用户初步板测反馈：亮度左右对照的右半明显更亮、清楚不少。记为定性可见度改善，不记颜色、过曝、噪声或稳定性通过；仍待实际 bit 路径、BitWriter 日志、同帧照片与固定光照下的暗部/亮部对照。
- 2026-10-03 亮度诊断独立分支：新增 HDMI 左右对照 RTL 和 `tb_brightness_compare`，Questa Starter 2024.3 全量 13/13 通过，编译 0 errors/0 warnings。TD 完成综合、布局、布线、bitgen，setup +40 ps、hold +20 ps，TNS 0、0 违例端点，STA coverage 96.13%。候选 bit SHA-256 `3B5B5430AA69966B1732F8D99F6C5981B40A042B13EEC0AB5F4050E3ABC39294`；尚未写板。由用户按检查点 README 在 M0 固定光照下拍摄同帧左右比较；结果不能用仿真替代。
- 2026-09-30 K1-only 源码：`mode_control` 保留 K1 模式状态机和帧首提交，KEY2/3/4 不再改变布防、计数或阈值；`tb_mode_control` 分别施加三个按键并检查无动作，`tb_vision_app_top` 检查撤防、默认阈值、K1 模式与 CDC 元数据。Questa Starter 2024.3 全量编译 0 errors/0 warnings，12/12 通过。正式 TD 重跑综合、布局、布线和 bitgen：setup +6 ps、hold +20 ps、TNS 0、0 违例端点，STA coverage 96.12%。用户板级反馈 K1 选择正确，KEY2/3/4 无反应；本次没有下载日志或逐次状态行记录。
- 2026-09-23 用户板级反馈：18:55 的 P1 bit 实时画面和 KEY1 数字切换正常，但红色物体在 M1/M2 仍呈红色，灰度/边缘未通过。针对 AWB 帧首与有效像素错开的情形补定向测试，原 RTL 失败，修复后 Questa 全量 12/12 通过（vlog 0 errors、0 warnings）；TD 正式工程重新路由 setup +3 ps、hold +20 ps，并生成独立候选 bit。下一步由用户上板核实画面模式，当前不计为板级通过。
- 已完成：静态检查同步复位敏感表、OSD 源码中无 `/` 或 `%`、TD 工程文件列表包含新增 RTL；Questa Starter 2024.3 全量编译 0 errors、0 warnings。
- 行为仿真实际通过（12/12）：`tb_alert_control` 50 ns、`tb_gray_96` 35 ns、`tb_red_mask` 25 ns、`tb_video_mode_mux_96` 36 ns、`tb_target_stats_96` 100 ns、`tb_key_control` 95 ns、`tb_mode_control` 70 ns、`tb_motion_intrusion` 50 ns、`tb_frame_metadata_cdc` 91 ns、`tb_xt_osd_overlay` 65 ns、`tb_xt_video_pipeline_96` 60 ns、`tb_vision_app_top` 105 ns。
- 测试平台时序复核：对同步 RTL 统一在下降沿施加激励，并在上升沿非阻塞赋值稳定后检查；帧完成信号按单周期脉冲验证。该修复只改变 testbench，未修改应用 RTL。
- 2026-09-23 当时已完成 TD 综合、布局布线与正裕量时序检查；当时 JTAG `PROGRAM_SRAM` 因下载器 USB 打开失败而未完成。之后用户已报告 K1-only bit 短时上板符合模式与按键预期，详见本节首条；BitWriter 成功日志和完整板级签核仍未收到，严禁 Flash 写入。
- 下一版：2026-09-23 Questa Starter 2024.3 全量 12/12 通过，vlog 0 errors、0 warnings；TD 6.2.178840 重新完成综合、布局、路由和 bitgen，setup +5 ps / hold +20 ps，TNS 0、0 FEP，STA coverage 96.13%。`xt_video_pipeline_96`、`target_stats_96`、`motion_intrusion`、`alert_control`、`frame_metadata_cdc` 和 `xt_osd_overlay` 均在正式工程 elaboration 中出现。`check_timing` 仍有原工程时钟/DDR IP 警告及被异步时钟组覆盖的 FIFO `set_max_delay`，保留风险记录。用户明确要求自己操作板级，本任务不下载 bit。


## 2026-10-24：L04 AE56 结果与保留项

新增 9/9、原有 27/27、独立顶层 1/1 仿真及 16/16 候选审计通过。TD 综合/布局布线/bitgen 完成，SWNS +0.123ns、HWNS +0.020ns、TNS 0、STA coverage 96.26%。用户确认普通室内 AE 效果，并对光照稳定、明暗切换和通信/显示使用检查反馈无问题。完整 CDC/MTBF、仪器延迟校准、异常注入与长期量化测试仍不作为已完成签核。见 [板测记录](../fpga/experiments/20261024_video_extensions_L04/BOARD_ACCEPTANCE_20261024.md)。
