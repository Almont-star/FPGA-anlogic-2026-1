# 24 图像清晰矫正版：C8 板测检查点与整合建议

日期：2026-10-06。分支：`codex/image-clarity-correction`。用户明确确认08相比06有非常大的提升，并授权保存该版到GitHub分支。中文名称沿用用户的“图像清晰矫正版”，技术实现是RAW黑位扣除和阴影映射，不是恢复光学焦点、超分辨率或最终画质签核。

## 本次实物结果

用户声明第一张06、后两张08。照片屏幕身份分别C6/C8/C8，均N400/V1、H000；数值十六进制。第三张按前一轮操作作为遮镜头暗场记录，但本条消息未重复文字确认遮挡操作。

| 版本/场景 | R A/L/H | G A/L/H | B A/L/H | 均值十进制 |
|---|---|---|---|---|
| 06/C6 正常 | 15/10/1C | 16/0B/1B | 15/11/1D | 21/22/21 |
| 08/C8 正常 | 3F/00/9E | 40/00/8C | 3A/00/AA | 63/64/58 |
| 08/C8 暗场照片 | 00/00/08 | 01/00/08 | 00/00/0B | 0/1/0 |

正常均值在这组照片约提高2.8～3倍，暗场均值接近零。正常图的门板、文字、箱包轮廓比06明显可见，用户也确认大幅改善。这里是处理后HDMI网格RGB，不是RAW统计；目标位置/手机自动曝光/反光不完全相同，不能当逐像素配准画质指标。第三张D400是400个网格点近黑，正常D100，并非新的传感器错误计数。

保留结论：当前参数下黑位/阴影映射方案得到短时实物支持。尚未补07、白纸高光、06恢复复测、下载成功日志、连续帧推进或5/30分钟稳定记录，不能据静态照片宣称永久校准、全部模式通过、无噪声或唯一根因定位。

亮场可见颗粒和绿/青色倾向；它们可能来自高阴影增益、RAW非线性与原AWB、手机拍屏/环境反光，照片不能单独分离。暗场最大值仍8/8/11，近黑少量噪声仍存在。下一轮不盲加锐化或整体亮度。

## 成功版本的位置和内容

可下载检查点：[08_blacklevel_shadow_lift.bit](../bitstream_archive/test_versions/blacklevel_tone_20261006/08_blacklevel_shadow_lift.bit)。SHA-256：`EF5FBA8DE4975FEF184FF803041BD535118B33DE4615AC93871785FFDB5B451D`，1,789,539 bytes。

教程：[06/07/08统一操作指南](../bitstream_archive/test_versions/blacklevel_tone_20261006/README.md)。离线详细证据：[23号报告](23_blacklevel_tone_experiment.md)及该包validation/evidence/package_manifest.json。两仿真器各5/5；C8 routed setup+1.055ns、hold+0.020ns，TNS/违例0，STA95.75%非完整签核。原P0/正式源/旧包不变；本次只保存板测结论和分支，不重新编译或写入板卡。

C8源码入口：`fpga/experiments/20261006_blacklevel_tone/black_tone/fpga/xt_vision/td_project/camera_to_dsi_display.al`，只是隔离实验夹具；正式入口仍是`fpga/xt_vision/td_project/camera_to_dsi_display.al`。C8在demosaic之前处理四lane RAW10，同步延迟所有帧控制两拍，扣64并按既定分段曲线提升阴影；Sensor116项表/曝光1990/VTS1000/请求4x、原AWB、官方IP/五原约束不改。该版不含队友全功能/K1模式，不能把实验wrapper覆盖到最新正式wrapper。

三张原图仅本地保存于`bitstream_archive/board_results/clarity_correction_20261006`，附SHA清单；为避免公开房间照片，不纳入GitHub提交。GitHub保留本报告数值/用户结论、成功bit、源码、对照和验证证据。

## 复现和仓库保存边界

分支保存三个候选及control4x参考的193项源码输入、各源冻结和构建脚本；不提交实验TD运行目录、vsim工作库、安装器、许可证、个人照片或P0.al本地改动。原source/仿真清单包含本机绝对路径，是本次证据，异机复现应生成新日志/清单，不篡改旧证据。

离线核心测试：从仓库根运行本批common/run_tests.ps1；真实ISP测试为audit/run_actual_isp.ps1 -Mode 0/1/2 -Simulator Icarus/Questa -RunTag 新标签，依赖随分支保存的control4x参考和厂商源码。行为RAM/除法器边界详见23号报告，生产源注释只在仿真生成副本规范。TD从C8的fpga/scripts/build_td.ps1 -TDHome 本地TD目录 -BuildTag 新标签运行，要求本地已有授权工具；.al文件列表相对源路径可由脚本定位，TD界面绝对ProjectPath可能需按新检出位置设置。不要修改旧freeze后声称同源构建。

## 建议：先最小迁移，再做针对性画质调优

本轮只检查接入点，不实际修改最新工程。最新全功能源仍在独立wangyao-brightness工作区。其isp_top当前把原RAW输入直接送demosaic，后面有AWB、xt_video_pipeline_96模式/风格/统计；wrapper还有旧左右亮度诊断、detail模块（当前诊断关闭）及OSD。

下一步建议移入已验证RAW core，放在同一个demosaic前位置，不更换完整isp_top/wrapper或Sensor表。保留K1模式、队友风格/开关/统计/OSD；先旁路旧HDMI提亮曲线，避免双重增益，原新增降噪/锐化先保持关闭。新增core使用不重复的CompileOrder，不能沿用实验PRJ-5611排序告警作为正式最终配置。

迁移后必须重跑真实ISP流、K1/风格/增强开关、OSD/ROI/红色检测/元数据CDC和打包回归，重做TD/IO/约束/时序。RAW变换会改变灰度/边缘/红色检测的输入分布，阈值不能因为旧测试通过就视为适用。用正式整合候选再短时PROGRAM_SRAM，未通过不替代旧成功bit。

第二步才优化色彩/颗粒：固定场景与参数，对比当前曲线与较低阴影增益、必要时RGB亮度域映射；用灰白/有色目标检查颜色，观察高光保留、暗区纹理及动态拖影。降噪应先于锐化；原来的手动焦距和视野需求仍属光学/传感器窗口问题，软件提亮不能解决。是否启动迁移或先单独调曲线，由用户下一步选择，本轮未自动合并main或队友分支。
