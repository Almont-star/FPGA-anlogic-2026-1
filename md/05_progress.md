# 05 Progress — 当前状态

## 已完成

- P0：PH1P35MDG324 + SC500CS + HDMI 已完成一次 JTAG `PROGRAM_SRAM` 真实画面验证；此结论仅表示基础链路短时通过，不代表长期稳定性签核。
- 仓库已将 P0、正式 xt_vision 工程、自定义 RTL、仿真和 release 分层。
- 赛题二资料、板卡与外设约束来源已记录。
- 自定义 RTL 已完成同步低有效复位、统一默认参数、帧级 CDC 邮箱和 HDMI 域 OSD 快照改造；候选模块已列入 `xt_vision` TD 工程。
- 新增灰度、模式、报警、流集成、CDC、OSD、app 顶层 testbench；目标统计 testbench 已改为小尺寸帧。

## 进行中（本轮）

- 在 TangDynasty 中编译新增模块，并核查 `vision_app_top` 边界收敛前后的官方 ISP 数据通路。

## 待办

1. TD 中为新增 app RTL / testbench 核对工程文件列表。
2. xt_vision 完整综合、布局布线与时序签核。
3. JTAG `PROGRAM_SRAM` 上板完成切换、OSD、检测和报警验收。

## 已知问题

- 本开发环境未发现 `iverilog`/`verilator`；已发现 TD 命令行程序，但本轮未执行 TD 综合/仿真，验证仍待执行。
- `vision_app_top` 已建成并被列入工程；为避免在未编译的状态下冒险重接 ISP，正式 wrapper 目前只先接入 CDC/OSD，完整例化收敛为阶段 3 待办。
- P0 的 `.al` 有用户未提交工作树状态，必须保持原样，不能纳入本轮提交。
