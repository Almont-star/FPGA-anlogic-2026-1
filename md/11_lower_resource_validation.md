# 11：2026-10-02 资源优化候选实际验证记录

> 本文件记录首版资源优化候选。用户随后反馈S2～S5实机效果异常；当前修复版、当前bit和新资源结果见 `12_stylefix_lower_resource_validation.md`。

## 1. 身份与授权边界

- 仓库：`C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1`。
- 用户已将上一轮完整功能提交为 `b247fcf2b0827b21f378d76c95d258281d9c1aa9`，提交时间 2026-10-02 18:19:01 +0800。开始时在 `wangyao`，工作区干净。
- 本轮独立分支：`opt/p2_lower_resource_20261002`。没有自动创建新提交或推送；基线提交号本身不能代表本轮工作区，bit 对应源码以归档 SHA-256 清单为准。
- 用户本轮明确指定代码放 `fpga/p2_lower_resource`、bit 放 `release/p2_lower_resource`。这是对旧“唯一 xt_vision 开发入口/未板验不进 release”路径规定的本轮例外，不代表降低验收要求。
- 本轮优化版唯一 TD 入口：`fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`；顶层 `design_top_wrapper`，PH1P35MDG324、speed -3。所有项目源文件路径都在本轮目录内。
- 旧 P0、xt_vision、自定义 RTL、仿真、构建脚本、约束和检查点不改。保护清单 473 项已核对未变；P0 `.al` SHA-256 仍为 `533E63AF6ACB25B3AE3DA249740469837D6FF35233074FF6A08EC49C988D0497`。
- 没有新增外设/AI，没有删除风格、检测、框或增强功能，报警继续撤防。没有操作板卡/下载器，没有写 SRAM/Flash，没有推送任何分支。

## 2. 唯一交付 bit（待上板候选）

```text
C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1\release\p2_lower_resource\p2_lower_resource_20261002.bit
```

SHA-256：

```text
3CE02A82A1A4841854B1B02DBAFDEE0AED8619878A9086C13944C8F959367DFD
```

大小 **1,789,539 bytes**，与实际 TD 输出 `fpga/p2_lower_resource/td_project/lower_20261002_r1/phy_1/camera_to_dsi_display.bit` 一致。
FPGA 配置文件长度不等于已用逻辑资源量；本次主要节省以布线后 area 报告为准，不以 bit 长度判断。

## 3. 布线后资源对比（非综合估算）

| 资源 | 优化前 | 优化后 | 释放 | 相对原占用下降 | 当前剩余 |
|---|---:|---:|---:|---:|---:|
| Slice / 21,216 | 16,862（79.48%） | **14,209（66.97%）** | **2,653** | **15.73%** | **7,007** |
| LUT6 / 21,216 | 14,960（70.51%） | 12,808（60.37%） | 2,152 | 14.39% | 8,408 |
| FF / 42,432 | 14,278（33.65%） | 11,560（27.24%） | 2,718 | 19.04% | 30,872 |
| ERAM / 108 | 40（37.04%） | **33（30.56%）** | **7** | **17.50%** | **75** |
| DSP / 40 | 9（22.50%） | **8（20.00%）** | **1** | **11.11%** | **32** |

Slice 占用降低 **约12.5个百分点**，名义空闲量从 4,354 增至 7,007。LUT/FF 与 Slice 的统计不是可相加的独立资源；剩余量也不保证任意未来模块都能满足布局、带宽和时序。

基线来自已提交的 `20261001_stylization` 布线报告。核对旧 r3 的 214 项源码快照：只有用户保存的 `.al` 字节不同；其源列表语义一致，所有 HDL、IP 和约束字节都一致。因此未拿不同功能的 P0/K1-only 版本作为节省对照。
前后报告、机器可读数据见 `release/p2_lower_resource/reports/{baseline_phy.area,camera_to_dsi_display_phy.area}` 和 `resource_comparison.json`。

## 4. 做了哪些优化

### 4.1 HDMI：小范围精确映射，不改 OSD 内容/延迟

- `hdmi_mixer.v`：24→16 字体缩放用 5 位输入的小查表代替通用除法，结果为 `floor(2*x/3)` 的原有 4 位截断。
- 数字框宽 15，合法 x=0..14 时 `floor(16*x/15)=x`；冒号框宽 8，改为 `2*x` 位拼接。
- 160×160 Logo 地址用 8 位窗口内坐标计算 `(y<<7)+(y<<5)+x`，不再使用该 DSP。
- 原视频同步、读使能、像素流水、Logo/字体颜色、六位 BCD 和 32 位帧计数回绕均保留。

