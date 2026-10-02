# 2026-10-01 风格化/视觉增强：待上板检查点

- 文件：`xt_styles_20261001.bit`（标准未压缩bit），1,789,539 bytes。
- SHA-256：`CE676E00B1D003445E3FBE2BD72AF747A54E4BDF12538E2183DF9F3ED76B7B18`。
- 正式工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`，顶层 `design_top_wrapper`，PH1P35MDG324/speed3。
- `wangyao` 本地未提交工作树，起点HEAD `fb3279864e116e03bdab284d085b3e152f7aaff2`；单凭HEAD不能复现当前代码，构建源身份见214项 `source_manifest.json`。
- TD6.2.178840 r3综合/布局/布线/bitgen成功，setup +2 ps、hold +20 ps、TNS0、0违例，STA96.17%；slices16862/21216、ERAM40、DSP9。
- Icarus14.0(devel)最终18/18 PASS；实际wrapper用例注入理想AWB流/时钟、厂商块黑盒，不是PHY/DDR/HDMI电气验证。本次Questa未执行。
- 使用：SW1=1显示组，K1原彩/灰度/边缘/M3灰度＋绿色填充；K2原彩/灰度/剪影/海报/伪彩/双色循环；SW1=0四键进入未使用的备用接口；SW4=0增强对比，SW4=1旁路。持续撤防，不恢复报警。
- 操作说明：根目录 `docs/P2_STYLIZATION_USER_GUIDE.md`；详尽证据与风险：`md/10_stylization_validation.md`。
- `reports/`保存最终时序/QoR/引脚/约束检查/例外/综合与物理日志；`sim/`保存分段、缺陷失败复现和最终18项日志；`handoff_audit.json`记录P0/原用户修改/IO/构建源码保全。
- 余量极小，原I2C/DDR警告及被clock_groups覆盖的max_delay仍在，不能视为release。新bit没有真实板验；本任务未识别/控制下载器，未写SRAM/Flash，未推送。

若用户自行板验，只能先核对器件/路径/完整哈希，再使用JTAG PROGRAM_SRAM，不选择Flash。旧bit和r2不是本次交付候选。
