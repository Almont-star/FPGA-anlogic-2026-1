# L10 构建、回归和证据

在 L10 根目录执行以下命令。所有测试只访问本地文件和仿真器；不会打开串口、烧录或启动 AI 构建。命令返回非零即失败，禁止沿用旧 pass。结果目录与构建目录使用独立 tag，已存在的目录不得覆盖；调试失败保留后，最终使用约定的正式 tag。

```powershell
python -B l10/run_tests.py --tag L10_r5
# 仅父任务调用 VIDEO TD 构建；本子任务不重复启动 TD。
pwsh -NoProfile -File video/integration/build_frozen_video.ps1 -BuildTag L10_video_r5
python -B video/scripts/audit_candidate.py --build-tag L10_video_r5 --apps-tag L10_r5 --tests-tag L10_r5
python -B l10/qualify.py --build-tag L10_video_r5 --apps-tag L10_r5 --tests-tag L10_r5
python -B l10/package.py --name L10_sram_test_candidate_20261029_r5 --build-tag L10_video_r5 --apps-tag L10_r5 --tests-tag L10_r5
```

`run_tests.py` 重跑原 6 个 protocol/display、27 个 apps 和 9 个 extension 用例，以及 snapshot control、overlay、session、system、visible、snapshot full 六个 L10 bench。资格脚本按同一 `NEW_TESTS` 集合要求六项各自的 compile/run 加上 protocol/apps/extensions，共 15 条唯一成功执行记录；缺任一项或重复均拒绝。`tb_ai_visible_L10` 必须检查新 sys 域原子批准快照，不能以旧 RX 的字段或 sticky viewvalid 代替。真实 wrapper 用例保留原 ISP/显示/诊断/完整图像检查，通过实际 SW1/K1 检查新控制和关闭时事务 drain，供应商 PHY/DDR 仍为黑盒。黄金协议向量在结果目录生成，不改源 bench。

新增 `tb_ai_snapshot_full_L10` 使用生产默认 1280×720 输入、160×90 输出的 gradient，逐字节核对双 bank 各 43200 bytes 的全部地址，补充小 geometry 未覆盖的 16 位除 3 高地址与全尺寸 RAM；还检查 busy 期间两次 KEY 的 pending 替换、OFF/ON 后手动描述符保持及新 epoch 图。bench 完成并 freeze 后才启动正式 all runner，源码进入全量快照；其位于 `video/tests`，不改变已启动 apps 的来源集合。本节是待验范围说明，不预先认定新 bench PASS。

该 bench 已冻结 SHA256 `b549b2d55727b2b45def91445fd8c5ca4b43866e81746ab81d1269ad05a15814`。父任务已在沙箱外完成实际独立预检，exit 0：4 frames、57600 RAM writes、10 次完整 scan、432000 字节核对和 10 次越界检查，retire 2，三个 seed 的 CRC 一致。该 PASS 仅属预检；正式 `L10_r5` all runner 必须重新编译并运行第六项，预检输出与代理沙箱崩溃均不能替代正式执行证据。

生产可见层的默认计时为 `FRESH_CYCLES=100000000`、`DISPLAY_CYCLES=500000000`、`AGE_TICK_CYCLES=50000`，绑定既有 50MHz 系统时钟，分别对应 fresh 2 秒、保留至 10 秒、AGE 每 1ms 更新。资格脚本静态核对默认参数、实际实例未覆盖参数、时钟和可见输出连接；边界行为由新 visible bench 验证。新增可见层不增加 CDC，现有 overlay held mailbox 仍是跨域通道。

以上是未预先合格的 r5 计划命令。全量回归与构建须等全部工具、两份 contract 和源码 freeze、重新生成并核对 policy/SDC 后执行。r1 的来源失效记录和 r2/r3/r4 的诊断构建保留，不沿用其 pass。r4 综合观察为 slice 20337/21216、ERAM 80/108，但严格 CDC 尚有 33 个 missing 对象；资源数据不能替代 CDC 或 routed timing 准入。外部日期为 2026-10-30，L10 隔离目录及交付命名按要求保留 `20261029`。

