# 01 Architecture — 系统架构真源

## 2026-10-20：20视频基线

SC500 RAW10四像素流先经过`xt_raw_horizontal_denoise_4`两拍，再经`xt_raw_blacklevel_tone`两拍，之后进入原demosaic/AWB/显示处理。20启用RAW同色降噪，17末级色度滤波保持。正式wrapper显示F20；其余控制、统计和CDC连接保持17。AI路径尚未接入。详细接口见`02_interfaces.md`和[26号检查点](26_sc500_20_board_checkpoint.md)。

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
SC500CS -> 官方 MIPI -> isp_top / xt_video_pipeline_96 -> video_in -> DDR 写入
                          ^              |
key_control -> mode_control --+       target_stats_96
                                         |
                              motion_intrusion -> alert_control
                                         | frame-end metadata (CSI/ISP clock)
                                         v
                              frame_metadata_cdc (request/ack mailbox)
                                         | stable HDMI-domain snapshot
                                         v
DDR 读取 -> video_out -> hdmi_mixer -> xt_osd_overlay -> 官方 hdmi_tx -> HDMI
```

正式工程的 `design_top_wrapper.v` 目前直接例化控制、统计、报警、CDC 和 OSD 模块，视频模式处理接在 `isp_top` 内。`vision_app_top.v` 是已列入工程文件的可复用集成模块和仿真边界，但目前**没有**被正式 wrapper 例化；不能把它的仿真通过等同于正式顶层连接验证。当前 K1-only 版本保持撤防，KEY2/3/4 的系统动作暂停。

## 图像流契约

- 数据 `[95:0]`：每拍四个 `[23:0]` RGB 像素。
- `tvalid=1` 为有效拍；`tuser=1` 为帧首指示，可能与首个有效像素拍错开；`tlast=1` 为行尾有效拍。模式多路选择在 `tuser` 到达时提交模式，不要求它同时满足 `tvalid`。
- 默认几何参数 1280×720；模块均允许小尺寸参数用于仿真。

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
