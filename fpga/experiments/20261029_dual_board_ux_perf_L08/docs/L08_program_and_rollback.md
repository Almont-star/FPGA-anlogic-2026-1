# L08 候选烧录与回退

## 先确认资格

1. 本目录是隔离的测试候选，未自动连接或烧录开发板。只使用 `qualification/L08_summary.json` 中当前哈希验证通过的 bit。
2. 交付入口 `deliveries/L08_candidate_20261029/bits`：AI_L08.bit、VIDEO_L08.bit、VIDEO_L08_compress.bit。视频两个文件是同一构建的不同编码，选一种，不是烧两次。
3. 用 PowerShell `Get-FileHash -Algorithm SHA256` 对照交付 `manifest.json`。构建失败或资格为 false 时，不得仅因目录里出现 bit 就烧录。
4. 模型 ABI 5、模型内容及 Flash 分区与 L07 相同。先保留现有 L07 bit、模型与连接记录。

## 建议操作顺序

- 先以下载器的 SRAM 配置方式加载候选，确认选中正确板卡及器件；两板都使用 L08 配对候选。时钟、引脚和 12 根连接保持 L07 原状。
- 不运行模型 provision、erase、upload、commit 等维护命令；`host/performance.py` 只读。**正常升级不重写模型 Flash**。
- SRAM 加载后按原流程复位并等待模型初始化。检查已有模型仍可加载，先读状态/性能再做场景验收。
- 只有实板体验、性能、独立复位、断电启动和持续运行全部记录通过，并得到实际烧录授权后，才考虑持久化 FPGA 配置。
- 若使用下载器烧 FPGA 配置 Flash，必须沿用 L07 已验证、明确保留模型分区的更新方式。**禁止全片擦除**；不能确认分区保持时只做 SRAM 测试，不试探擦写。

## 回退 L07

已验证的 L07 r2 交付位置：
`C:\Users\35087\Desktop\FPGA-anlogic-2026-1\fpga\experiments\20261028_dual_board_model_L07\deliveries\L07_full_candidate_20261028_r2\bits`

- AI：AI_L07.bit。
- VIDEO：VIDEO_L07_compress.bit（或同目录 VIDEO_L07.bit）。
- 先核对 `qualification/L08_summary.json` 的 rollback_bits 哈希及 L07 原 manifest，再将两板恢复为 L07 配对配置。
- 模型没有变化，所以回退也不擦写模型 Flash。若实际操作误擦了模型分区，停止并按 L07 原恢复文档处理，不在此候选里重新生成模型。
- 回退后登记者/陌生人、原视频模式、按键和双板通信应按 L07 原验收记录复核。

实际下载、持久化烧录和实板验收各自登记时间、操作者、bit 哈希、结果；不要把离线资格当作“已烧录通过”。
