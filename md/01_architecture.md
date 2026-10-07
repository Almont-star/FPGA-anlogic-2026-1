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
SC500CS -> 官方 MIPI/ISP -> vision_app_top -> DDR 写入
                                  | 96-bit / 4 pixels per cycle
key_control -> mode_control ------+-> xt_video_pipeline_96
                                     -> red_mask_96 -> target_stats_96
target_stats_96 -> ROI 像素计数 + motion_intrusion -> alert_control
                         | frame-end metadata (CSI/ISP clock)
                         v
                  frame_metadata_cdc (request/ack mailbox)
                         | stable HDMI-domain snapshot
                         v
DDR 读取 -> video_out -> hdmi_mixer -> xt_osd_overlay -> 官方 hdmi_tx -> HDMI
```

`design_top_wrapper.v` 只负责官方板级 MIPI/ISP/DDR/HDMI 链路与 `vision_app_top` 接入；`vision_app_top.v` 只例化、连线控制/算法/CDC/状态格式化模块，不含算法实现。

## 图像流契约

- 数据 `[95:0]`：每拍四个 `[23:0]` RGB 像素。
- `tvalid=1` 为有效拍；`tuser=1` 为帧首有效拍；`tlast=1` 为行尾有效拍。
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
