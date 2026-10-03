# 12：2026-10-02 风格修复与资源再优化验证记录

## 1. 结果摘要

- 分支：`opt/p2_lower_resource_20261002`；HEAD仍为用户提交的 `b247fcf2b0827b21f378d76c95d258281d9c1aa9`，本次改动未自动提交或推送。
- 唯一TD工程：`fpga/p2_lower_resource/td_project/camera_to_dsi_display.al`；顶层 `design_top_wrapper`，器件 PH1P35MDG324、speed -3。
- 修复S2黑白几乎全暗、S3/S4难以辨认、S5仅少量亮区的问题；保留六档顺序、按键复用、SW4增强和其余功能。
- 新增目标统计等价资源优化；完整Icarus **24/24 PASS**。
- TD构建 `lower_20261002_r2_stylefix` 完成综合、布局、布线和bitgen；最终setup **+0.195ns**、hold **+0.020ns**，TNS0、违例端点0。
- 本轮没有操作板卡、下载器、SRAM或Flash。新画面效果仍待真实上板。

## 2. 当前交付 bit

```text
C:\Users\Administrator\Desktop\FPGA-anlogic-2026-1\release\p2_lower_resource\p2_lower_resource_20261002_stylefix.bit
```

- 大小：**1,789,539 bytes**
- SHA-256：`6B1261DE80D2ABD0BA7859435B9EDF553882F6BE4757531C81DE05F7D02626D5`
- 与TD输出 `fpga/p2_lower_resource/td_project/lower_20261002_r2_stylefix/phy_1/camera_to_dsi_display.bit` 哈希一致。
- 上一问题版 `p2_lower_resource_20261002.bit` 保留作对照，其报告副本在 `release/p2_lower_resource/history/lower_20261002_r1/`。

## 3. 风格修复

共同原因是旧映射按完整0～255亮度范围设计，而实机室内视频主要落在低半区：固定128阈值使S2/S5几乎全部进入暗色；海报模式最高两位量化使低亮度通道大量为0；伪彩只使用最低几个色档。

| 模式 | 当前轻量实现 | 预期改善 |
|---|---|---|
| S2 黑白 | 灰度≥72白，否则黑 | 普通室内场景同时保留明显黑/白区域 |
| S3 海报 | 通道0～127展开到0/85/170/255，≥128饱和255 | 中间调不再大面积压黑，形成清晰色块 |
| S4 伪彩 | 0～127每16级映射八色色带，≥128封顶红色 | 有限亮度范围也能跨越蓝、青、绿、黄、红 |
| S5 双色 | 灰度≥72浅金，否则深蓝 | 不再只有极少高亮像素进入浅色 |

实现只使用位选、拼接、小比较器和常量查表；没有帧缓存、乘法器、除法器或新增DSP。S0原彩、S1灰度、K1四模式、SW1按键组、SW4增强和报警撤防语义没有改变。

阈值72是针对当前实机反馈的固定折中，不是自动曝光或自适应阈值。不同照度、镜头和显示器下的实际观感必须重新上板确认。

## 4. 资源优化

`target_stats_96` 原实现对一拍四个mask命中串行执行四轮20位计数和12位边界比较。本版改为：

- 4位mask一次popcount后只做一次总数累加；
- ROI命中一次popcount后只做一次ROI累加；
- 拍内先找最左/最右命中位置，再各做一次全局边界比较；
- y边界每拍最多更新一次。

冻结旧实现后，使用随机mask、SOF独立空拍、valid气泡、非四像素对齐ROI边界做 **80帧、2,825次逐拍对照**，frame_done、target_valid、总数、ROI数和四个包围框坐标全部一致。

## 5. 最终布线资源

| 资源 | 原风格版 | 上一优化版r1 | 当前r2 | r2相对原版释放 | 当前剩余 |
|---|---:|---:|---:|---:|---:|
| Slice /21,216 | 16,862（79.48%） | 14,209（66.97%） | **14,151（66.70%）** | **2,711（16.08%）** | **7,065** |
| LUT6 /21,216 | 14,960 | 12,808 | **12,664（59.69%）** | **2,296（15.35%）** | **8,552** |
| FF /42,432 | 14,278 | 11,560 | 11,563（27.25%） | 2,715（19.02%） | 30,869 |
| ERAM /108 | 40 | 33 | **33（30.56%）** | 7 | 75 |
| DSP /40 | 9 | 8 | **8（20.00%）** | 1 | 32 |

相对上一优化版，当前再少 **58 Slice、144 LUT6**；ERAM/DSP不变。最终布局为了高扇出布线复制了少量寄存器，因此FF比r1多3，不能把它误报成所有资源都单调下降。以上均为布线后 `camera_to_dsi_display_phy.area`，不是综合估算。

## 6. 仿真

- `tb_style_map_96`：原有0～255穷举外，增加32/64/80/96低动态场景，明确检查S2/S5分区、S3中间调不全黑、S4跨多个色档。
- `tb_target_stats_equivalence`：80帧、2,825次新旧逐拍一致。
- `tb_design_top_wrapper_controls`：正式wrapper与真实ISP/app调用链通过，新伪彩期望到达实际输出。
- `tb_display_stream_96`：所有风格、增强开关、SOF空拍、气泡和逐拍数据/标志scoreboard通过。
- 原AWB门级等价、RAM行为对照、HDMI mixer等价以及其余功能全部复跑。
- 最终结果：便携Icarus 14 **24/24 PASS**；日志归档在 `release/p2_lower_resource/validation/sim/`。

RAM/AWB测试仍使用明确标识的同步读行为替身，不是加密ERAM硅模型；正式wrapper测试使用理想时钟、注入ISP流和厂商黑盒。没有本轮Questa证据，也不能用RTL仿真替代真实视频链路。

## 7. TD、时序和约束边界

TD 6.2.178840实际构建：`fpga/p2_lower_resource/td_project/lower_20261002_r2_stylefix/`。

| 指标 | r1 | 当前r2 |
|---|---:|---:|
| setup WNS | +0.110ns | **+0.195ns** |
| hold WNS | +0.020ns | **+0.020ns** |
| setup/hold TNS | 0/0 | **0/0** |
| 违例端点 | 0/0 | **0/0** |
| STA coverage | 95.60% | **95.57%** |
| CSI字节时钟setup | +0.478ns | **+2.773ns** |
| HDMI像素时钟setup | +0.110ns | **+0.195ns** |

综合basic阶段的-753ps/22个setup违例是中间结果，最终布局布线已收敛。约束没有放宽；73项物理IO与原基线一致。原I2C无时钟、DDR PLL检查、camera/I2C混用clock/data警告，以及被已有异步clock_groups覆盖的FIFO max_delay仍保留；STA覆盖率也不是100%。

证据位于 `release/p2_lower_resource/reports/`，包括最终area、完整timing、check/exception、route状态和TD日志；机器可读结果为 `resource_comparison.json`。

## 8. 仍待真实上板

- 核对当前bit文件和SHA-256，保存实际下载日志；若用户自行测试，只用JTAG `PROGRAM_SRAM`，不要写Flash。
- 重点拍摄S2～S5：同一室内场景应分别表现为黑白块、少色色块、多档伪彩、深蓝/浅金双色；确认不再出现旧问题。
- 复核S0/S1、K1 M0～M3、M3红色目标绿色填充、SW1四键复用、SW4增强和状态行S/E/B。
- 检查切换不半帧、AWB色彩、行首行尾、Logo/字体、复位恢复；完成5分钟和30分钟稳定性记录。

因此本文件只证明源码级回归、实际TD资源和静态时序通过，不证明当前视觉效果或长期稳定性已经验收。
