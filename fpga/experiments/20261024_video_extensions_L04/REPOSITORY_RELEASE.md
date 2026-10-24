# main 发布说明：L04_r4_AE56

提交备注：**除ai内容均已完成**。

## 正确工程入口

- 本次最新视频工程：本目录 `integration/video_source/`，附加通信 RTL：`rtl/`。
- 正式构建入口：`integration/build_video.ps1 -BuildTag <新且唯一的标签>`。不要仅运行裸 .al 工程来替代脚本添加的通信/CDC 约束。
- 已使用的视频板 bit：`delivery/L04_r4_AE56/L04_AE56_video_candidate_compress.bit`；同目录未压缩 bit 是同一设计。
- 原 r3：`delivery/L04_r3/`，供历史比较；AE56 使用自己的目录，不覆盖旧版。
- 板测反馈：`BOARD_ACCEPTANCE_20261024.md`；离线证据：`AE56_VERIFICATION.md`。

仓库根目录旧 `fpga/rtl` 和 `fpga/xt_vision` 保留远程 main 已有版本，**不是本次 L04 的工程入口**。AI 相关 RTL/通信依赖保留原本内容，本次没有训练、替换模型或更新 AI 板 bit。

## 上传范围与字节保真

包括本次全部正式构建输入、仿真源码、脚本、约束、参数/ROM 文件、交付 bit、日志/时序/资源报告、历史 r3 回退包，以及 quality20 清单中的 220 个冻结基线输入与原清单（用于五份约束校验）。
不上传可重建的 TD 二进制数据库、仿真可执行文件、厂商模型缓存、重复中间 bit 和本地无关历史实验。不改写远程已有历史。

`.gitattributes` 对本次快照和冻结基线禁用文本换行转换，保证克隆后源码哈希与已构建版本一致。运行：

```powershell
python fpga/experiments/20261024_video_extensions_L04/scripts/verify_repository_snapshot.py
```

验证发布清单、正式构建输入、冻结基线、扩展测试来源和两个交付 bit 的字节一致性。它不是重新运行综合或板测。

## 工具与路径限制

原始工具：TD 6.2.178840、Icarus、Python；本机 TDHome 为 `C:/Users/35087/Desktop/FPGA-local-tools`，Icarus 为 `C:/iverilog/bin`。厂商工具与库不随工程上传。

保留的 `.al`、`video_preparation.json`、构建 manifest 和部分脚本包含本机绝对路径。原路径下可按现有入口使用；换机器/目录须先做路径重定位、安装工具并使用新 BuildTag。不要为“看起来通用”直接改掉已测试快照或历史清单。`prepare_video.py` 是旧版复制准备脚本，不是 L04 重建入口，禁止覆盖现有候选。

`L03_input_manifest.json` 是前序版本的历史保护记录，不表示本次上传了整个 L03 旧实验树；本次构建实际需要的通信和视频输入均已随 L04 快照上传。

## 验证与状态

新增仿真 9/9、原有回归 27/27、独立顶层复测 1/1、最终审计 16/16 通过；布线后 SWNS +0.123ns / HWNS +0.020ns，TNS 0。
用户已确认本次 AE56 及上述实际使用检查无问题。本次“除ai内容均已完成”是用户要求的开发里程碑备注，不扩大为完整 CDC/MTBF、所有故障注入、仪器标定或正式竞赛验收通过。
