# K1-only 板级检查点

这是 `codex/k1-only-controls` 分支重新编译生成的 bit。2026-09-30 用户反馈：上板后 K1 模式选择正确，KEY2/3/4 按下均无可见反应，符合本版目标。测试文件是本目录中的 `xt_k1_only_20260930.bit`。

- 正式工程：`../../td_project/camera_to_dsi_display.al`
- 源码分支与提交：`codex/k1-only-controls`，构建时 HEAD `c0c0b19`
- bit SHA-256：`4650AC4DAE152972BD32A333A42F5AADF00C661F174581C4CE70D7FB1E516D8F`
- 器件：`PH1P35MDG324`；文件大小：1,789,539 字节
- 仿真：Questa Starter 2024.3，12/12 通过，编译 0 errors/0 warnings
- TD：6.2.178840 综合、布局、布线和 bitgen 成功；setup WNS +6 ps、TNS 0、0 违例端点；hold WNS +20 ps、TNS 0、0 违例端点；STA coverage 96.12%
- 功能范围：K1 保留 M0 原彩、M1 灰度、M2 边缘、M3 原彩画面的轮转；M3 是预留安防模式，但当前保持撤防。KEY2/3/4 无系统动作，阈值固定 P1、保持撤防 A0。
- 板级结论：用户确认模式选择和三个无动作按键符合预期；本次未提供逐次 `M/A/P/C` 数值、BitWriter 下载日志或长时间运行记录。此前旧 bit 的首按无变化现象仍保留为历史观察，不能据此认定其原因已查明。

用户测试时仅选择 JTAG `PROGRAM_SRAM`，不选 Flash。请先核对 BitWriter 中的器件型号和本文件路径。重点记录上电与每次按 K1 后状态行的 `M` 数字、实际画面，以及 KEY2/3/4 是否确实不改变 `A/P/C`。此前已上板成功的不同 bit 保存在 `../20260930_basic_video/`，SHA-256 为 `B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`；不要把旧版当作本次候选。

setup 余量仅 +6 ps，且 `check_timing` 仍有原工程 I2C 时钟、DDR PLL 及被遮蔽时序例外等核查项。当前仅通过用户反馈的短时 K1 模式与其他按键无动作验证，不是 release 成品。
