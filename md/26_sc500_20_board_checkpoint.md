# SC500 20：画质上板检查点与main基线

2026-10-20，用户确认“20有很大进步”，并要求将这一版上传main、进入AI部分讨论。此条是用户对当前画质的实际反馈，不扩展为量化降噪比例、全部模式验收或长时稳定性通过。没有收到本轮实拍照片/视频及完整下载日志。

## 当前入口

- 正式TD工程：`fpga/xt_vision/td_project/camera_to_dsi_display.al`，SC500CS、PH1P35MDG324、720p。
- [20上板bit](../bitstream_archive/test_versions/sc500_quality_20261019/20_sc500_mild_raw_denoise.bit)，HUD F20，1789539字节。
- SHA256：`C73A7303333AF570192E2DFD8E685FFBAB8A72E7C90A2839EC0544B11776BF94`。
- [19/20对照与17回退包](../bitstream_archive/test_versions/sc500_quality_20261019/)、[测试说明](../bitstream_archive/test_versions/sc500_quality_20261019/BOARD_TEST_GUIDE.md)、[源码ZIP](../bitstream_archive/test_versions/sc500_quality_20261019/sources/sc500_19_20_sources.zip)。
- [17历史发布与回退](../bitstream_archive/releases/optimized_20261007/)，保持原样。

## 与17相比

只有5项生产输入增加或改变：新增`xt_raw_horizontal_denoise_4.v`，修改RAW tone、isp_top、wrapper版本号和.al源清单。RAW降噪置于扣黑/提亮前，同一Bayer相位的C/L2/L4极差不大于8时取`(2C+L2+L4+2)>>2`，否则保留C。使用原始历史；首四像素旁路，valid间隙保持，独立SOF清资格，行尾处理后清资格。

两拍滤波后接两拍tone，所有帧行标志及dest同步。黑位64不变，阴影曲线最大斜率12降到8。19用同曲线但滤波旁路，20启用；18资源实验及SC520各实验均未迁入。曝光、传感器增益、AWB、原按键、末级色度滤波、5项约束及73项引脚映射保持17。

## 验证及复现

20每版Icarus应用27/27、Questa应用20/20；24种M/S组合逐拍检查、真实wrapper/按键/复位/OSD/统计4项通过。独立RAW参考覆盖全部1024输入、四相位、跨字、SOF/行边界/valid间隙/复位及两份完整720p帧。真实SC500 ISP在每个模拟器运行3个720p帧（1预热+2测量）；原生ISP仅M0/S0，Icarus彩图E1、Questa彩图E0。不能称24种组合均做了原生ISP验证。

20综合使用17148 slices、41 ERAM、8 DSP；两角布线setup +0.330ns、hold +0.020ns，TNS和违例0，STA覆盖96.27%。20中断后复用同源成功r1综合数据库，在新r2目录完成物理实现及bitgen；未重命名失败构建冒充成功。相比17多1条HDL-5001匿名中间网络命名告警，精确技术审查与17项探针证据保留在交付包中；未放宽约束。

本次迁入先核对工作区全部220项实现输入原始SHA，再核对Git索引全部220项仅允许CRLF/LF换行转换；冻结源码ZIP保留原始字节和SHA。保留原bit，不因迁入重新生成bit。补入候选验证时已经使用的5个reference/models仿真夹具；它们不属于综合输入。main新RAW入口promote20_r2逐像素复测通过（464686拍、1855924输出像素），摘要和日志见`fpga/sim/raw_quality/evidence/`。新入口初次汇总误匹配PASS字样，仿真本身已通过；修正入口后r2完整重跑通过，DUT未变。原比较包是2026-10-19/20离线交付的历史快照，其`BoardVerified:false`保留当时含义；板测新结论以本文及`05_progress.md`为准。

重建使用`fpga/scripts/build_td.ps1 -TDHome <TD目录> -BuildTag <新唯一名>`，完整应用回归使用`fpga/sim/run_iverilog.ps1`；Questa需要有效本地许可。冻结源码ZIP与向量ZIP、原测试代码和日志已归档。历史证据的绝对路径用于追踪，部分实验脚本需按包内README恢复参考目录；不包含厂商许可证、物理数据库或私人照片。

## 当前边界与下一步

仅PROGRAM_SRAM。画质改善已获用户确认；白纸高光、红色目标、弱纹理、全部模式及至少5分钟稳定性仍需按需要补验。此检查点不代表最终赛题release或完整CDC/电气签核。

20作为下一阶段视频输入基线。用户已明确AI目标：检测人脸并框选，已登记身份显示绿框及A/B/C，陌生人显示红框；性别作为登记资料。录入方式、模型结构、输入尺寸、推理速度、拒识门槛和验收数据仍待讨论，本次未加入模型、训练或推理逻辑。
