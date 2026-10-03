# 02 Interfaces — 接口契约真源

## 通用约定

- 除新增 `awb_gain_pipe` 明确例外外，app自定义模块的 `I_rst_n` 为所属时钟域内**同步、低有效**复位；gain模块为匹配旧厂商IP只异步复位输出级，内部在途请求不清空。未改动的 `edge_detect_96` 及官方链路保留原复位实现，不声明它们全部同步复位。
- 处理流使用 `I_tdata[95:0]` / `I_tvalid` / `I_tuser` / `I_tlast`；输出同义。
- 默认参数来自 `xt_params.vh` 宏或模块参数，禁止复制散落 magic number。

## 自定义模块

| 模块 | 时钟域 | 主要输入 | 主要输出 | 时序契约 |
|---|---|---|---|---|
| `awb_gain_pipe` | CSI/AWB | `I_sum_g[31:0]`、`I_denominator[31:0]`、`I_valid` | 饱和Q16 `O_gain[19:0]`、`O_valid` | 每拍请求，50级/n到n+49；与原48/32商截断饱和精确相同；仅输出级异步复位 |
| `key_control` | ISP | 4 路低有效按键 | 4 路单周期按下脉冲 | 消抖完成后发脉冲 |
| `switch_control` | ISP | `I_switch[1:0]={SW4,SW1}` | `O_switch[1:0]` | 两级同步＋稳定过滤，默认1,000,000拍/20位计数；复位11 |
| `key_bank_router` | ISP | 稳定 `I_display_bank`、4路 `I_key_press` | `O_display_press[3:0]`、`O_alternate_press[3:0]` | 1层寄存器，互斥路由；SW1=0第二用途当前不连接 |
| `mode_control` | ISP | 显示组按键脉冲、`frame_start` | requested/active M[1:0]与S[2:0]、preset、armed、clear | K1 M循环且清S；K2转M0并循环S；同时K1优先；preset=1、armed=0、clear=0 |
| `xt_video_pipeline_96` | ISP | 96-bit流、M/S请求、预设、增强请求 | 处理流、统计；`O_mode_displayed`、`O_style_displayed`、`O_enhance_active` | 固定3层寄存器，逐拍4像素；统计取原流，显示状态取已应用值 |
| `red_mask_96` | ISP | 96-bit RGB、预设 | `mask[3:0]` | 组合结果与输入拍对齐 |
| `contrast_enhance_96` | ISP | 流、`I_enable` | 流、`O_enable_active` | 固定1层；SOF锁存开关，不要求valid；RGB饱和对比度增强 |
| `red_highlight_96` | 组合 | 四像素灰度、原RGB对齐mask | 96-bit RGB | mask[n]控制lane n，命中绿色20FF20，否则灰度 |
| `style_map_96` | 组合 | RGB、灰度、S[2:0] | 96-bit RGB | S0～S5独立四lane映射，S6/S7按原彩兜底 |
| `video_mode_mux_96` | ISP | 流、M/S请求、对齐mask | 流、`O_mode_active`、`O_style_active` | 固定2层；SOF锁存，逐拍延迟选择标记，防相邻帧污染 |
| `target_stats_96` | ISP | mask + 流标志 | detected/全局与 ROI 像素数/box/frame_done | 最后一行行尾锁存统计结果；ROI 边界含端点 |
| `motion_intrusion` | ISP | 框、检测、ROI 像素数、帧结束、布防 | motion/intrusion | 框中心位移独立输出；目标有效且 ROI 像素数达标连续三帧后入侵成立 |
| `alert_control` | ISP | armed/intrusion/clear_count/detected/motion | active_alarm/count/LED/buzzer | 模块支持入侵上升沿计数、离开 ROI 或撤防解除；当前系统保持撤防，KEY3 不再驱动清零 |
| `frame_metadata_cdc` | 双域 | ISP 帧级元数据；HDMI 请求 | HDMI 稳定快照 | req/ack，数据持有至确认 |
| `xt_osd_overlay` | HDMI | HDMI 流、HDMI 域快照，新增style/enhance/key_bank | HDMI 流 | 只读本域快照；显示 M/P/A/T/V/L/C/S/E/B，C四位十六进制 |
| `vision_app_top` | ISP + HDMI | 两侧流、键、I_sw1/I_sw4、状态 | 处理流、OSD 流、外设状态 | 可复用集成边界；未被正式wrapper例化 |

`vision_app_top.v` 已加入工程但仍未替代正式 `design_top_wrapper.v`。2026-10-01 的真实硬件入口在 wrapper 新增 `I_sw1/I_sw4`，经同步/过滤、按键路由连接控制；`isp_top` 新增 `I_style/I_enhance` 及已应用 M/S/E 输出。原PHY/DDR/PLL/HDMI TX实现不改。

`mode_control.O_mode_requested/O_style_requested` 用于实际处理流提交，`O_mode_active/O_style_active` 保留控制边界的帧首状态。图像/OSD以 `xt_video_pipeline_96.O_mode_displayed/O_style_displayed/O_enhance_active` 为准，不能把帧中刚到的请求提前写入OSD。

预留接口：正式顶层 `S_alternate_key_press[3:0]`，位0/1/2/3对应K1/K2/K3/K4，是消抖后的单周期事件，不是新增外部GPIO。后续可在该总线接第二用途；当前未使用，综合允许剪除。SW1换组不生成新按键事件，长按不连切。

## 元数据邮箱负载

ISP 帧结束后，等待检测与计数寄存器更新再发布一次。2026-10-01 从72位扩为 **77位**，低72位布局不变：

| 位段 | 内容 |
|---|---|
| [76:74] | 实际已应用风格S |
| [73] | 实际已应用增强E |
| [72] | 稳定SW1按键组B |
| [71] / [70] / [69] / [68] | armed / detected / motion / alarm_active |
| [67:66] / [65:64] | 实际基础模式M / threshold_preset |
| [63:48] | alarm_count[15:0] |
| [47:36] / [35:24] / [23:12] / [11:0] | x0 / x1 / y0 / y1，各12位 |

ROI为两域共用常量，不占负载。HDMI域只使用确认后的快照。状态文字 `M0 P1 A0 T0 V0 L0 C0000 S0 E0 B1`；图像处理前沿帧提交，邮箱和DDR使可见更新存在延迟，不能据仿真宣称端到端零延迟。状态行位于x=800..1055、y=16..23。

接口变化必须同步更新本文件和 `06_changelog.md`。

2026-10-02本轮工程/代码入口是 `fpga/p2_lower_resource`，旧app/接口副本逐字节保留，仅内部新增AWB gain接口；外部端口、73项物理IO、按键复用、77位邮箱和视频标志契约不变。`signal_delay`缓冲512×96且计数位宽按参数范围缩减，DELAY_CYCLE仍50、读/valid/SOF控制不变；B写口显式禁用。真实ERAM行为和新bit画面仍待板验。
