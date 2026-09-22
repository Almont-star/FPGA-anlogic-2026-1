# 星瞳 P35 实时视觉系统

安路 FPGA 赛道选题二：基于 PH1P35 的实时数字图像处理系统。目标是完成 MIPI 摄像头采集、视频缓存和图像处理，并通过 HDMI 实时输出显示。

每次开始开发时，从本机资料区复制官方例程到本目录，保留原例程不改，再在副本上开发。官方选题二资料在 `C:\Users\35087\Desktop\FPGA-local-tools\安路资料\01_官方赛题包\赛题相关资料指引\`，其中包含 PH1P35A 比赛资料包和赛题 Q&A。

## 当前工程入口

- `work/00_p0_baseline/`：官方 Lab1 的只读式本地工作副本，用于 P0 回退和 720P60 基线验证。
- `work/xt_vision/.../td_project/camera_to_dsi_display.al`：正式 TD 6.2.1 工程；它引用 `rtl/` 内的自定义应用模块。
- `rtl/app/`：模式切换、灰度/Sobel、颜色分割、目标统计、运动入侵、告警和 HDMI 覆盖层。
- `constraints/xt_vision.adc`：视频基线加 KEY/LED/蜂鸣器候选约束；TD 实际使用的副本在正式工程的 `user_source/constraints_source/pin.adc`。
- `docs/阶段验收记录.md`：唯一阶段验收状态；任何上板结论必须写入此表。

当前 RTL 已通过 TD 6.2.1 的设计展开；综合优化受本机许可证缺失阻塞，未生成可下载 bitstream，也尚未执行 P0 上板验证。
