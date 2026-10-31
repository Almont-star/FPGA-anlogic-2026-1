## 2026-10-31：双板最终源码版

固定 AI L11 + VIDEO L10B；无人 AI A/B/A 通过，耗时减少约 13.5%，有人脸与视频 UPD 尚待验证。模型和协议不变。详见 [最终版](../release/FINAL_20261031/README.md)。

## 2026-10-30：L08–L10B 工程进度

新增结果保留和 LPF1 分段计时、L09 等价软件候选、SW1 AI 模式与 K1 双 bank 优先抓拍，并将 UNKNOWN 报警改成 2 kHz 五秒音调。用户已确认 SW1/K1 正常，UNKNOWN 发声和响度正常。五秒持续时间/关模式静音/十分钟运行以及 L09 正式性能 A/B/A 仍单独待验。

当前入口：[L10B 配对文件与操作](../release/L10B_20261030/README.md)。AI/模型复用，不重写模型 Flash；原封存证据未改写。

# 05 Progress — 当前状态

## 2026-10-20：20获用户画质确认，迁入main

用户明确反馈“20有很大进步”并要求上传main、开始AI讨论。正式源与20的220项实现输入核对一致（Git仅作文本换行转换）；保留原bit、19对照/17回退和离线证据，不混入18或SC520实验。Icarus27/27、Questa20/20、RAW/原生720p及24组合/顶层集成通过；setup +0.330ns、hold +0.020ns、STA96.27%。完整板级功能与长时稳定尚未全部签核；本轮不加AI逻辑。用户随后明确AI目标为人脸检测、登记身份A/B/C绿框/陌生人红框；详细待定项见00需求真源。详见[26号检查点](26_sc500_20_board_checkpoint.md)。

## 2026-10-06 08/C8获用户确认显著提亮，保存图像清晰矫正分支

用户提供06正常、08正常/暗场三张照片并确认“非常大的提升”：HDMI网格均值21/22/21→63/64/58，08暗场0/1/0，N400/V1。成功bit SHA EF5FBA8DE4975FEF184FF803041BD535118B33DE4615AC93871785FFDB5B451D，原离线验证不变。保留`codex/image-clarity-correction`回退分支；[24号板测与整合建议](24_clarity_correction_checkpoint.md)。照片仅本地，不公开上传；实验源/成功bit/证据/数值报告保存GitHub。粒状噪声和偏色仍可见，07/白纸/06恢复/下载日志/长时稳定未齐，不称最终发布或光学清晰度修复。建议先最小迁入最新全功能ISP、旁路旧HDMI提亮避免叠加，再回归和画质调参；本轮未实际迁移、改main、烧录或提交P0.al。

## 2026-10-06 黑位/阴影提升三候选离线通过（待用户板测）

三个子智能体并行，父代理串行Questa与交付审计。06/C6旁路、07/C7扣64、08/C8扣64+RAW阴影曲线，两仿真器各5/5；真实ISP每版1训练+3测量720p，训练X243单列、后三帧无X。TD setup+1.315/+0.987/+1.055ns、hold均+0.020ns，TNS0/0违例，STA95.72～95.75%非完整签核；62IO/五约束/源冻结通过。统一[测试教程](../bitstream_archive/test_versions/blacklevel_tone_20261006/README.md)，[23号报告](23_blacklevel_tone_experiment.md)。08局部12倍阴影增益有噪声/偏色/量化风险，07预计更暗。先06→08同场景和08遮镜头，再补控制；尚无实物改善或全功能正式迁移结论。P0/正式源/旧包不变，无烧录/暂存/提交/推送。

## 2026-10-06 04/05首轮实物数据（配置读回正常，正常/暗场已齐）

用户确认04的S持续增加；照片I74/A1D0/N0/T0、D1/O1，15项读回均V1、扫描A3C/N0/T0。ID EE27，VTS1000、曝光1990半行达到2×VTS-10上限，手动AGC 0B、模拟4x/数字1x。只证明04本次运行，04新I²C层不能替旧控制器签核。05正常与补充暗场均V1/E0/N2000/B38400/L2D0/W8V1，用户确认F持续增加；RAW四相位正常81/96/96/86，暗场64/64/65/65，均值差17/32/31/21。暗场测量已齐，无需重拍；优先规划隔离黑位校正/温和曲线对照，不直接永久扣64，不增加锐化。本轮复用RAW子智能体只读辨图。详见[22号实物报告](22_config_blacklevel_board_findings.md)，三原图副本/哈希在bitstream_archive/board_results/config_blacklevel_20261006。没有RTL/bit/约束变更、构建、上板或Git提交/推送；旧189项交付包和P0保留，唯一根因/新修复/正式迁移/长时验收未完成。

