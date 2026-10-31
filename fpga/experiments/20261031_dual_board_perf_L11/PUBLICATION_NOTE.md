# L11 公开源码快照范围

本目录是 2026-10-31 最终源码版的 AI 侧实现，配套视频板为 L10B；统一入口见仓库 release/FINAL_20261031/README.md。原封存候选、历史失败和 NOT_RUN 记录按原字节保留，最终源码标记不代表所有实板项目已验收。

人脸图片、RGB/NumPy 张量、进程内存转储、Flash 备份、编译器/仿真可执行文件与大型路由数据库留在本机。报告中的原始 128 维特征向量在公开副本中替换为规范 JSON 哈希，并附 _publication_redactions 及原文件 SHA256；比较结论和计时数值保留。完整原始封存包留在本机，不被改写。公开副本因此不再是完整原字节封存包，不能直接用旧清单校验其隐私摘要；本次公开子集及派生报告以根 PUBLICATION_FINAL_20261031.json 为准。代码、模型、bit 和其余未脱敏文件保持原字节。

AI 构建源码在 extracted/fpga2/{firmware,fpga,third_party}；构建入口为 ai_model/build_firmware.py 和 scripts/build_ai.py。完整数值回归需要原私有图像夹具、Zig/GCC、Verilator/Icarus 和 TD 工具；公开检出不能沿用历史通过标记，也不附带受许可约束的工具二进制。

field_reports 包含前后基线、候选及失败轮次，不能拼接重启前后的数据。无人 A/B/A 为每轮预热 5 次、正式 30 次；未测有人脸耗时或视频 UPD。field_reports 中 .py.txt/.tcl 为历史取证，不是新的下载入口；正式下载只按统一说明使用 BitWriter PROGRAM_SRAM。
