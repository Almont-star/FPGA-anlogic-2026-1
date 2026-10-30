# L10 双板 AI 控制 SRAM 测试候选

L10 仅调整 VIDEO 控制、双 bank 快照、AI 结果显示与蜂鸣器。AI 固件、模型、两板协议、引脚和时钟保持原版本。L08/L09 目录只读，完整文件哈希由资格脚本复核；`BASELINE_L09.json` 保持原 1670 文件、659 个复制文件记录，不补写或重建旧记录。

SW1 下拨（0）启用自动 AI；K1 请求按键之后的下一张完整 RGB 帧，优先于自动请求。正在发送的 active 帧不能被替换，最多保留一张最新 pending 手动帧。SW1 上拨（1）停止新提交，并关闭所有 AI 显示与 AI 蜂鸣；已开始事务继续原握手、超时与重试，旧 epoch 的结果不显示、不报警。

新的有效 UNKNOWN 结果启动连续 5 秒低电平蜂鸣。登记结果有 WARN 标记也不响。重复包、坏包、LAST 不延长蜂鸣，后来的非 UNKNOWN 不提前结束已启动的 5 秒；关闭 AI 或复位立即停止。SW5 为蜂鸣器硬件通断，听音验收须接通。SW4 和普通视频键原功能保留。

结果字段、来源与 epoch 在 sys50M 域原子批准并保存，旧 RX 包不能覆盖当前已批准显示。可见层保持 fresh 2 秒、LAST 保留至 10 秒、AGE 每毫秒更新，不新增 CDC。新提交同时要求 AI 开启且帧 epoch 等于当前 mode epoch。

计划正式 VIDEO 构建标记 `L10_video_r5`；apps 和全量回归标记 `L10_r5`，均待新证据验证，不能预先记 PASS。同源码的 27 apps 已由父任务单独启动；全量 runner 可显式 `--reuse-apps` 接受其完成报告，仍执行其余全部测试并要求 `scope=all`、全量来源快照不变。默认不复用，实际重跑 apps 且拒绝覆盖旧目录。r1 来源失效、r2/r3/r4 诊断构建均不得用于资格判定。TD 由父任务单独调用。本目录没有继承的 `video/s` 镜像，构建准备步骤从当前 `video_source` 新建并逐文件验证。新增 CDC 约束只放在附加 `video/integration/video_image.sdc`，五个原物理约束不改。外部日期已到 2026-10-30；隔离目录和交付命名按约定保留 `20261029`。

L10 聚焦 UX 功能。VIDEO CAP 仍是 TX release/reset 到接受已锁定 buffer 的墙钟观察值；模式关闭、重新开启和手动排队可能引入调度等待，首帧 CAP 或跨模式 UPD 可能包含停留时间，不能解释为曝光或纯采集时长，不能用于宣称模型提速或替代 L09 正式 A/B/A。AI LPF1 和协议字段不变。

全量回归包含六个 L10 bench，新增 `tb_ai_snapshot_full_L10` 用默认 1280×720 输入到 160×90 输出的 gradient、双 bank 各 43200 bytes 全地址逐字节检查，补充小 geometry 未覆盖的 16 位除 3 高地址与全尺寸 RAM 验证，并覆盖 busy 两次 KEY 替换、OFF/ON 手动描述符保持和新 epoch 图。须待新 bench 完成并 freeze 后才启动正式 all runner，当前不预先记测试 PASS。

合格包提供 `VIDEO_L10.bit` 和 `VIDEO_L10_compress.bit`。AI 直接引用原 L09 sealed `AI_L09.bit`，SHA256 为 `d12c00ca866a50ad7218829870973848f3109370790f863fb09772a8eb97f728`，不重新构建、不重新写模型或 Flash。

物理验收、实际烧录、10 分钟运行和正式 A/B/A 均为 **NOT_RUN**。离线通过只允许交付 SRAM 测试候选，不能视作板上验收或速度提升结论。

- [操作和回退](docs/L10_operation.md)
- [构建、回归和证据](docs/L10_build_and_validation.md)
- [物理验收表](docs/L10_board_acceptance.md)