## 2026-10-05 配置读回/黑位测量新批次（两bit交付，待短时板测）

三个子智能体协作完成两个P0隔离副本：04实际I²C应答/15寄存器读回，Icarus6/6、Questa5/5；05 RAW四相位/8有效帧均值范围，两仿真器各5/5。最终C4 r3 setup+1.188/hold+0.020ns，C5 r1 +0.012/+0.020ns，TNS0/0违例，STA95.40/95.32%。05仅12ps余量只作短时诊断。C4 r1时序失败、r2虚拟别名扩大例外，两版拒交付；r3精确新增CDC SDC审计249+1+1跨域路径，本地/第二级仍普通时序。62IO/五原约束、P0191/正式源435/旧四bit与四候选冻结SHA核验通过。两bit、教程、报告/证据在[04/05测试包](../bitstream_archive/test_versions/config_blacklevel_20261005/README.md)，详见[21号报告](21_config_blacklevel_batch.md)。先04完整表，再05遮/正常两图；未定位唯一根因、不扣64、不迁正式工程、未烧录/提交/推送。

## 2026-10-05 并行批次板测：RAW阶段低值与暗底已观测

已收A版正常/遮镜头/白纸三张有效四阶段照片，RAW10均值80/65/105；AWB后与HDMI端RGB均值分别20/20/20、14/15/15、26/27/27，三组W/H相同。当前未见主要后级整体压暗，调查优先转向Sensor实际配置/ACK/关键寄存器读回与黑位校准；约65暗底不能直接认定固定扣64。照片副本/哈希及分析见[20号板测报告](20_parallel_board_findings.md)。00/03/02已有初步照片反馈，但无下载身份、00回测、配置读回及长时验收；本轮仅文档与照片，不改RTL/bit、不烧录/提交/推送，不称根因已唯一定位。

## 2026-10-05 并行亮度批次（四bit已交付，待板测）

用户授权三个子智能体并行，四个P0派生候选控制4x/RAW分阶段观测/AWB unity/Sensor请求8x均完成定向Icarus/Questa和TD到bitgen。setup分别+1.014/+1.068/+1.030/+1.154ns，hold均+0.020ns，TNS0、0违例，STA93.01%～95.78%不称完整签核。四bit及详细教程在bitstream_archive/test_versions/parallel_brightness_20261005；报告见[19号报告](19_parallel_brightness_batch.md)。P0 191及正式源/旧bit435保护文件不变，62物理IO/五约束匹配；无烧录/提交/推送。待用户00→03→00→02→01同场景板测，根因与迁回正式工程尚未完成。Questa受单会话许可限制串行，开发/Icarus/两路TD并行。

## 2026-10-05 亮度根因排查第一轮：三组照片与定向仿真

- 用户确认两张分别为遮镜头/正常，并追加白纸照片；有效网格1024点，RGB均值分别14/15/15、17/17/17、48/50/49，白纸最大73/75/73。确认亮目标响应，不再把14～25范围外推到所有场景。下载身份/完整状态/长时验收仍未齐备。
- 直接编译独立工作区正式源，新增桌面诊断夹具：RAW解包/高8位、BGGR插值、AWB灰阶、DDR字节选择、实际I²C配置路径。Icarus5/5、Questa4/4通过（Questa不运行FIFO黑盒字节夹具）；vlog零错误/警告，运行时原接口/模型告警保留。17个生产/模型输入和Questa19个编译输入执行前后同SHA，非原27/20全量回归。
- 复现配置可靠性隐患：全部NACK也可完成初始化；上电不自动写AE3000，旧N2/J14增益修改会连带写AE3000，超过未扩展VTS1000时1990上限。未证实板上发生，不能认定唯一根因。手册确认Sensor无自身AEC/AGC。
- 本轮仅新增夹具/报告和记录照片，生产RTL、寄存器表、P0、旧bit保持；不生成bit、跑TD、上板、提交或推送。详细报告[18号根因排查](18_brightness_cause_audit.md)。下一步采集RAW/ISP前后统计与I²C错误/读回，定位后再修复；本轮报告真源在桌面md/，独立工作区未作本轮写入。

## 2026-10-04 工程总览与后续路线落地（文档整理）

