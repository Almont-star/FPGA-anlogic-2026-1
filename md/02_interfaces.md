# 02 Interfaces — 接口契约真源

## 2026-10-20：20前置RAW降噪

正式ISP新增`xt_raw_horizontal_denoise_4`，参数BYPASS=0、RANGE=8。CSI RAW域同步低有效复位；data[39:0]、valid/user/last/dest[9:0]统一两拍。只在valid更新原始历史，独立SOF清资格，每行首四像素旁路，valid行尾处理后清资格；不新增ready/backpressure。输出接原tone两拍，RAW新增两模块合计四拍。tone黑位64及MODE0/1/2契约保持，MODE2改温和曲线。下方早期实验/基础模式说明保留历史边界，当前连接以20源码为准。

## 2026-10-06 RAW黑位/阴影提升试验接口

仅适用于20261006_blacklevel_tone三个隔离副本，不改变正式应用。`xt_raw_blacklevel_tone`参数MODE0/1/2为旁路/黑位/黑位+曲线，BLACK_LEVEL64为试验全局偏置；CSI RAW域、同步低有效复位，两级寄存。输入/输出data[39:0]四个10位lane、valid/user/last/dest[9:0]同延迟两拍；user独立于valid传递，无效data归零。原链不具完整停顿契约，模块没有新增ready/backpressure支持。

例化在isp_top的demosaic之前，dest也延迟，原I_tready链不改；非线性作用于RAW，和插值不可交换，也可能改变原动态AWB输出，不能称保色标准gamma。C6/C7/C8仍是原HDMI统计协议，非正式应用模式键号。精确曲线与限制见[23号报告](23_blacklevel_tone_experiment.md)。

## 2026-10-05 隔离诊断接口（不改变正式应用契约）

仅适用于`fpga/experiments/20261005_config_blacklevel/`。下文通用同步复位约定是早期正式应用契约；本批新增观察器/邮箱/显示使用异步低有效断言、所属域两级同步释放，不能混用。

| 候选 | 接口 | 契约 |
|---|---|---|
| C4 | `uicfgcs500_720p.O_diag[255:0] / O_diag_update` | 24MHz名义域，每完整15项扫描发布1周期脉冲；payload持有至下次完整扫描，valid mask为0的值不得当读回数据 |
| C4 | `xt_config_mailbox` | req/ack、held payload；busy时合并为最新完整快照，任侧复位清在途状态；HDMI域帧首再次锁存 |
| C4 | `xt_sensor_i2c_master` | 单I_clk请求/完成接口，16位地址/8位数据；SDA仅拉低或释放，SCL仍为原OUTPUT；不支持SCL拉伸/多主机；done不等于无错误 |
| C5 | `c5_bayer_stats` | RAW域`user/valid/last/data[39:0]`，每拍4像素、10位/像素；下次user发布上一帧320位快照；首帧/partial/malformed为无效 |
| C5 | `c5_mailbox` | req/ack，busy时拒绝新publish，已接受payload持有至ack；公共异步断言、各域同步释放；HDMI帧首冻结 |
| 两者 | HDMI附加panel | 数据、vs/hs/de同延迟1个像素时钟，接在原control诊断1拍之后，总计2拍；不把附加文字计入上游RGB统计 |

C4负载：低120位为15字节，`[134:120]`有效掩码；初始化事务/ACK/NACK/超时、结束/成功、首次失败地址/阶段/有效、本轮读ACK/NACK/超时、扫描序号/完整、累计超时。完整位只表示扫描完成；初始化成功须116事务、464 ACK、0 NACK及0超时。确切位域见候选`README_CONFIG_DISPLAY.md`和21号报告，禁止把cfg_done当配置成功。

C5负载包含四相位各count/mean/min/max、8有效帧均值范围、F/B/L/N/V/E和窗口W。P00/P01/P10/P11为坐标YX奇偶，不直接承诺物理颜色排列。完整1280×720、每相位2048、无畸形才V1；无效帧清8帧历史。均值范围不是SNR或自动校准值。

两者时钟停止但未复位时，显示可能保留最后V1；必须结合F/S是否持续推进判断在线性。行为仿真不替代完整CDC/电气签核，新的实验接口不得直接迁回正式工程而不回归。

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
