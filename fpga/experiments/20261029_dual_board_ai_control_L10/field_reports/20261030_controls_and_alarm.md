# 2026-10-30 实板问题反馈（待定位）

状态：USER_REPORTED_FAILURE；实板固件身份尚未通过下载成功日志或读回核实。离线通过不能替代本次实板失败反馈。

用户反馈：

- SW1 未能按预期关闭 AI 工作和 AI 识别显示。
- K1 优先快照没有可观察到的效果。
- 蜂鸣器未观察到新增 UNKNOWN 报警效果。
- 提供的视频板下载文件目录为 `deliveries/L10_sram_test_candidate_20261029_r6/bits`，拨动 SW1 或按键时未观察到 AUTO / KEY CAPTURE / KEY QUEUED / KEY RUNNING。

本次核对：

- 交付普通 bit SHA256：`d8cc8888cb0d182011dd5a1149960cda3c0310aee42309c8829cfed927c24ec6`。
- 交付压缩 bit SHA256：`fa6fb59be819d33e5f6191de31985e2b635b61e59e51f010c3be772d471b40f9`。
- 两文件与原构建记录一致。原布局布线导出网表含 SW1、K1 以及 AI 报警计数器和蜂鸣器输出，未发现交付文件误复制为 L08/L09 的证据。
- RTL 顶层显式连接 SW1 消抖到模式控制、K1 到双 bank 调度、AI 蜂鸣到低有效仲裁。此源码核对不证明实板对应电路工作正常。

仍需证据：实际选中的文件名与 PROGRAM_SRAM 成功日志；本次下载后的屏幕和视频板开关状态（含 SW5）。当前不能确定是加载/板卡问题、开关和报警条件问题，还是实现或硬件上的缺陷，不能把怀疑当作已定位原因。

不修改原封存交付包；未烧录、未访问串口、未写模型或配置 Flash；不将该反馈记为实板通过。

## 后续定位证据

用户已确认拨动的是接摄像头和显示器的视频板 SW1。

读取本机 `C:/Users/35087/Desktop/FPGA-local-tools/bin/log` 中 BitWriter 日志：

- `bw_2026-10-30_19-53-14.log` 记录 `AI_L09.bit -mode jtag`，随后 `Downloading succeeded!`。
- `bw_2026-10-30_19-58-17.log` 仅记录连接下载器，未记录 download 命令。
- `bw_2026-10-29_21-15-57.log` 记录最近一次在此日志目录中找到的视频板成功下载：`VIDEO_L08_compress.bit -mode jtag`。
- 当前日志目录内未查到 `VIDEO_L10` 下载记录。日志的缺失不能独立证明 FPGA 的实时配置，尤其不能排除其他工具或日志未刷新。

通过 computer-use 只读检查当前 BitWriter 窗口：

- `VIDEO_L10.bit` 已加入第 6 行，模式为 `PROGRAM_SRAM`。
- 控制台仅有 `>>`，进度为 0%，未显示本会话下载成功。
- 已选中第 6 行，但尚未点击 Run。待确认 USB/JTAG 当前物理连接的视频板后，才可执行临时下载。此时尚无新的实板功能验证结论。

优先核对加载状态，暂缓制作独立引脚诊断 bit；未修改 RTL、构建或封存包。

## 本次已完成 SRAM 下载

用户随后明确确认“下载线接视频板，可以下载”。经重新观察确认第 6 行 `VIDEO_L10.bit` 已选中且模式为 `PROGRAM_SRAM`，点击 Run，约 9.071218 秒后观察到 `GUI-1001 : Downloading succeeded!`、状态栏 `PROGRAM_SRAM success!` 及 100%。对应命令为 `download -bit .../VIDEO_L10.bit -mode jtag -spd 7 -cable 0`。

原始下载日志已单独保存为 `20261030_VIDEO_L10_sram_download.log`，事件及哈希保存在 `20261030_VIDEO_L10_sram_download.json`。本次只下载视频板 SRAM，未写 Flash、未重写 AI 或模型。交付封存文件未修改。

实际下载：PASS；SW1/K1/UNKNOWN 蜂鸣与持续运行的实板功能验收：仍待用户观察。本次下载成功不等于前述实板问题已经修复或功能验收通过。

## 下载后的用户观察

用户确认“SW1、K1 都正常，只剩蜂鸣器”。因此 SW1/K1 的本次基本操作体验记为 USER_CONFIRMED_PASS；不扩展为全部边界用例或 10 分钟运行通过。

用户反馈蜂鸣器频率不对、听不到声音。原 AI 报警仅为直流低电平，无音频载波。已在新的隔离实验 `20261030_dual_board_buzzer_L10B` 中制作 2 kHz 音频驱动候选；原 L10 文件不覆盖。蜂鸣器实板验收仍未通过。

后续 L10B 新构建与 49 项离线回归通过，新候选封存于该实验 `deliveries/L10B_audio_candidate_20261030_r1`。已实际通过 PROGRAM_SRAM 下载 `VIDEO_L10B_2kHz.bit`，GUI 显示成功及 100%；模型和 Flash 未写入。新下载事件、哈希和用户听测状态另记该实验 `field_reports/20261030_sram_download.json` 与 `20261030_status.md`。下载成功仍不代替实板发声验收。

用户随后回复“能听到，响度正常”。L10B 的 UNKNOWN 发声及响度记为 USER_CONFIRMED_PASS；蜂鸣器无声问题已得到实板反馈确认解决。该反馈不代替五秒持续时间、模式/复位停止或十分钟运行验收。
