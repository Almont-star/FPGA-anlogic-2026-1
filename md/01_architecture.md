# 01 Architecture — 系统架构真源

## 工程分层

```text
fpga/p0_baseline/   只读、已短时实测通过的官方视频基线
fpga/xt_vision/     唯一正式 TD 开发工程
fpga/rtl/app/       自定义、可复用 RTL
fpga/sim/           模块级/集成级 testbench
md/                 项目记忆真源
```

## 数据与控制流

```text
SC500CS -> 官方 MIPI -> isp_top / AWB -> xt_video_pipeline_96
                                        | 原始 RGB -> red_mask_96 -> target_stats_96
                                        |      |          -> motion/alert（固定撤防）
                                        |      +-> mask 延迟对齐
                                        +-> contrast_enhance_96（固定1层，SW4控制）
                                             -> video_mode_mux_96（固定2层）
                                                gray / edge / M3高亮 / style_map
                                             -> 96转128 -> video_in -> DDR 写入

K1..K4 -> key_control -> key_bank_router <- switch_control(SW1/SW4)
                          | SW1=1 -> mode_control -> M/S 请求 -> ISP帧首提交
                          + SW1=0 -> S_alternate_key_press[3:0]（预留未连接）

实际已应用 M/S/E + SW1组 + 检测/框/计数 -> frame_metadata_cdc（77位req/ack）
DDR 读取 -> video_out -> hdmi_mixer -> xt_osd_overlay（HDMI域快照） -> hdmi_tx -> HDMI
```

正式工程的 `design_top_wrapper.v` 直接例化控制、统计下游、CDC 和 OSD，视频模式处理接在 `isp_top` 内。`vision_app_top.v` 是已列入工程的可复用模块和仿真边界，但目前**没有**被正式 wrapper 例化；不能把它的仿真通过等同正式顶层连接验证。2026-10-01 已修改真实 wrapper/ISP 调用链，保持撤防，K2 改为风格切换，K3/K4 不恢复报警相关动作。

## 图像流契约

- 数据 `[95:0]`：每拍四个 `[23:0]` RGB 像素。
- `tvalid=1` 为有效拍；`tuser=1` 为帧首指示，可能与首个有效像素拍错开；`tlast=1` 为行尾有效拍。模式多路选择在 `tuser` 到达时提交模式，不要求它同时满足 `tvalid`。
- 默认几何参数 1280×720；模块均允许小尺寸参数用于仿真。
- 处理通路固定三层寄存器（增强1层＋选择2层）：输入在上升沿 n 采样，处理输出在 n+2 沿后可见；旁路与所有模式保持相同延迟。帧间和无效拍仍传播 SOF/EOL/valid。
- 增强控制在原流 SOF 锁存；M/S 请求随增强层延迟后在 mux SOF 锁存，不直接使用 `mode_control` 刚更新的 active 值，避免同沿非阻塞赋值造成首帧滞后。每拍的选择标记也寄存，避免紧邻帧跨拍混用模式。
- 红色统计和 M3 掩码取增强前 RGB；M3 灰度背景取增强后的 RGB。原来独立空 SOF 不复位统计的缺陷已用失败用例复现并修复。
- Logo、ROI和目标框在 DDR 后叠加，不受底图风格映射；双色/灰度底图仍允许彩色 OSD。端到端延迟与 DDR 帧/OSD 精确对应尚未实测。

## 时钟域和复位

| 时钟域 | 角色 | 复位 |
|---|---|---|
| `S_csi_rx_clk` / ISP 域 | 自定义图像处理、帧检测、按键控制 | 同步低有效 `I_rst_n` |
| `S_hdmi_pixel_clk` | OSD 叠加、HDMI 状态显示 | 同步低有效 `I_rst_n` |
| 官方时钟域 | MIPI、DDR、PLL、HDMI TX | 不修改官方实现 |

跨域仅允许 `frame_metadata_cdc` 的请求/确认握手和稳定数据邮箱；禁止直接读取跨域多位坐标、计数和状态。

## 时序策略

- 统计采用比较/累加逻辑，资源与像素计数位宽相关。
- OSD 像素路径不得使用 `/`、`%`；16 位报警计数按四位十六进制直接显示。
- 帧边界更新模式与元数据，保障切换和跨域稳定。
