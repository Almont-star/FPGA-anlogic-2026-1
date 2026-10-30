# L10 visible snapshot：独立审阅测试建议

状态：建议清单，未实现、未执行，不构成测试通过或 CDC 批准证据。
只新增本文档；现有 RTL、tests、contracts 和原证据保持不变。
父任务负责新增 visible 模块与 bench；snapshot 代理负责 retire 仲裁与 ownership race bench。

## 信号约定与采样规则

下列名称是语义占位符，不要求新增模块采用相同端口名：

- `mode={enabled,epoch}`：sys 域已同步的模式状态。
- `raw`：真实 `cnn_result_rx` 输出，包含 packet_valid/update/state/fresh/display_valid/stale/identity/warning/geometry/frame_id/inference_ms/age_ms。
- `txn={epoch,manual}`：本次被锁定并交给 TX 的事务描述符，旧事务可以跨 OFF/ON 排空。
- `approved`：独立批准的完整可见结果快照，必须包含自身 epoch、结果来源及结果/性能字段。
- `overlay_in`：wrapper 实际送入冻结 overlay 的输入，不能用 bench 自行重建的正确连线代替。
- `E[n]`：sys 上升沿；普通刺激在前一下降沿置入，检查在上升沿 NBA 完成后进行。

区分三个 valid：显示快照是否存在、人脸框 display_valid、接收器单拍 packet_valid。QUALITY/NO FACE 的 display_valid=0 不等于不存在有效结果；仍应有正确 fresh/state/SRC。

普通时序检查在 `@(posedge sys_clk); #1` 后采样。每个关键场景另跑一次上游寄存器在上升沿用 NBA 同时更新 mode/packet/raw 的版本，覆盖“生产者已换 epoch，消费者尚未执行清零”的一拍窗口。对该窗口检查 wrapper 的有效输出是否隔离；不强求内部旧快照寄存器组合清零，只要求不被作为新 epoch 数据送入 overlay。

建议用短参数的 session 报警计时器，检查加载/倒计时次数，避免用墙钟等待 5 秒。overlay 保持原 17-cycle BCD 和真实 req/ack 路径。观察内部状态可以用于对齐刺激，不通过 force 修改 DUT 内部寄存器制造结果。

## T1：故障先打开 view，后到旧 epoch 合法 packet

### 基本刺激

1. 开启 epoch=11，批准 AUTO 人脸 A：frame=101、identity=1、x=100/y=220/w=30/h=40、ms=1234、age=345。确保 A 已真正显示。
2. 启动另一个 epoch=11 的事务 B 并保持 TX/推理等待，记录 B 的 frame_id 与 pixel_crc；txn.epoch 保持 11。
3. OFF 到 epoch=12，再 ON 到 epoch=13，等待两个模式均已被 sys 观察到。此时未收到 epoch=13 的有效结果，overlay 应是 AI WAIT，没有旧框/HUD。
4. 在 E[0] 输入 CRC/shape 合法的全局 fault event：state=6（再用 state=4 重跑），packet_valid=0、update=1、fresh=1、display_valid=0、stale=0、身份/告警/框为零。等待故障确实成为当前可见状态，而非只发一个未被消费的脉冲。
5. 在 E[3] 返回旧事务 B 的匹配 frame_id+pixel_crc 的正常 UNKNOWN：state=2、identity=0、warning=1、框=(300,224,35,40)、ms=5678、fresh=1、display_valid=1；txn.epoch 仍为 11。此包应能让旧 transport 合法排空，但不能变成 epoch=13 的可见结果。
6. packet_valid 降为 0 后，再持续改变 raw.age_ms，模拟旧结果后续 fresh→LAST→过期；不得借 raw 的持续电平或 update 再次打开旧结果显示。
7. 最后启动 epoch=13 的新 KEY 事务 C，返回正常结果，验证恢复：新结果能替换故障；若 C 为 UNKNOWN，报警只由 C 启动一次。

### 必查结果