### 4.2 AWB：精确饱和 Q16 增益，不改为近似/逐帧算法

- 新增 `rtl/app/awb_gain_pipe.v`，实际由 `isp_top → awb` 两路例化。
- 仍计算 `min(floor((sum_g<<16)/denominator),20'hfffff)`，统计累加器仍为原 32 位，四 lane 的八个 R/B 乘法 DSP 保留。
- 原 48 位商的高 28 位只用于饱和判断。用 `(sum_g>>4)>=denominator` 提前判断溢出；不溢出时初始余数为 `sum_g>>4`，对剩余 `{sum_g[3:0],16'b0}` 只做 20 步恢复除法。
- 非溢出请求每一步保持余数小于分母，33 位试减的最高位可作借位，结果精确。分母为 0 与参考 IP 一样输出饱和值。
- 仍每拍接受请求；20 步后只延迟窄 20 位增益，保持 **50 级寄存器**（输入沿 n 到 done 在 n+49 沿后可见），与原像素对齐不变。
- 用原厂门级网表核查了复位：它仅复位输出，内部在途请求不会被整体清空。候选精确保留此语义，不把“清空全部流水”混入资源优化。
- 新 `.al` 引入 gain 模块、不再编译未例化的 divider IPC；旧 divider 文件仍保留供仿真参考。

### 4.3 行缓冲：按实际行宽分配，不改变读写顺序

- `signal_delay.v` 每行地址本来只在 `IMG_WIDTH/4` 个字循环：720p 为 320，默认 1920 宽为 480；原 IP 却分配 2048×96。
- 使用同一个官方 `ram_f84573da5ab5 → PH1P_LOGIC_ERAM` 通用 wrapper，显式把地址/深度改为 9 位 / 512×96；REGMODE、WRITEMODE、复位模式保持原值，禁用未使用的 B 写端口。
- 按合法计数范围缩减 h/v/read 计数位宽，保留原 SOF、rd_valid、地址回绕及 DELAY_CYCLE=50 控制。
- 布线报告确认 AWB 缓冲占 **3 ERAM**，原来为 **10 ERAM**；不是仅修改文档中的 IP 配置数字。

仅上述三个旧 HDL 副本有改动，旧 18 个 app Verilog 和 edge 参考逐字节复制，另新增 gain 模块。官方 PHY、DDR、PLL、HDMI TX、pin.adc 与 SDC 未改。

## 5. 实际仿真

工具：便携 Icarus 14，未更改系统 PATH。分项通过后，2026-10-02 19:47:58～20:05:49 完成最终 **23/23 PASS**。

| 测试 | 实际覆盖/结果 |
|---|---|
| 原有 18 项功能回归 | K1/M3、K2 六档、SW1 四键复用、SW4 增强、流标志、统计、CDC、OSD、撤防与真实 wrapper 连接均 PASS |
| `tb_hdmi_mixer_equivalence` | 新旧实际 mixer 两帧完整1280×720，1,843,200输入像素、四种 DEBUG_MODE、全部十个数字、字体窗边界、计数回绕、32个缩放输入，逐拍一致 |
| `tb_divider_reference` | 实际旧门级 divider，870个请求，完整48位商与数学模型一致，确认50级/49周期偏移及分母0行为 |
| `tb_awb_gain_equivalence` | 2,346个有效结果与原厂门级/数学模型一致，其中饱和1,120、非饱和1,226；连续输入、空拍、边界和运行中复位 |
| `tb_awb_equivalence` | 实际新旧AWB，四帧1280×6、四lane、RGB/滤白/大增益、空拍/独立SOF/在途复位，7,728有效拍输出及增益更新逐拍一致 |
| `tb_signal_delay_equivalence` | 1280×720两帧460,800有效拍；1920×12三帧17,280有效拍；行回绕、读写重叠、空拍、SOF和复位，对照2048/512缓冲一致 |

日志和编译警告归档在 `release/p2_lower_resource/validation/sim/`，仿真源码哈希在 `simulation_manifest.json`。

**不能夸大的边界：**