- 新增 [工程总览](../docs/PROJECT_OVERVIEW.md)，汇总历史对话、两个工作区、功能/验收边界及基础回退、画质回退、RGB诊断三个版本；最新源码仍在独立工作区，桌面源码未切换。
- 新增 [RGB诊断板测记录表](../docs/RGB_DIAGNOSTIC_BOARD_RECORD.md)，列明候选身份、正常/遮镜头/恢复场景、RGB十六进制原值、功能和5/30分钟记录。当前全部待填写，不新增板验通过结论。
- 后续顺序：用户采集有效RGB数据 → 分析灰底/曲线 → 基础画质确定后调细节 → 当前功能验收后规划安防。免反复调焦及实际视野扩展另作评估。
- 本轮仅编辑文档/导航，保留P0既有.al改动、RTL、约束、所有bit和独立工作区；不重新构建、不写板卡、不合并或提交/推送。

## 2026-10-04 当前：RGB黑位／提亮诊断候选（桌面源码未切换）

- 用户反馈完全遮镜头原彩深灰、M2背景纯黑，授权独立诊断。真实源码仍在`C:/Users/35087/.codex/worktrees/wangyao-brightness/FPGA-anlogic-2026-1`的正式xt_vision入口，本地分支未提交/推送。左旁路右温和曲线，新增提亮前HDMI RGB网格均值/min/max/N/V/D/H和参考块；诊断固定旁路降噪锐化，不改Sensor黑位/曝光/白平衡、按键/检测/撤防。
- 定向3/3、完整Icarus27/27、Questa20/20通过；TD r1到bitgen完成，Slice14764（69.59%）、LUT13188、FF12039、ERAM33、DSP11，setup+322ps/hold+20ps/TNS0/0违例/STA95.62%。217源冻结、35仿真支持、73IO/五ADC/SDC和1365保护文件核对；原告警保留，非完整签核。
- 桌面副本`bitstream_archive/test_versions/wangyao_rgb_diagnostic_20261004.bit`，SHA-256 `36FC332D097EDEB136FC6D2F5821ED67033D5D0CAA503011437065AE151E309A`；报告/教程`bitstream_archive/notes/rgb_diagnostic_20261004.md`。旧成功bit及P0.al本地变更保持。未上板/Flash/提交/推送；下一步M0 S0 E0 B1、N400 V1下拍正常与遮镜头全屏，不把HDMI RGB数值当RAW校准。

## 2026-10-04 当前：轻度降噪/锐化待板测候选（桌面源码未切换）

- 用户授权在温和亮度版继续优化。独立工作区 `C:/Users/35087/.codex/worktrees/wangyao-brightness/FPGA-anlogic-2026-1` 的正式xt_vision入口增加水平1×3近似亮度中值限幅降噪/限幅锐化，仅M0/S0与M1/S0处理，其他模式/风格和OSD保护；原曲线、按键、统计阈值、曝光不改。不是自动对焦或广角。
- Icarus26/26、Questa19/19及追加检查通过；TD r2到bitgen完成，Slice14549（68.58%）、LUT6 13109、FF11808、ERAM33、DSP11，setup+407ps/hold+20ps、TNS0/0违例、STA95.59%。216构建源冻结、73IO/旧约束相同，原告警保留，未完整签核或板测。
- 新bit副本 `bitstream_archive/test_versions/wangyao_detail_mild_20261004.bit`，SHA-256 `33ACA7AE4887399E170FAC436356250FC3CC4C61C1BDADD502C048F8596DAA76`；详细报告 `bitstream_archive/notes/detail_enhance_20261004.md`。旧温和版及P0/队友原样保留，桌面原RTL/.al未覆盖，不自动写SRAM/Flash/提交/推送。

## 2026-10-04 用户确认白雾改善，对焦/视场/增强要求审查

- 用户提供新照片，确认温和全画面版白雾改善；仍缺完整bit/OSD/日志和长时验收。本轮保留温和参数，不改RTL/寄存器、不生成新bit。反馈同步在 `bitstream_archive/notes/mild_brightness_20261004.md`。
- 用户要求30cm～3m无需反复对焦、扩大实际视场而不是小窗口；自述镜头手动旋转。已审查同尺寸720p采集/HDMI，无FPGA数字放大；官方6504资料为4mm/F2固定光圈/手动对焦（实物型号待确认），Sensor手册HD为2×2分箱/裁切，不能承诺软件30cm～3m免调焦或显著横向广角。
- 官方指南扩展为风格化或视觉增强，举例边缘/填充，自动图像质量调节另为可选进阶，没有强制自动对焦。详情 `bitstream_archive/notes/focus_fov_review_20261004.md`；P0/旧bit保留，未上板/提交/推送。

## 2026-10-04 全画面温和提亮（最新独立候选，桌面原源码未切换）

