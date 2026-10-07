# P1 基础视频板级检查点

- 正式 TD 工程：`../../td_project/camera_to_dsi_display.al`
- bit：`camera_to_dsi_display.bit`
- SHA-256：`B830041F43E93BDF4AB67D301E0F4CF0E5C0614513530251B94B8927CC9B96D3`
- 来源：`td_project/p1_modefix_20260923/camera_to_dsi_display.bit`，与该归档文件逐字节相同。
- 构建：TD 6.2.178840，setup +3 ps，hold +20 ps，STA coverage 96.12%；修改按键前的 Questa 行为仿真 12/12 通过。
- 板级观察：用户通过 JTAG `PROGRAM_SRAM` 操作后提供照片，实时摄像头画面、原彩、灰度和黑白边缘画面可见。BitWriter 下载成功日志尚未留存。
- 未解决：K1 首按无明显变化，长按亦未解决；KEY2/3/4 未见响应；绿色目标框范围偏大；安防、长时稳定性均未验收。

这是基础视频与模式切换的保留版本，不代表赛题二全部功能或 release 验收通过。禁止用本检查点进行 Flash 烧录。
