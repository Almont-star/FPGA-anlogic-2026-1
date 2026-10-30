# L09 构建与验证边界

## 本轮 AI 独立构建

构建目录：`builds/ai_L09_fused_r1`。冻结源码、固件和物理约束后重新综合、布局布线、STA、CDC 对象/路径查询，再生成 bit。没有沿用 L08 的 STA 通过标记。

| 项目 | L09 AI |
|---|---:|
| LUT6 | 16,550 / 21,216 |
| Slice | 17,522 / 21,216 |
| ERAM | 78 / 108 |
| DSP | 25 / 40 |
| PLL | 3 / 6 |
| GCLK | 4 / 32 |
| Setup WNS | 0.104 ns |
| Hold WNS | 0.020 ns |
| Setup/Hold TNS | 0 / 0 |
| 违反端点 | 0 |
| STA 覆盖率 | 98.57% |
| Corner | Slow + Fast |

当前 AI bit SHA-256：`d12c00ca866a50ad7218829870973848f3109370790f863fb09772a8eb97f728`。
最终应以交付 manifest 与 qualification 中的哈希重新核对，不因文档里的文件名或数字直接烧写。

资源与 L08 相同不代表复用了构建；ROM 初始化内容已改变。固件仍受 `__bss_end < 0x6000`、32 KiB BRAM 与 8 KiB 栈预留限制，未缩栈或扩容。两行融合版保守静态完整调用栈上界 4,736 字节，代码/BSS 末端 24,412 字节；尚余 164 字节，不能随意增加板端功能。

视频板与 FPGA RTL/物理约束保持 L08 哈希一致，本轮不重新构建或发布视频 bit；明确复用已验证来源的 L08 视频配置，不把复用写成 L09 视频重新验证通过。

## 证据入口

- `tests/l09/math.json`：256 个量化输入、1,021 个四像素和、边界覆盖；同时核对尚未使用的坐标递推恒等式。
- `tests/l09/numerical.json`：冻结 L08 native 基准，312 个检测输入、12 个完整 wire、6 个原 384 诊断输入；比较身份输入、裁剪、原始输出/embedding 和全部 32 个 BFResult 字。
- `tests/l09/system_regressions.json`：本轮新执行身份 20×97 层、负例、260 个 Pillow 裁剪、12 个 wire、真实 GPIO/CPU/CNN、真实超时、四种 SPI 启动；状态须为 PASS，不能只看个别旧报告。
- 系统验证使用 `tests/l09/L09_system_r1/w` 内冻结工作区，两个 DLL 的别名只在该工作区调整；源文件与最终选用的融合 DLL 均有哈希绑定。执行/失败记录、命令、运行时间保留在该 run 目录。
- `tests/l09/host_performance.json`：fake serial 与合成数据测试，不能视作实板采样。
- `tests/l09/build_review.json`、`builds/ai_L09_fused_r1/sta_signoff.json`：本轮资源、警告、约束与时序审查。
- `tests/l09/rtl_profile_comparison.json`：同一输入的单次行为 DDR 仿真比较，不是实板 median/P95。
- `qualification/L09_summary.json`：对上述证据、源码、构建和 L08 未改动状态的失败关闭核验。

旧复制报告不是 L09 证据；例如根目录 `update/evidence` 中保留的旧报告，不替代本轮冻结工作区的身份验证报告。

## 尚未关闭的边界

保留原设计中的 vendor warnings、未约束 IO/路径和时序覆盖空缺。CDC 的寄存器/路径审计不是完整物理 CDC/MTBF 证明，不描述为零警告或 100% STA。

离线全部通过仅允许控制条件下 SRAM 测试。没有实际 L09 下载、场景级 A/B/A、UPD 对照及至少 10 分钟验收记录时，`physical_speedup_qualified` 和 `final_release_qualified` 均为 false。模型 Flash 和 FPGA 配置 Flash 本轮都不写入。