- 用户确认强对照右半更亮、更清楚，但像蒙雾，要求不再对照、直接修改。独立工作区 `C:/Users/35087/.codex/worktrees/wangyao-brightness/FPGA-anlogic-2026-1` 的正式xt_vision入口改为全画面温和曲线（原始值与旧强曲线各半），无中央白线；队友按键/风格/统计/曝光/阈值不改。
- Icarus25/25、Questa18/18通过，TD综合/布局/布线/bitgen完成；Slice14215（67.00%）、ERAM33、DSP11，setup +268ps、hold +20ps、TNS0、0违例、STA95.62%，不称完整签核。215构建源前后哈希一致、73IO及约束不变。
- 新候选副本 `bitstream_archive/test_versions/wangyao_mild_full_20261004.bit`，SHA-256 `6C18D8621D3EEC3CF288338464EA940D18FA64294A194F1100CB32E995F31119`，详细报告 `bitstream_archive/notes/mild_brightness_20261004.md`。新版减轻发白的实际效果和稳定性待用户板测。桌面原分支/P0本地.al变更/旧成功bit保留，无自动上板/提交/推送。

## 2026-10-04 队友分支独立复现与亮度整合（桌面源码未切换）

- 已获取 `origin/wangyao` / `669c6db`，在独立本地分支 `codex/wangyao-brightness` 复现，工作区 `C:/Users/35087/.codex/worktrees/wangyao-brightness/FPGA-anlogic-2026-1`。原样优化版Icarus24/24、Questa17/17、TD到bitgen通过；她已完成K1四模式、K2六风格、SW1分组和SW4对比度及资源优化候选，报警/K3/K4实际用途尚未完成。
- 正式xt_vision入口接回优化源码并整合左原样/右提亮对照，Icarus25/25、Questa18/18、TD综合/布局/布线/bitgen完成；Slice14395（67.85%）、ERAM33、DSP11，setup +113ps、hold +20ps、TNS0、0违例、STA95.61%，并非完整时序签核。215构建源前后哈希一致，73项IO和五个ADC/SDC不变。
- 新bit副本 `bitstream_archive/test_versions/wangyao_brightness_compare_20261004.bit`，SHA-256 `5A468BB5AB790895B001AEC59AA26382647EF3C0A3CB90B3C98E195D4BC2E2DA`，仍待用户板测。详细说明在 `bitstream_archive/notes/wangyao_review_20261004.md`；源码/真源md在独立工作区。桌面原分支、已有源码/P0本地.al变更、K1-only成功bit均保留，没有自动上板或推送。

## 当前里程碑（2026-09-30）

- 赛题二基础功能检查点已形成：正式工程 `fpga/xt_vision/td_project/camera_to_dsi_display.al` 对应 K1-only 配置，板验文件为 `fpga/xt_vision/board_checkpoints/20260930_k1_only_controls/xt_k1_only_20260930.bit`，SHA-256 `4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`。
- 用户短时上板反馈：摄像头实时画面可显示，K1 模式选择正确，KEY2/3/4 按下无可见反应，符合此版约定。M0 原彩、M1 灰度、M2 黑白边缘、M3 原彩外观的安防占位模式；此版持续撤防，不宣称报警功能完成。
- Questa Starter 2024.3 全量仿真 12/12 通过；TD 6.2.178840 完成综合、布局、布线和 bitgen，setup WNS +6 ps、hold WNS +20 ps，TNS 0、0 违例端点，STA coverage 96.12%。
- 该结论仅为基础功能的短时验证，不是赛题完整验收或 `release/` 发布。仍缺 BitWriter 成功日志、逐次模式状态记录、5/30 分钟运行与误报测试；原工程时钟/DDR 约束警告及很小的时序余量尚待复核。使用说明见 `docs/P1_BASIC_USER_GUIDE.md`。

## 2026-10-03 亮度诊断（独立候选，初步板测）