- divider 参考确实执行了原厂门级网表和 TD 公开的 AL_DFF_X/LUT/ADDER 原语。Icarus不支持加密块，临时副本仅省略未使用的保护段，没有解密或修改公开模型；原始/临时模型哈希留档。
- 安装版 ERAM 的真正行为在加密段内，不能拿删掉加密内容后的空模块宣称通过。RAM/AWB测试使用明确标识的同步读行为替身，不是厂商 ERAM 电气或时序仿真；旧wrapper悬空B写口在测试中显式置0，避免全X比较。
- 正式 wrapper 测试仍是理想时钟、注入 ISP 流、PHY/DDR 黑盒。它验证真实自定义调用链，但不验证相机链路、DDR带宽或HDMI电气。
- 没有本轮 Questa 执行证据，也没有上板执行证据。

**开发过程发现并解决的失败：**初版 gain 整体清流水与原厂的输出级复位不同，运行中复位断言失败；追踪原门级 done链后按旧语义修正，再通过最终对照。尝试加载 ERAM 模型时严格的已知像素断言拒绝空/未实现模型，确认加密后改用公开说明的行为替身；没有跳过该断言或把全X输出计为通过。两项失败日志留在 `validation/development/`，只作过程证据，不是交付版通过日志。

## 6. TD 综合/布线/时序实测

2026-10-02 19:47:48～20:04:26，TD **6.2.178840**，独立构建 `lower_20261002_r1`，默认官方流程，从本轮唯一 `.al` 派生 `.prj`，综合/布局/布线/bitgen 全部完成。

| 指标 | 旧版 | 本轮 |
|---|---:|---:|
| 最终 setup WNS | +0.002 ns | **+0.110 ns** |
| 最终 hold WNS | +0.020 ns | **+0.020 ns** |
| setup / hold TNS | 0 / 0 | **0 / 0** |
| setup / hold 违例端点 | 0 / 0 | **0 / 0** |
| STA coverage | 96.17% | **95.60%** |
| CSI字节时钟 setup WNS | +0.178 ns | +0.478 ns |
| HDMI像素时钟 setup WNS | +0.002 ns | +0.110 ns |

综合 basic 阶段 WNS **-822 ps**、25个违例是中间结果，不能当成最终通过；实际布局布线后收敛到上表。综合后估算 Slice12,678（59.76%）也不是交付占用；最终必须报 **14,209（66.97%）**。

时钟/管脚约束未放宽；73项物理IO名称、方向、位置、标准等与基线全部相同。215项构建源码 SHA-256 在构建前后与归档时核对一致。
HDMI最差仍只有110ps余量，不能作为长时间稳定性签核；coverage不是100%，且由96.17%变为95.60%。没有新增false_path或修改clock_groups来制造结果。
原I2C无时钟、DDR PLL频率核查、camera/I2C混用clock/data的CRITICAL-WARNING，以及被已有异步clock_groups覆盖的FIFO max_delay例外仍在。资源优化**不等于关闭这些风险**；请保留独立约束审计任务。

证据：`reports/td_synthesis.log`、`td_physical.log`、`camera_to_dsi_display_gate.area`、`camera_to_dsi_display_phy.area`、`camera_to_dsi_display_pr.timing`（完整路径）、`camera_to_dsi_display_chk.timing`、`camera_to_dsi_display_exception.timing`、`route_flow.status`、`route.qor`。

## 7. 实时性与仍待上板项目

RGB96每拍四像素、AWB增益/像素对齐、风格/增强后级三层延迟和帧边界控制均保持。资源下降、CSI/HDMI静态时序余量改善，但时钟频率没有改变，没有宣称摄像头FPS提高或端到端延迟缩短。

所有新bit的实时画面、AWB色彩、字体/Logo、M0～M3、S0～S5、SW1/SW4方向、增强开关和5/30分钟稳定性仍待用户真实板验；尤其应比较旧/新bit的白平衡色彩和行首/行尾对齐，覆盖大面积红色、暗场和复位恢复。
`release/p2_lower_resource/` 是用户指定的**待上板候选归档**，不是验收通过证明。验收清单见 `09_board_acceptance.md`；本轮代理没有下载行为，后续板卡操作须另行明确授权。

## 8. 复现与继续开发

- 工程/仿真/构建命令见 `fpga/p2_lower_resource/README.md`。
- `scripts/collect_release.py` 只在最终时序和全部23项仿真通过、215项源哈希一致、IO映射一致时归档；不会编程板卡，也不会覆盖不同的现有bit。
- 以后加功能请从本轮目录/分支和新bit哈希出发，不再只改旧 `fpga/rtl/app` 或未例化的 `vision_app_top` 后期待新工程变化。
- 开始下一项前由用户提交本轮工作区，保留旧工程和bit作对照；新增模块仍需资源/时序/仿真及板验。