- 第 5 步旧包允许 raw 被 receiver 更新，也允许旧 TX release/计数完成；不能通过把 packet 挡在 transport 外来“通过”此测试。
- 第 5 步及之后，approved 不得出现 B 的 frame、框、warning、推理时间、来源或 performance 数据；B 不能被重新标为 epoch=13。
- 故障快照不应被旧包替换。故障没有人脸框、SRC 结果行或旧 perf HUD；如果设计有故障过期规则，按该规则转 WAIT，也不能转成 B。
- 旧 UNKNOWN 不得启动、重载或延长 AI 报警；alarm 保持 0，除非此前另有仍应持续的当前 epoch 报警。
- 再跑 fault 与旧 packet 分别相隔 1、2、17、18 个 sys 周期，以及故障已 view-valid 后首次 overlay BCD 空闲时旧包到达的版本。

### 真实链路版

用现有 UART 发包 helper 先发送合法 0x80 fault event，再发送已获 ACK 授权的旧事务 0x01 正常结果。故障 event 不消耗旧事务授权、不完成 TX；旧结果完成 transport 却不改变 approved。全局 event 本身没有 wire epoch，不要在 bench 中伪造一个不存在的协议字段来过滤它。

## T2：mode epoch 与 packet 同拍

### 场景矩阵

每行单独初始化。开始时 epoch=21 且 A 已批准；除 OFF 行外，enabled 保持 1，模拟 status 邮箱把快速 OFF/ON 合并后直接交付新 enabled epoch。

| E[0] 同一消费沿观察到的输入 | packet 的 txn epoch | 预期 |
| --- | --- | --- |
| enabled=1，epoch 21→23，旧 UNKNOWN packet | 21 | 模式切换优先；旧包不可见、不得报警 |
| enabled=1，epoch 21→23，新 UNKNOWN packet | 23 | 沿用现有 session 优先级：该切换拍不接受；不得下一拍凭 raw 高电平补接收 |
| enabled=0，epoch 21→22，UNKNOWN packet | 21 或 22 | OFF 优先，清除可见资格和 AI 报警 |
| enabled=1，epoch 21→23，fault event | 不适用 | 模式切换优先；没有旧字段泄漏。稳定模式后新的 event 可显示 |

第二行沿用已有 tb_ai_session_L10 的“epoch_changed 优先于 packet”约定；只有父任务明确变更该约定时才调整预期，并同时更新 session 与 visible 的一致性检查。

### 逐拍刺激及检查

1. E[-1]：A 是 epoch=21 的完整已批准结果，准备一份与 A 字段明显不同的 UNKNOWN B。
2. E[0]：同时更新 mode 与 packet/raw/txn，packet_valid 只保持一个周期。
3. E[1]：packet_valid=0，raw 保持 B 的 state/fresh/display_valid/框等非零电平。
4. E[2..40]：不再发 packet，跨过两轮 BCD 转换并插入 SOF。
5. E[41] 之后在稳定 epoch=23 再发一次真正的新 packet；应正常批准，并仅对本次新 UNKNOWN 加载报警。

检查重心：

- 模式切换后不存在 `{approved.epoch=23, fields=A或旧B}` 的混合快照。
- wrapper 不得在 mode 已是 23、approved 仍是 21 的一拍里，把旧字段配上 I_mode_epoch=23 送给 overlay。
- 被切换拍丢弃的 packet 不得因 raw.fresh/state 继续为高而补接收；批准与报警次数为 0。
- 下一次真正的稳定模式新 packet 批准/报警次数各为 1，没有把旧 packet 重放或计入。
- 组合边沿前的 enabled/epoch/packet 版本，以及上游同沿 NBA 发布版本都覆盖。检查应在 NBA 后执行，避免 bench 与 DUT 的采样竞争产生假 PASS。

## T3：新 KEY QUALITY 必须替换旧 AUTO source

### 基本刺激

1. epoch=31，先批准并显示 AUTO A：state=1、identity=1、warning=0、frame=301、ms=1234、框=(100,220,30,40)，结果来源 AUTO；perf A 的 frame=301、cap=11/tx=22/wait=33/interval=44。
2. 把控制请求状态依次改为 KEY CAPTURE、KEY QUEUED、KEY RUNNING。在 B 尚无结果时，A 的结果来源必须仍为 AUTO；control 行可以变化。
3. 对新的 KEY 事务 B（frame=302、txn.manual=1、txn.epoch=31）返回合法 QUALITY：packet_valid=1、update=1、state=3、fresh=1、display_valid=0、stale=0、身份/告警/框为零、ms=5678、age=0。此时 raw perf 仍可暂为 A。
4. 按真实 producer 时序，在结果接收沿后下一拍才让 session 来源/批准控制更新，同时让 B 自己的 perf 到达。不要在 bench 同步把所有下游寄存器预先设成正确值，从而掩盖一拍错配。
5. 已批准 B 后把 control 改回 KEY QUEUED，模拟又有新请求；B 的来源仍为 KEY。

