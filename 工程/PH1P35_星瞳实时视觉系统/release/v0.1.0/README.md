# v0.1.0 发布清单

在此目录放置经上板验收的最终 bitstream 与以下信息：构建日期、TD 6.2.1 精确版本、Git 提交号、时序摘要、板卡编号、摄像头编号、HDMI 显示器、P0/P1/P2 验收结论和演示视频路径。

当前没有可发布 bitstream。2026-09-21 的首轮 P&R 虽生成 bitstream，但最终 setup WNS 为 −0.077 ns，未通过签核，已明确禁止作为下载或烧录版本。随后已在 `rtl/app/xt_osd_overlay.v` 对 HDMI mixer 与 OSD 的边界加入一拍 RGB/时序流水；更新后的源码已完成综合，仍须完成对应 P&R、最终时序检查和板上验收。
