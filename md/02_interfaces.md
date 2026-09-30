# 02 Interfaces — 接口契约真源

## 通用约定

- 全部 `I_rst_n` 为所属时钟域内**同步、低有效**复位。
- 处理流使用 `I_tdata[95:0]` / `I_tvalid` / `I_tuser` / `I_tlast`；输出同义。
- 默认参数来自 `xt_params.vh` 宏或模块参数，禁止复制散落 magic number。

## 自定义模块

| 模块 | 时钟域 | 主要输入 | 主要输出 | 时序契约 |
|---|---|---|---|---|
| `key_control` | ISP | 4 路低有效按键 | 4 路单周期按下脉冲 | 消抖完成后发脉冲 |
| `mode_control` | ISP | 按键脉冲、`frame_start` | `mode[1:0]`、`preset[1:0]`、`armed`、`clear_count` | 当前 K1 模式在下一帧首提交；KEY2/3/4 暂停，预设固定默认档、保持撤防、不发清零脉冲 |
| `xt_video_pipeline_96` | ISP | 96-bit 图像流、模式/预设 | 处理流、检测/框/帧结束 | 每拍四像素，帧末发布统计 |
| `red_mask_96` | ISP | 96-bit RGB、预设 | `mask[3:0]` | 组合结果与输入拍对齐 |
| `target_stats_96` | ISP | mask + 流标志 | detected/全局与 ROI 像素数/box/frame_done | 最后一行行尾锁存统计结果；ROI 边界含端点 |
| `motion_intrusion` | ISP | 框、检测、ROI 像素数、帧结束、布防 | motion/intrusion | 框中心位移独立输出；目标有效且 ROI 像素数达标连续三帧后入侵成立 |
| `alert_control` | ISP | armed/intrusion/clear_count/detected/motion | active_alarm/count/LED/buzzer | 模块支持入侵上升沿计数、离开 ROI 或撤防解除；当前系统保持撤防，KEY3 不再驱动清零 |
| `frame_metadata_cdc` | 双域 | ISP 帧级元数据；HDMI 请求 | HDMI 稳定快照 | req/ack，数据持有至确认 |
| `xt_osd_overlay` | HDMI | HDMI 流、HDMI 域快照 | HDMI 流 | 只读取本域快照；显示 M/P/A/T/V/L 与四位十六进制 C |
| `vision_app_top` | ISP + HDMI | 两侧流、键、状态 | 处理流、OSD 流、外设状态 | 只例化和连接 |

`vision_app_top.v` 已作为可复用集成边界加入 TD 工程文件列表；当前 `design_top_wrapper.v` 保留既有 ISP 侧处理例化，以避免在未完成 TD 编译前对官方 ISP 数据通路作一次高风险重接。HDMI OSD 已改为消费 `frame_metadata_cdc` 快照。`TODO(阶段3)`：TD 模块编译通过后，再将 ISP 侧例化整体收敛进该边界。

## 元数据邮箱负载

ISP 帧结束后，等待检测与计数寄存器更新再发布一次：`armed`、`detected`、`motion`、`alarm_active`、`alarm_count[15:0]`、`mode[1:0]`、`preset[1:0]`、目标框 `x0/y0/x1/y1[11:0]`。ROI 为两域共用的参数常量，不占 CDC 负载。HDMI 域只用确认后的快照。

接口变化必须同步更新本文件和 `06_changelog.md`。
