# 21 摄像头配置读回与RAW黑位测量批次

日期：2026-10-05。接续[20号板测分析](C:/Users/35087/Desktop/FPGA-anlogic-2026-1/md/20_parallel_board_findings.md)，用户授权继续并行实现。04（C4 r3）与05（C5 r1）已完成仿真、TD综合/布局布线/bitgen、交付资格核验并复制，等待用户短时板测。C4 r1/r2均拒绝交付，05仅12ps setup余量。没有烧录、Git暂存/提交/推送或正式应用迁移。

## 最终交付与下一步

交付目录：`C:/Users/35087/Desktop/FPGA-anlogic-2026-1/bitstream_archive/test_versions/config_blacklevel_20261005/`。包含两份bit副本、[README操作教程](C:/Users/35087/Desktop/FPGA-anlogic-2026-1/bitstream_archive/test_versions/config_blacklevel_20261005/README.md)、本文副本REPORT.md、身份/哈希清单、最终TD/CDC报告、仿真/失败日志及关键源快照。以`verified_candidates.json`和`package_manifest.json`核对，不使用实验目录里的临时bit。脚本和绝对路径是本机复现记录，不是无需P0/vendor IP即可独立编译的便携工程。

| 文件 | 最终构建 | 仿真Icarus / Questa | setup / hold | Slice / STA coverage |
|---|---|---|---|---|
| 04_sensor_register_readback.bit | readback_20261005_r3，196项冻结输入 | 6/6 / 5/5 | +1.188 / +0.020ns | 13635（64.27%）/ 95.40% |
| 05_raw_bayer_measure.bit | bayer_20261005_r1，195项冻结输入 | 5/5 / 5/5 | +0.012 / +0.020ns | 14527（68.47%）/ 95.32% |

两者setup/hold TNS均0、违例端点均0；62条物理IO与P0逐项一致，五个原约束SHA一致。04 LUT6 11365、FF15145；05 LUT6 11944、FF15340；两者ERAM39、DSP8。bit均1,789,539字节，复制后SHA复核：

- 04：`60AC9BB6233573D3A9F14A650B4F80893D460FECB9A68F2AD117BA334893D71A`
- 05：`A806DCC07318BD919B8E59B2C008D8C21FFAE70B024BB1700E28530282F3687A`

最终C4约束审计：249条payload、req/ack各1条，全部Dominated、Shadowed/Ignored均0；10ns上限最差余量分别+8.173/+9.082/+9.386ns。已检查全部报告的起终时钟，仅精确跨域路径。req第二级按13.333ns预算、setup+12.482/hold+0.197ns；ack第二级按42ns预算、setup+40.696/hold+0.151ns。本地准备/邮箱及视频DDR未纳入新增例外，精确异步路径的hold切除语义见下文，不冒充普通hold通过。

保留的限制：C4初次启动timer有4条named-clock尚未匹配警告，后续重放/最终实际249+1+1路径证明生效，未删警告；既有MIPI/DDR时钟、PLL IO、混合时钟fanout警告保留。C4 final health有2条dangling node（SDA pad ts、AWB内部综合节点）、0 no-path约束；原FIFO两项max-delay被原clock_groups覆盖，未改原约束。STA coverage未达100%，不称完整时序/CDC/电气签核；05 setup仅12ps，不保证长时稳定或正式合入。

保护复查：P0191、正式源/旧bit435、上一批四候选192/195/192/192冻结源及四bitSHA全部不变。C4所有最终RTL/TB与仿真输入同SHA；仅实验`.al`/第六SDC在r2/r3调整，早期agent `production_freeze.json`为历史入口快照，当前构建冻结以r3 `source_manifest.json`为准。构建/仿真/资格脚本及新增SDC随包保存，旧失败不覆盖。

用户先测试04：下载成功后等3秒，拍完整15行配置表，并确认S扫描号持续推进。随后05只需遮镜头、正常场景各一张，等待W8/V1；不要同时调镜头/曝光/增益。两者用于定位而非画质修复，不要求重拍旧A三场景。收到读回/相位数据后再选择通信、曝光/增益或黑位/曲线修复；有效方案另做正式工程全量回归，才考虑合入与Git推送。

## 目标与范围

