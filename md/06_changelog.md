# 06 Changelog — 变更记录

## 2026-10-02 — S2～S5低动态范围修复与目标统计等价优化

- 根据实机反馈把S2/S5亮度阈值128改为72；S3将通道0～127展开到四档、128以上饱和；S4将亮度0～127展开到完整八色色带、128以上封顶。K2顺序、帧首提交、SW1/SW4和其余功能不变。
- `target_stats_96` 的四像素串行累加/边界比较改为popcount与拍内最左/最右命中；新增冻结参考，80帧2,825次逐拍对照一致。
- 新增低动态范围断言并同步正式wrapper/流scoreboard期望；最终Icarus **24/24 PASS**。
- TD `lower_20261002_r2_stylefix` 完成到bitgen：Slice14151（66.70%）、LUT6 12664、FF11563、ERAM33、DSP8；setup+195ps、hold+20ps、TNS0、0违例、STA95.57%。相对r1少58 Slice/144 LUT6。
- 新候选bit SHA-256 `6B1261DE80D2ABD0BA7859435B9EDF553882F6BE4757531C81DE05F7D02626D5`；旧候选和报告复制到release历史目录。未操作板卡/Flash/推送，画面效果待上板。

## 2026-10-02 — p2_lower_resource：精确等价资源优化

- 从干净b247fcf建独立分支 `opt/p2_lower_resource_20261002`，全部代码/依赖在 `fpga/p2_lower_resource`，唯一TD入口在其td_project，顶层不变。旧源/工程/检查点473项未变。
- HDMI通用字体缩放除法改精确小查表/位运算，Logo乘160改移位加法；实际AWB新增20步饱和Q16 gain流水，每拍请求/50级对齐/厂商输出级复位语义保持；缓冲2048×96改512×96、计数窄化，同一官方ERAM模式。
- 原18项＋新增5项最终Icarus23/23；新旧mixer、gain、AWB、缓冲对照通过。原厂divider公开原语实际执行，ERAM加密不可执行，严格已知像素检查后改用明确行为替身，不能当真实硬件验证。
- 实际TD综合/布局/布线/bitgen：最终Slice14209（66.97%，省2653）、LUT6 12808（省2152）、FF11560（省2718）、ERAM33（省7）、DSP8（省1）；setup+110ps/hold+20ps/TNS0/0违例、STA95.60%，约束和73项IO不变，原警告保留。
- 用户指定的 `release/p2_lower_resource` 归档待验bit，SHA-256 `3CE02A82A1A4841854B1B02DBAFDEE0AED8619878A9086C13944C8F959367DFD`；215项构建源哈希、23项日志、资源/完整时序和告警留档。
- 新增工程README、归档脚本和11号记录，同步需求/架构/接口/管脚/决策/进度/测试/验收/风险。功能与流水延迟保持，无外设/AI/报警恢复，无板卡操作/写SRAM或Flash/自动提交/推送；全部新bit画面与长期运行待验。

## 2026-10-01 — wangyao：M3填充、六档风格、SW1复用、SW4增强

- 新增 `red_highlight_96`、`style_map_96`、`switch_control`、`key_bank_router`、`contrast_enhance_96`；实际wrapper、ISP和可复用app边界全部接好新接口；正式.al只追加五项文件，原有用户本地路径/属性字节不变。
- K1保留M0～M3且清S，K2转M0并循环S0～S5，K1优先。SW1=0向 `S_alternate_key_press[3:0]` 预留四键事件，目前不接功能；K3/K4继续无显示动作、系统持续撤防。
- SW4=0开启RGB饱和对比度公式 `clip(x+floor(x/4)-32,0,255)`；先增强后风格。掩码和统计取原RGB；处理流固定三层，模式/增强SOF提交（允许valid=0），按拍延迟选择标记。
- CDC宽度72→77，保留低72位，新加实际已应用S/E和SW1组B；OSD状态行增加S/E/B。真实图像/元数据不以未生效请求冒充已应用状态。
- 红色预设从过程初始化改为连续函数选择，保持原阈值，修复Icarus常量预设初始化兼容性；另以定向失败用例复现 `target_stats_96` 空SOF未复位统计，再最小修复并完整回归。
- 正式pin.adc仅追加SW1=A4、SW4=D11、LVCMOS33/PULLUP。来源为当前资料手册PDF第20页（印刷页码21）及 `8_key_sw/key_sw.adc` 第6/9行；布线报告原71项IO映射完全保留、新增2项。
- 新增六个testbench，补齐原测试的新接口/断言，实际分段12/12→15/15→17/17→18/18。最终含SOF修复的Icarus14全量18/18通过，交付前再次18/18。Questa脚本准备17个app/ref测试，未执行；正式wrapper黑盒测试只由Icarus入口运行。
- 新增独立TD构建脚本，从唯一正式.al派生.prj调用官方DefaultFlow，不覆盖既有Runs；记录214项源码SHA-256并验证构建期间无修改。r3正式TD6.2.178840完成综合/布局/布线/bitgen，setup +2 ps、hold +20 ps、TNS0、0违例端点、STA96.17%；slices16862/21216（79.48%）、ERAM40、DSP9。
- 待上板bit SHA-256 `CE676E00B1D003445E3FBE2BD72AF747A54E4BDF12538E2183DF9F3ED76B7B18`，归档于 `board_checkpoints/20261001_stylization/`，不进release。保留最差官方HDMI mixer极小余量与I2C/DDR原约束警告。
- 新增P2教程与本次验证记录，同步需求/架构/接口/管脚/决策/进度/测试/验收；旧P1和旧bit只作历史对照。P0与既有删除/本地修改保留，不操作板卡，不写SRAM/Flash，不推送。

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
