# SC520 画质优化尝试

本分支是 SC520CS 移植及画质试验资料归档，基线为 main `9669feb44cb9027e9a42991c4b0ed5e27d5b56ac`（F17）。本次整理不改 SC500 RTL，不生成 SC500 bit，也不把任何试验版本提升为稳定版。

**P5：仿真和实现通过，板上画质效果尚无确认结论。粉边仍未解决。** 历史照片和反馈不能作为 P5 的板测通过证据。

- [SC500 迁移指南](SC500_MIGRATION.md)：处理链路、候选模块、接入顺序、位宽、资源和回退。
- [版本演进及 17 个目录登记](VERSIONS.md)：每个目录的用途、对应源码、仿真/实现/板测状态。
- [板测文字记录与证据边界](BOARD_RESULTS.md)：照片编号、读数、观察与未证实推断。
- [P5 工程入口](../../fpga/sc520/README.md)：冻结源码、重定位、测试与 bit 身份。
- [Release 附件与 SHA-256](ASSETS.md)：官方原 ZIP、13 份交付包、独有实验补充包。
- [完整机器索引](archive_manifest.json)：12,095 个保留文件的原路径、SHA-256 和去重后的准确存储位置；另列 4,270 项排除记录。
- [本轮归档验证](ARCHIVE_VALIDATION.md)：重新做了什么检查，以及哪些实现证据属于历史记录。

Release：[sc520-quality-attempts-20261019](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/tag/sc520-quality-attempts-20261019)，标题“520画质优化尝试”，标记预发布。附件共 15 个 ZIP 和一份 `SHA256SUMS.txt`。Git 分支只放可阅读 P5 源码、测试和索引，大附件放 Release。

原始资料来自 `C:/Users/35087/Desktop/FPGA-local-tools/SC520CS摄像头资料.zip`；原实验目录位于 `C:/Users/35087/Desktop/FPGA-anlogic-2026-1/fpga/experiments/`；交付原件位于同仓库 `bitstream_archive/test_versions/`。这些原件和桌面未提交改动保留在原处。

对话板测照片只保存编号、读数和文字，不上传原照片。官方包内手册、示例完整保留。F9/F10 上传副本删去共 3 张原照片，原始历史清单保留，同时增加删减说明和实际上传内容校验表；详见 [ASSETS](ASSETS.md)。其余源码 ZIP、bit、报告没有因此改变。

这是按内容哈希去重的资料归档，不是把 17 个目录简单压成一份不可追溯的大 ZIP。需要还原实验目录时，下载全部附件后运行：

```powershell
python docs/sc520/tools/archive_tool.py verify --assets D:/SC520-assets
python docs/sc520/tools/archive_tool.py restore --assets D:/SC520-assets --destination D:/SC520-restored
# 也可只恢复一个实验，目标下保留原 fpga/experiments/... 层级
python docs/sc520/tools/archive_tool.py restore --assets D:/SC520-assets --destination D:/SC520-restored --experiment 20261013_sc520_pre_tone_p5
```

工具只读取本地附件，不下载、不执行归档中的脚本；恢复前核对附件和目标文件，遇到不同内容拒绝覆盖。省略的工具缓存、仿真可执行文件和临时文件不会恢复；相应失败报告、日志、脚本仍可查索引。恢复后的旧报告可能保留原机器绝对路径，这是历史证据，不表示另一台机器拥有相同工具或许可。