- 用户在相同照明条件下比较 P0 与 K1-only，报告两者都相似地偏暗，并明确现场人眼观感已很亮。这降低了新增 K1 模式处理作为唯一原因的可能性；不能把环境照度不足作为已证实原因。
- 代码审查显示两版共用 720p60 摄像头初始化和 AWB 主链路，RAW10 取高 8 位，未发现显式伽马/暗部显示曲线。P1 `ae_set` 默认曝光 3000 与 P0 的 1990 不一致，但两版初始化寄存器相同，当前不能把此差异直接判为上电偏暗的原因。
- 在 `codex/brightness-diagnostic` 独立分支增加仅作用于 HDMI 的左右对照：左半原样，右半近似 sRGB 曲线，中央白线；目标统计输入不变。Questa Starter 2024.3 全量 13/13 通过，编译 0 errors/0 warnings；TD 6.2.178840 完成综合、布局、布线与 bitgen。最终 setup WNS +40 ps、hold WNS +20 ps，TNS 0、0 违例端点，STA coverage 96.13%。候选 `fpga/xt_vision/board_checkpoints/20261003_brightness_compare/xt_brightness_compare_20261003.bit` SHA-256 `3B5B5430AA69966B1732F8D99F6C5981B40A042B13EEC0AB5F4050E3ABC39294`。该 bit 在生成时尚未上板，始终不替代 2026-09-30 成功检查点；用户板测方法见该检查点 README。
- 随后用户反馈：左右对照画面中右半“明显更亮，现在清楚不少了”。这支持显示端亮度曲线能改善当前可见度，也表明至少部分暗部信息已保留在视频数据中；**尚不能据此证明根因仅在显示曲线**。尚未收到实际所选 bit 路径、BitWriter 日志或照片；偏色、亮部过曝、噪声、各模式及长时稳定性仍未验收。当前仍为诊断候选，不替换 K1-only 基础功能检查点。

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

## 待办

1. 固化基础功能证据：保存 BitWriter `PROGRAM_SRAM` 成功日志、文件路径及哈希、M0→M1→M2→M3→M0 的逐次状态行/视频，并至少连续运行 5 分钟。若研究旧版首按异常，必须分别记录旧 bit 和本版，不混用结论。
2. 用空场、红色目标在 ROI 内/外及不同光照检查青色 ROI 框、绿色目标框、`T` 状态，确认大绿框是否由聚合统计或误检造成；记录重现条件。
3. 在**新分支**逐个恢复 KEY2/3/4 与布防、阈值、清计数，先核查物理按键/管脚和单键仿真，再做报警、LED、蜂鸣器板验；不破坏本次 K1-only 检查点。
4. 复核正式顶层连接、时钟/DDR 约束与 +6 ps 的 setup 余量，完成 30 分钟稳定性、误报测试和完整验收后，才能考虑 `release/` 产物与最终交付。

## 已知问题

- 旧 ModelSim 10.7 仍无许可证环境；Questa Starter 2024.3 使用 `SALT_LICENSE_SERVER` 已完成 12/12 用例回归。本开发环境未发现 `iverilog`/`verilator`。
- JTAG `PROGRAM_SRAM` 已以 `download -mode jtag` 对下载器 0 发起一次验证，报 `PRG-9505 USB device open error` 并以 `PRG-9525 Chip validation failed` 结束；未写入 SRAM，未触及 Flash。
- `vision_app_top` 已建成并被列入工程，但正式 `design_top_wrapper` 未例化它；正式工程直接接入 `key_control`、`mode_control`、`isp_top`、统计/报警、CDC 和 OSD。后续若要整合顶层，须单独验证，不能以 `tb_vision_app_top` 通过代替正式顶层验证。
- P0 的 `.al` 有用户未提交工作树状态，必须保持原样，不能纳入本轮提交。
- 新版 HDMI 像素时钟最差路径仍在官方 `hdmi_mixer`，setup 裕量仅 +5 ps；`check_timing` 还报告原工程 I2C 派生时钟及 DDR IP PLL 频率核查项，FIFO 的两条 `set_max_delay` 被现有异步时钟组覆盖。STA coverage 未达 100%，这些是进入 release 前需要结合板级与约束复核的残余风险。
- 2026-09-23 管脚审计：P1 新旧布线报告的 71 项 IO 名称、方向、位置和标准完全相同。用户照片显示 HX1P35A V1.0，与手册第 4 页图相符；手册的 KEY、LED、蜂鸣器、摄像头和 HDMI 引脚表与约束相符。正文一处 HX1P35C 是文字差异，另有 HX1P35B 原理图不得套用。完整 A 板同修订版原理图仍待取得；本任务未写板卡，见 `03_pinmap.md` 与 `09_board_acceptance.md`。


## 2026-10-24：L04 AE56 非 AI 功能检查点

用户确认自动调节明显改善，并反馈光照稳定性、明暗切换和调节期间通信/显示没有问题。按用户要求以“除ai内容均已完成”提交 main。最新工程入口、板测范围及验证证据见 [L04 README](../fpga/experiments/20261024_video_extensions_L04/README.md)。AI 模型及最终内容仍待继续；完整 CDC/MTBF、仪器级延迟标定不在完成声明内。
