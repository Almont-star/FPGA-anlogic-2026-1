> 本文件保留 **L04_r3 历史验证记录**。2026-10-24 根据用户亮度反馈，当前工作区已进入 AE56 调参，最新记录见 `AE56_VERIFICATION.md`；不要把下方 r3 数字当作新版本的构建结果。原 r3 交付文件和哈希不变。

# L04 验证记录（2026-10-24）

本文件只记录实际获得的证据。L04 是离线候选，尚未烧录或通过实机验收；不替换原已验证 L03。

## 仿真

- 原有回归：27/27 PASS。日志位于 `integration/video_source/fpga/sim/work/icarus/`。
- 新增回归：8/8 PASS。记录见 `tests/results/summary.json`、`tests/extensions_final.log`；实际测试 RTL/头文件哈希见 `tests/results/source_provenance.json`。
- 正式顶层最终重测：1/1 PASS，`WRAPPER_L02_IMAGE_PASS bytes=43200`。最终日志位于 `tests/wrapper_final/tb_design_top_wrapper_controls.log`。
- 厂商 PHY/DDR 在顶层仿真中是黑盒，以理想视频注入；43200 字节图像传输通过不能代替真实双板/摄像头/显示器验收。

新增测试覆盖：模式/HUD/AE 控制和按键优先级；邮箱一致性及忙时溢出；亮度完整帧检查；AE 调整方向、上下限、死区、稳定期、配置/统计超时、NACK 和恢复；FILL 独立显示；HUD 字形/十进制/隐藏；DDR 帧号关联、重复读、半帧、地址间断、覆盖、元数据迟到、下溢、时间回绕及复位。

真实 I2C 主机仿真检查曝光/增益的五笔寄存器写入，而非仅查看 AE 请求信号。曝光编码 0x0456、增益索引 16 的线上数据应为 `6c3e0000 / 6c3e0145 / 6c3e0260 / 6c3e0803 / 6c3e0920`。

## 构建历史与约束检查

| 构建 | 结果 | 是否可作为本次候选 |
| --- | --- | --- |
| L04_r1 | 完成 bitgen，但 routed SWNS -0.207ns、STNS -2.890ns；早于最终 I2C 错误处理 | 否 |
| L04_r2 | 发现 TD 未按预期应用过程式 SDC 后，在物理构建前主动停止；输入哈希未改变 | 否 |
| L04_r3 | 综合、布局布线、bitgen 均完成；routed SWNS +0.212ns、HWNS +0.020ns、TNS 均为 0 | 仅离线候选，未上板 |

`read_sdc` 接受了带 Tcl 循环/变量的文件，但没有得到预期例外。因此最终 `integration/video_extensions.sdc` 采用显式命令，不以“文件解析无报错”当作约束生效证据。

在 r1 既有布线数据库上单独重算显式约束：SWNS **+0.128ns**、STNS **0**、HWNS **+0.020ns**、HTNS **0**（`tests/r1_cdc_flat.timing`）。这是旧数据库复核，不是最终 r3 的时序结果。

定点检查表明状态邮箱 payload 确实按 10.000ns datapath budget 检查（`tests/r1_status_payload.timing`），req_meta→req_sync 仍按 13.333ns HDMI 时钟检查 setup/hold（`tests/r1_status_sync.timing`）。不是把整个模块或同步器后级一概 false-path。

## CDC / 时序结论的边界

- 构建要求原 16 + 新增 158 = 174 个准确命名的同步寄存器存在，综合和物理阶段均审计。存在性及 ASYNC_REG 属性不等于物理放置/MTBF 的完整签核。
- 保留五份冻结约束，新增约束单独存放；握手仅切异步进入首级，held-bus 请求 10ns datapath/skew 约束，Gray 请求 20ns 约束且每 1us 更新。
- 冻结基线中跨时钟异步分组可能优先于 max-delay。当前 `report_path_skew` 未给出有效的逐约束 skew 行，不能宣称所有 Gray/邮箱物理 skew 已被工具独立签核。需进一步物理 CDC/复位/时钟检查。
- STA 覆盖率不是 100%；“routed setup/hold 通过”只针对本次实际约束下被分析的路径，不代表未约束路径、安全复位或板级时序全部通过。
- 因而始终保留 `full_cdc_signoff=false`、`board_verified=false`。上板前后按照 README 的清单验收。

## 最终结果

最终审计：**16/16 项检查通过**，见 `builds/video_L04_r3/candidate_audit.json`。复核入口：`scripts/audit_candidate.py --build-tag L04_r3`。

- TD 两阶段返回值均为 0，完成标记存在，CDC 对象检查完成，无 ERROR/FATAL。
- 构建前后输入哈希完全一致；五份原始冻结约束未改变；原 L03 的 274 个已记录文件未改变（`tests/preserved_L03_audit.json`）。
- 综合和物理阶段各检查到 174 个准确同步寄存器对象。
- 最终 routed：**SWNS +0.212ns / STNS 0 / HWNS +0.020ns / HTNS 0**。STA coverage **96.28%**。
- 物理资源报告：LUT6 **16826/21216（79.31%）**，slice **17591/21216（82.91%）**，寄存器 **16299/42432（38.41%）**，ERAM **61/108**，DSP **10/40**。余量有限，本轮没有再加入运动检测。
- 最终数据库的独立定点复核：状态 payload 仍使用 10ns budget（setup slack +8.825ns），11 条抽查的握手后级路径都有 setup/hold 分析且无违例。见 `tests/r3_bound_samples.json`、`tests/td_final_bounds.log`。这仍不等于所有 CDC 路径和 MTBF 的签核。

交付目录：`delivery/L04_r3/`。默认供人工选择的压缩视频板候选为 `L04_video_candidate_compress.bit`，不自动烧录，未覆盖旧归档。

| 文件 | 字节 | SHA256 |
| --- | ---: | --- |
| L04_video_candidate_compress.bit | 1451377 | 9ED0DB6E2A9E0E1FFAAA5DB5ED52A71648C5C7B6393E9D0BDD174A4342C2FC98 |
| L04_video_candidate.bit | 1789539 | 51F297D52A7F8584B9D2F481BC6FEB7175D15A39ABB38FC5DB00195F08C6EEB9 |

这两个 bit 来自同一个 r3 构建，分别为压缩/未压缩格式，不是两个不同算法版本。

## 保留与回退

原 L03/quality20、AI 板源码与 bit 不在本次修改范围。输入追溯见 `L03_input_manifest.json`；已有文件改动清单见 `tests/source_delta.json`。不自动烧录，不覆盖旧归档。所有实验性构建保留独立目录，失败/中止构建不能误作最新可用 bit。
