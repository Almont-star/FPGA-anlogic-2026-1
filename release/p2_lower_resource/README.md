# P2 风格修复＋资源优化 — 待上板候选

日期：2026-10-02。本目录由用户指定；虽名为 `release`，当前版本尚未完成真实板级验收。

- 当前下载候选：`p2_lower_resource_20261002_stylefix.bit`（1,789,539 bytes）。
- SHA-256：`6B1261DE80D2ABD0BA7859435B9EDF553882F6BE4757531C81DE05F7D02626D5`。
- 器件 PH1P35MDG324、speed -3，正式顶层 `design_top_wrapper`。
- 唯一工程：`fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`。
- 实际构建：`lower_20261002_r2_stylefix`；基线提交 `b247fcf2b0827b21f378d76c95d258281d9c1aa9`；以215项 `source_manifest.json` 定位编译源。

本版按实机反馈修复K2的四个风格：S2/S5亮度阈值由128改为72；S3把通道0～127展开到四档；S4把亮度0～127展开到完整八色色带并在高端饱和。目标统计改成一次popcount和最左/最右边界比较，外部结果已与冻结旧实现随机逐拍对照。

| 资源 | 原风格版 | 上一优化版 | 当前版 | 相对原版释放 |
|---|---:|---:|---:|---:|
| Slice | 16,862（79.48%） | 14,209（66.97%） | **14,151（66.70%）** | **2,711** |
| LUT6 | 14,960 | 12,808 | **12,664** | **2,296** |
| FF | 14,278 | 11,560 | 11,563 | 2,715 |
| ERAM | 40 | 33 | 33 | 7 |
| DSP | 9 | 8 | 8 | 1 |

实际Icarus **24/24 PASS**。TD 6.2.178840综合/布局/布线/bitgen完成，最终setup **+195ps**、hold **+20ps**、TNS0、0违例；STA95.57%，原I2C/DDR约束警告仍在。RAM仿真为明确说明的行为模型，正式wrapper回归包含厂商黑盒，不是物理视频链路验证。

操作见 `docs/P2_STYLIZATION_USER_GUIDE.md`。SW1=1时K1四模式、K2六风格；SW1=0保留四键第二用途；SW4=0增强、1旁路；报警继续撤防。当前最需要重验S2～S5实际观感、帧切换、AWB和5/30分钟稳定性。

完整记录：`md/12_stylefix_lower_resource_validation.md`。当前TD报告在 `reports/`，24项日志在 `validation/sim/`，机器可读结果在 `resource_comparison.json`。上一候选的报告副本位于 `history/lower_20261002_r1/`；旧bit只作对照，不用于当前验收。

本轮未操作板卡、未写SRAM/Flash、未推送。若自行上板，先核对哈希，只用JTAG `PROGRAM_SRAM`，不要写Flash。