### 必查结果

- 从 A 到 B 的每一个 sys 消费拍，结果内容、fresh/state、来源、frame、epoch 是同一份批准快照。
- 一旦 QUALITY B 被批准，就必须同时是 KEY。不能出现 B 的 state/ms/frame 配 A 的 AUTO 来源，哪怕仅一拍。
- 送给 overlay 的 QUALITY B 不能包含 A 的框、identity、warning 或有效的 A perf flags。
- 若性能记录晚到，允许设计按明确策略等待匹配记录，或先以 perf_flags=0 发布 B；当 flags 有效时，perf_frame 必须为 302，数值属于 B。不能用不匹配的 A perf 挡住 QUALITY 清框。
- B 不启动报警；若此前同 epoch 已有 UNKNOWN 报警，B 不提前取消，也不重载该定时器。
- 等到 B 真正显示后，检查状态文本是 AI QUALITY、SRC:KEY、旧框消失。不能仅检查 packet 脉冲结束后的最终 manual 值。

### 必跑变体

- AUTO→KEY QUALITY；AUTO→KEY NO FACE；KEY→AUTO QUALITY；KEY→AUTO NO FACE。
- 已有快照存在和首次结果两种初态；结果来源两端都取不同值，避免默认 manual=0 掩盖错配。
- 报警原本未启动，以及原本正倒计时两种初态。

## overlay 对齐：必须让短暂错误有机会进入真实显示

三组场景至少各有一次连接冻结的真实 overlay。不要只观察 visible 模块最后稳定值。

1. 扫描 packet/fault/mode 相对于 BCD 的 17 个 shift 相位，并补上 digit_busy=0 的新转换启动边沿。尤其让 T3 的新 raw 字段到达后，下一消费沿恰是 conversion_fields 的采样沿。
2. 对 mode 冲突，分别安排 fast mode 到达与 SOF 同拍、早一像素拍、晚一像素拍。
3. 对普通结果，安排 SOF 消费其第一个 normal mailbox payload，而不是固定等几个整帧后才检查。必要时等待真实 request_sync/ack_toggle 不等后再产生 SOF；不强制修改 mailbox 内容。
4. 从事件前持续检查到最终批准结果已显示且所有相关 req/ack 已完成；至少再过一个完整 SOF，避免只测到中途的“暂时正确”。
5. 观察每次 normal source publication、像素 displayed 采用及实际状态/SRC/框/HUD。T3 禁止任何 B+AUTO；T1/T2 禁止任何旧结果+新 epoch。像素 visible tuple 只能在 SOF 改变。
6. 可采用现有 overlay bench 的异步半周期组合 sys/pixel=(5,7)、(3,31)、(13,2)，覆盖 normal/fast 到达次序；这些是仿真参数，不改变工程时钟。

## 建议断言与通过条件

- 被批准的正常 packet 必须满足 enabled、当前 epoch 稳定、txn.epoch==mode.epoch；fault 单独走明确的无结果故障快照路径。
- approved 来源只能来自“被批准的该次 txn.manual”，不能跟随当前 queued 请求；approved 的 epoch 不能随 mode 信号自动重标。
- 未被批准的 packet/raw 更新不得覆盖现存 approved 数据、重置其结果年龄或重载报警。正常保留计时自然推进不算覆盖。
- overlay 实际输入若暴露任何结果字段，必须存在相同 epoch 的批准依据；没有依据时按 wrapper 定义清零，故障状态按明确的独立故障快照检查。
- source/geometry/state/perf 字段使用整元组比较。允许的元组由刺激中的 A、B、故障快照和显式清空构成，不能只分别检查某几个最终字段。
- 对每个场景统计 normal approve、fault approve、alarm load、transport release 四类事件。分别断言次数，不把 view-valid 或 fresh 持续高当作多次批准。
- 检查 raw 旧 packet 确实到达且 transport 确实能排空，防止上游未产生旧包导致“没有复活”的空覆盖。
- 以上仅是父任务新增测试的建议。未写测试实现、未运行测试、未修改 overlay 或 contracts，也未改写已有 PASS 证据。