本轮父任务已先单独运行同源码的 `L10_r5` 27 apps，以并行完成耗时回归与 CDC 工具完善。等待其真实完成、其余来源全部 freeze 后，采用以下显式复用分支；不要再执行上面的默认全量 runner。TD 构建和独立审计仍按上面的 r5 命令运行。

```powershell
# 已由父任务启动；不要再次运行或覆盖 apps_L10_r5。
# python -B video/integration/run_apps.py --tag L10_r5
python -B l10/run_tests.py --tag L10_r5 --reuse-apps
python -B l10/qualify.py --build-tag L10_video_r5 --apps-tag L10_r5 --tests-tag L10_r5 --reuse-apps
python -B l10/package.py --name L10_sram_test_candidate_20261029_r5 --build-tag L10_video_r5 --apps-tag L10_r5 --tests-tag L10_r5 --reuse-apps
```

`--reuse-apps` 不默认启用，也不接受 RUNNING、失败或其他 tag 的报告。必须验证 L10 Tag、Result PASS、退出码 0、Count 27、当前 27 个 bench inventory、ExpectedTests、报告 Passes 与 runner.log 中 27 个唯一 PASS 的集合和顺序一致、InputsUnchanged 为真；重新生成包含全部 `.v/.vh`、PowerShell runner 和 Python runner 的来源集合，要求 Inputs 路径集合与当前逐项 SHA256 完全一致，少 hash、多 hash 或来源变化均拒绝。报告必须绑定真实 runner.log 的路径和 SHA256，并具有有效完成时间及完整同 tag 命令。

复用记录保留请求的 apps 命令、原 PowerShell 命令、`status=reused_source_verified`、`reused_source_verified=true`、count 27 和嵌套 summary/runner_log 的路径与 SHA256；本地 apps.log 是校验收据，不冒充重新运行的日志。开始前、全量结束和资格检查时重复核验这些绑定。资格与打包也必须显式传同一 `--reuse-apps`，且 apps/tests tag 一致。默认路径仍实际执行全部 apps，已有 apps 或 tests 结果目录拒绝覆盖；仅有一个 PASS 字段或 L08/L09 旧标记均不能准入。

每次回归记录开始/结束时间、实际命令、退出码、日志和结果哈希，以及运行前后的源码哈希；仿真期间源码变化将使回归失败。`summary.json` 中 `scope=all` 才能用于完整资格检查。资格脚本重新计算当前源码、报告、bitstream 哈希，不信任继承的 L08/L09 pass。

CAP/UPD 的原计数边界保持不变。VIDEO CAP 是 TX release/reset 到接受已锁定 buffer 的墙钟观察值，不是曝光或纯采集时长。L10 模式关闭、重新开启和手动排队会引入调度等待，首帧 CAP 或跨模式 UPD 可能包含停留时间；跨 AI 暂停后的首条记录不能用于性能比较，重新启用后先做 5 次预热，再采集可比较记录。AI LPF1 和协议字段不改。L10 聚焦 UX 功能，本轮不声称 AI 推理提速或视频帧率提升，不能以 L10 调度观察替代 L09 正式 A/B/A。`tb_ai_system_L10` 使用真实 GPIO/CRC/v2/v4 peer 仿真，不能冒充真实 CNN 再验；AI 沿用已封存 L09。

CDC 依据 `l10/snapshot_cdc_contract.json` 和 `l10/overlay_cdc_contract.json` 落实。旧 `u_image_snapshot` 从实例审计移除时，必须由新双 bank 控制器的状态、命令、应答、busy 同步通道和 held payload 明确替代。其余旧同步对象保留。syn 和 phy 均对每个同步寄存器与 held payload 位执行独立 `get_regs`，cardinality 必须为 1。只接受 RTL 确定位域的 alias，不以通配 false path 放宽缺失对象。

