# SC520 P5 冻结工程

这是从历史交付 `sc520_P5_pre_tone_20261013/sources/sc520_P5_sources.zip` 原样导出的285个文件；231项构建输入保持原始字节。P5/F60，默认T0，摄像头/引脚仍为SC520CS与PH1P35MDG324，不能用于SC500。

**仿真和实现通过，板上画质效果尚无确认结论。** 本次只验证归档、源码身份、重定位和可复现测试；没有重跑TD实现或板测。

- [总入口](../../docs/sc520/README.md) · [SC500迁移指南](../../docs/sc520/SC500_MIGRATION.md)
- [冻结P5报告](p5/REPORT.md) · [历史下载说明](p5/README.md)
- [Release](https://github.com/Almont-star/FPGA-anlogic-2026-1/releases/tag/sc520-quality-attempts-20261019)：下载`sc520_P5_pre_tone_20261013.zip`取得对应bit、报告、验证日志及回退说明。

对应bit SHA-256：`21bc2e4525a9e045f9bbffde05f332bffbdc3c77d69c99b8f1ac742f39ae7b03`。bit不放进Git源码树。历史实现pre_tone_r5：setup +0.107ns、hold +0.020ns、STA覆盖95.92%，Slice19202/21216、ERAM40、DSP20；只代表原SC520构建。

## 打开与重定位

先在仓库根目录验证冻结快照，再运行项目自带重定位脚本。该脚本只更新`.al`的Project Path元数据并检查所有File引用位于本P5目录；RTL不变。重定位后的`.al`哈希与历史快照不同是预期现象，不要把它冒充原始构建输入。

```powershell
python docs/sc520/tools/check_p5.py
python fpga/sc520/p5/relocate_project.py
python docs/sc520/tools/check_p5.py --relocated
```

随后用TD打开`p5/color_tone/fpga/xt_vision/td_project/camera_to_dsi_display.al`。引脚、约束、生成IP封装和加密HDL均在目录内；TD/Questa/Icarus工具安装与许可不随源码附带。历史某些README/脚本仍带旧绝对路径和继承版本文案，以本入口及P5顶层/源清单为准。

## 测试入口

```powershell
# 先阅读各脚本开头的工具路径设置，按本机安装路径适配；勿改算法
python fpga/sc520/p5/pre_tone_tests/run_filter.py
python fpga/sc520/p5/temporal_integration/run_full_probe.py --tag archive_check
python fpga/sc520/p5/verify_app.py
```

第一个需要NumPy和Icarus，第二个需要Questa，第三个为应用Icarus回归。`package_p5.py`、`validate_p5.py`是当时打包/核验原桌面交付目录的历史脚本，不是本归档的新发布入口；不要在干净clone上直接运行并假定路径已迁移。既有测试证据见Release的validation，独有失败日志/脚本见补充包的索引。

## 板上对照

仅JTAG `PROGRAM_SRAM`试验，先保存已知可用的SC520回退bit。P5：T0实拍滤波开/AWB自动；T1合成RAW；T2实拍滤波开/固定unity；T3 tone后合成RGB；T4合成RAW/固定unity；T5实拍/tone旁路；T6实拍/新滤波旁路/AWB自动；T7实拍/新滤波旁路/固定unity。

优先在同一静止场景比较T2/T7，避免自动白平衡收敛影响；再回T0看正常颜色下的亮度、颗粒、文字与运动。T5偏暗是tone旁路的预期对照。粉边未专门校准；相机时钟约23.81MHz，720p60为标称，P5实际帧率尚未测量。