A版三场景显示RAW输入已偏低、遮镜头仍有约65码值暗底，AWB后至HDMI均值未再次明显下降。新批次只增加可观测性，不主动调曝光、增益或曲线，不据单张照片扣64，不实现自动对焦或广角。

两个隔离副本在`fpga/experiments/20261005_config_blacklevel/`：

| 候选 | 方向 | 关键边界 |
|---|---|---|
| config_readback / 04 | 初始化应答统计、首失败位置、15个关键寄存器循环读回、HDMI状态表 | 替换副本的I²C传输层以验证标准读序列；不改116项寄存器表和曝光/增益请求，不能称纯被动旁路 |
| bayer_measure / 05 | RAW坐标四相位均值/min/max及最近8个有效帧均值范围 | 仅观察RAW，不校准、不扣黑位；P00/P01/P10/P11表示坐标奇偶相位，不猜实物颜色排列 |

原P0、正式成功工程、独立wangyao工作区及上一批00～03保留。唯一正式开发入口不变；这些是诊断副本，不是正式工程迁移或新的基础功能完成版。无自动SRAM/JTAG或Flash、无Git暂存/提交/推送。

## 官方资料核对

本地官方来源：`C:/Users/35087/Desktop/FPGA-local-tools/安路资料/03_补充文档/SC500CS_数据手册_V1.8.pdf`。主代理按PDF技能完整阅读相关指令，并视检p14及p23～25；p13/p15相关文本已核对。

- 表1-4：SID低时7位设备地址36；工程发送的写地址字节6C、读地址6D与此对应，不改SID或物理连接。
- p14读协议：START、6C、地址高字节、低字节、repeated START、6D、单字节数据、主机NACK、STOP；地址阶段和读阶段的从机应答分别检查。
- 表1-5标准模式：低电平至少4.7μs、高电平至少4.0μs、停止到启动间隔至少4.7μs；拟用120个名义24MHz周期半拍。现TD报告PLL约23.810MHz，实际名义100kHz总线约99.2kHz，电气边沿和上拉仍需实物验证。
- 表1-6 Sensor ID寄存器3107/3108，手册列EE/27；读出不一致只能记录，不伪装为已确认型号。
- 表2-2曝光编码由3e20低4位、3e00、3e01、3e02高4位组成，单位半行，最大2×VTS-10；读回扩展位前不能把低位编码视为全部曝光值。
- 表2-3与p23：手动AGC控制涉及3e03低4位B；模拟增益3e08/09、数字增益3e06/07。当前初始化没有显式写3e03和数字增益，不能从请求4x推断实际最终增益。

本批只读这些值，不写入猜测的默认值；不修改官方PHY、DDR、PLL或五个原约束文件。**C4 r2明确新增第六个候选专用诊断CDC约束文件**，范围和语义见下节，不能再称本批“完全不修改约束”。

## 请求值与待读回值

保持原控制4x表：0100=01、320e=03、320f=E8、3e00=00、3e01=7C、3e02=60、3e08=0F、3e09=20。表中其余寄存器顺序及启动后10ms延迟保持。

拟扫描15项：3107、3108、0100、320e、320f、326d、3e20、3e00、3e01、3e02、3e03、3e06、3e07、3e08、3e09。326d/3e20/3e03/3e06/3e07没有本表显式请求值，必须保留“待读回、无预设相等结论”。

## 执行状态

两方向已完成离线交付资格核验，最终结果见上方。以下保留分阶段过程及失败审查；仿真由子智能体并行开发/运行Icarus，Questa受单会话许可由主代理串行，TD各自冻结后独立构建。

### 已完成的C5离线验证

- Icarus最终`final_r3`及Questa`final_c5`均5/5 PASS：native统计3,771,973次检查，HDMI两级流水1,848,985次检查，另有首有效拍同user/有效间隙、CDC忙/停钟/任侧复位、RAW停钟复位清8帧历史。
- Questa编译0 errors/0 warnings；5个运行各有1条`+acc`关闭部分优化警告，全部0 errors。源码/TB实际输入前后哈希一致；未知厂商模块忽略的partial-wrapper elaboration不等于完整DDR/PHY仿真。
- TD `bayer_20261005_r1`完成综合、布局、布线及bitgen。SWNS +0.012ns、HWNS +0.020ns、TNS0，setup/hold违例端点均0，STA coverage95.32%。Slice14527（68.47%）、LUT6 11944、FF15340、ERAM39、DSP8；195个构建源前后SHA一致。
- **setup余量仅12ps，非常小**。最差布局路径来自新增8帧窗口history→payload比较链；本版仅用于诊断、待短时板测，不作为长期稳定性或完整签核。迁入正式工程前优先改平衡比较树/流水归约并重回归，不靠放宽约束掩盖。