新增约束写入附加 `video_image.sdc`。五个原物理约束、引脚、时钟以及原 extension 约束完整保留。第一同步级之后仍计时；结构对象存在与 STA 通过不等于 MTBF 或完整物理 CDC 签核，保留基线异步时钟组的限制说明。

正式 r5 构建还必须完成全新的 `phy_1/focused_held` routed 检查。冻结的构建脚本自动用本轮 `camera_to_dsi_display_pr.db` 生成 `request.json`、baseline/run Tcl 和独立约束，在两个独立 TD 进程完成原时钟基线与 focused STA，再调用 `--check-focused`。focused 进程须在首次 update_timing 前 clear_sdc -user，加载相同时钟定义和精确 held 约束；Slow/Fast 均检查真实 D/CE 消费端点、10ns 预算、时钟波形与完整对象。该附加 held setup 检查补充原 routed setup/hold 准入，不能替代原检查或视作完整物理 CDC 签核。r4 SYN 诊断观察到双角 38484 个 FF 对、54090 个实际端点、最差 slack 4.681ns，但其来源过期，不得作为 r5 资格证据。

qualification 直接接收 candidate audit 的 `focused_held.evidence_sha256` 全部实际文件，不按扩展名筛选；再从已绑定的 request 展开 inputs、TD 工具及 `implementation_artifacts_before` 的本轮 routed DB 和两份 bit。要求 canonical 绝对路径、原预期 SHA 一致、无冲突、报告 inventory 完整，且 saved audit 与当前 checker 结果一致。闭包写入 `L10_summary.json` 的总 `evidence_sha256` 和 `details.focused_held.evidence_sha256`，最终再次 match；raw `.rpt`、Tcl/SDC、DB 或 bit 在资格后改变均使封存失败。

构建准备从当前源码生成新的 `video/s` 短路径镜像，逐文件比较后固定清单。syn/phy 的来源清单、阶段退出和完成标记、CDC 对象文件、时序报告及普通/压缩 bit 都要来自本轮。routed setup 至少 0.100 ns，hold 至少 0.020 ns，TNS 与违规端点为零，Slow/Fast 均通过，STA coverage 至少 95%。

资格检查重新扫描 L08/L09 完整文件目录，比较已有 baseline 全部路径和 SHA256，并检查新增文件。`BASELINE_L09.json` 必须保持 1670 个文件、659 个复制项；L08 baseline 记录本身也与 L09 封存记录比较。AI 固件、模型和配置源与原复制记录一致；AI bit 固定引用 L09 sealed SHA。打包前后再次核验全部资格证据。

包只包含 VIDEO bit、文档、来源/测试/时序/CDC 证据和 AI 引用，不包含重新构建的 AI 或模型写入工具。apps summary 和 runner.log、全量回归日志/复用收据及测试报告随包封存，manifest 逐文件记录 SHA256；资格证据同时绑定完整回归来源快照及嵌套日志。打包前后再次检查快照完整性，不能通过省略来源项接受修改。缺任一必要新证据即 NOT_QUALIFIED。物理验收、实际烧录、10min、正式 A/B/A 保持 NOT_RUN。

focused 包内仅复制 audit/request、baseline/run Tcl、关键 SDC、clock/summary 报告、对象表和运行/完成日志；`evidence/focused_held/evidence_sha256.json` 保留 canonical 原路径的完整依赖 hash 清单。大量逐路径 raw reports 和实施 DB 留在原 build，不复制入包；其 hash 与来源/工具/两份 bit 一并绑定，package 在复制前后重新核验完整闭包与总资格证据，且核对每份已复制证据与资格预期 SHA 一致。manifest 明确标注 raw reports/DB 未内含，不能把缺少原 build 的精简包声称为可独立重放的完整时序工程。