### 测试过程中发现的问题与修复

C4新master初版的组合状态译码产生SDA毛刺，外部模型捕获伪STOP；这是真实的新实现RTL问题，已改SCL/SDA为I_clk寄存器输出。它不是已证实的旧工程实物偏暗原因。随后模型在最终主机NACK后把STOP前SCL再起升重复当NACK，修为一次NACK后等待STOP，保留外部协议断言。首次失败证据保留在批次`first_run_evidence/`及配置方向日志。

C5两次显示测试失败均在夹具：初始时比较未初始化上游值；新增同步释放后，夹具过早发布首次快照。只修测试门控/等待ready，不延长超时；失败日志保存。最终唯一RunTag回归通过，不覆盖成功或失败证据。

### 已完成的C4离线验证

- 配置核心Icarus/Questa各3/3 PASS，最终8个实际输入同SHA。主场景1452次检查：外部SCL/SDA独立核对116写事务、15地址读、repeated START、最终主机NACK/STOP、逐字节NACK、全部NACK、超时、无复位读回恢复、首失败历史、midTX/midRX复位重初始化与快照稳定。
- 默认HALF120、名义24MHz的时序测试：84个低段、83个高段、83个数据setup检查；低/高约5μs，START保持、Sr建立、STOP建立和tBUF均检查，SDA setup不小于250ns。额外错误夹具11次检查，覆盖写/读各4个字节阶段NACK及X/拉低总线超时、复位恢复。数字仿真不模拟上拉、电容或实物边沿。
- 显示/CDC：Icarus3/3、Questa2/2 PASS；4个native720p帧（3,686,400像素）、144,384个字体/状态字段检查，16个跨域交付快照，实际wrapper2943次检查。全部15个地址/有效位、无效`--`、N400、两级流水、帧内冻结及任侧复位已覆盖。
- C4合计Icarus6/6、Questa5/5；Questa最终编译与运行0 errors/0 warnings。最终master冻结后另重跑9个真实生产源的限定wrapper/core/master elaboration PASS；未知ISP/厂商IP仍为黑盒，不称完整板卡仿真。旧完整工程Icarus对加密源/嵌套注释不支持的失败日志保留。
- 主代理独立解析原116项初始化表，生成`golden_initialization.json`，与模型`golden_init.hex`逐项116/116相符；原表SHA不变。
- 15寄存器顺序读，不保证动态寄存器在同一瞬间，也不保证与RGB统计同一曝光帧。模型预置未写寄存器的非零值仅用于证明不盲猜默认值，不是Sensor真实复位默认值；模型不模拟0103的实际软复位副作用。

### C4 TD r1失败与r2约束审查

TD r1完成综合、布局布线和bitgen，但最终 **setup最差 -0.476ns、setup TNS -50.208ns、251个setup违例端点**。因此r1是“已生成但不合格”的诊断产物，明确拒绝交付/PROGRAM_SRAM；不能以仿真通过、bit生成或读回功能合理来替代物理时序验收。

r1暴露的是新增mailbox跨异步域holding→snapshot等路径按不相关时钟相位进行普通setup检查的问题。握手设计的稳定数据预算需要被明确约束和验证，不能仅凭“这是CDC”就把整域设为false path。为此，r2新增：

`fpga/experiments/20261005_config_blacklevel/config_readback/fpga/xt_vision/td_project/c4_diagnostic_cdc.sdc`

官方依据：[TD SWUG200 Timing Constraints User Guide](C:/Users/35087/Desktop/FPGA-local-tools/doc/SWUG/SWUG200_Timing_Constraints_User_Guide.pdf) §3.11、§5.3.2～5.3.3；[SWUG105 TCL Command User Guide](C:/Users/35087/Desktop/FPGA-local-tools/doc/SWUG/SWUG105_TCL_Command_User_Guide.pdf) §4.3.7、§4.4.10、§4.9.2～4.9.8用于导出SDC、虚拟网络解释、定向/例外/健康报告。主代理按PDF阅读流程核对具体语义，不猜新命令；当前安装版本不支持旧`get_regs -o`参数的工具调用失败已留档，最终脚本使用受支持的基础语法。holding在request翻转前冻结，直到同步ack返回才可更换；目的域捕获至少等待两个完整HDMI周期，名义预算26.666ns。r2拟以10.000ns `set_max_delay -datapath_only`限定以下三类路径，最终收紧与实际审计见后文：

| 源→目的 | r2拟采用的检查 | 未被切除的相邻逻辑 |
|---|---|---|
| `u_config_mailbox/holding*`→`O_snapshot*` | 10ns数据路径上限 | payload准备/发布、本地寄存器路径 |
| `req`→`req_sync[0]` | 10ns数据路径上限 | `req_sync[0]`→第二同步级及后续目的域逻辑 |
| `ack`→`ack_sync[0]` | 10ns数据路径上限 | `ack_sync[0]`→第二同步级及后续源域逻辑 |

按该工具文档，`-datapath_only`忽略这三类异步路径的相位/skew，**同时会切除这些精确路径的hold检查**；不把这个副作用隐藏为普通hold通过。它不是全时钟false path，也不是给视频或DDR整体放宽时序，第二同步级、视频/DDR及其余普通路径继续常规时序检查。10ns必须低于真实握手稳定预算，还须从工具实际报告核实命令对象匹配与生效上限，不只检查SDC文本或总体TNS。

原116表及五个原约束文件保持不变；第六个诊断SDC是本次**明确新增的实验约束**。TD `readback_20261005_r2`已完成bitgen，整体setup +1.338ns、hold +0.020ns、TNS0、0违例端点。但扩大异常路径报告发现`get_regs`对虚拟网络展开出holding/pending/core别名，payload例外实际包含795条路径，其中有本地路径；这不是预期的精确范围。因此r2也不交付，不能只凭总时序通过认可约束。

主代理用现有r2路由数据库进行只读STA探针：改为“源/目的时钟限定 + 必须通过holding/req/ack网络”的三条10ns上限，不设置整域例外。`cdc_scoped_exceptions.timing`确认payload仅249条（常量优化后有效位），req/ack各1条，全部Dominated、0 Shadowed、0 Ignored；数据跨域上限最差余量+8.604ns。本地路径不再纳入。原第二级查询显示req预算13.333ns、ack预算42.000ns及正hold。探针不是最终构建通过证据。

精确版本已写入候选第六SDC，`.al`内原时钟SDC在前、新SDC在后；最终`readback_20261005_r3`完整构建与独立导出约束、全异常路径报告、第二同步级报告和源/IO/时序资格核验通过，数值见最终交付段。r1/r2失败审查证据均保留，禁止选择它们下载。

已核对：原P0191、正式源/旧bit435保护文件，以及上一批四个候选各192/195/192/192冻结构建源未变。每个新候选外部总线/图像统计/CDC仿真、源冻结、TD到bitgen、正时序及62物理IO/五个原约束哈希比较已执行；C4最终r3的第六约束单独审计通过。

## 验证与实物限制

仿真必须独立于内部状态检查外部SCL/SDA：完整116项写事务、重复起始读、每字节NACK、最后主机NACK、STOP、异常总线/超时及复位。C5需覆盖相位独立值、最后采样像素、完整720p、partial/malformed不进入窗口、8帧窗口、HDMI和CDC对齐。

I²C应答不等于实际模拟增益测量，寄存器相等不等于画质达标；同样N/V/E有效不等于长期稳定性。新传输层若不支持SCL拉伸/多主机，应明确说明，保持原SCL OUTPUT约束。新实现任何异常均不得被cfg_done或无效寄存器值掩盖。

现由用户选04最终r3观察完整配置表；05用于追加暗场四相位与稳定性，特别保留12ps小余量短时诊断限制。04的r1/r2均禁止下载。板测步骤见[BOARD_TEST_GUIDE](C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/20261005_config_blacklevel/BOARD_TEST_GUIDE.md)，必须与最终交付bit身份一起使用。用户亲自PROGRAM_SRAM，禁止Flash；暂不要求重复上一轮A三组照片。新候选实物结果收到前不宣称唯一根因已解决，不迁回正式应用，不进入release。
