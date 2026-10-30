# L10 后续物理验收记录

当前所有项目 **NOT_RUN**。表格用于后续人工执行，离线仿真不得填为物理 PASS。

计划候选为 `L10_video_r5` / `L10_r5`，以最终新资格证据为准，不继承 r4 PASS。L10 聚焦 UX；VIDEO CAP 仍从 TX release/reset 计到接受已锁定 buffer，包含可能的模式停留和手动排队等待，不是曝光或纯采集时长。首帧 CAP、跨模式 UPD 不用于宣称模型提速或替代 L09 正式 A/B/A；AI LPF1 和协议字段不变。

| 项目 | 验收观察 | 状态 |
| --- | --- | --- |
| 实际 SRAM 加载 | VIDEO L10 + 原封存 AI L09，记录 bit 哈希；不写 Flash | NOT_RUN |
| SW1 下 0 | 自动 AI 有效，完整帧正常提交 | NOT_RUN |
| K1 帧边界 | 帧内按键只抓下一完整 RGB 帧，手动请求优先 | NOT_RUN |
| busy 重复 K1 | active 图像不变，pending 最大 1 张且保留最新请求 | NOT_RUN |
| SW1 上 1 | 无新提交、无任何 AI 显示、无 AI 蜂鸣 | NOT_RUN |
| 中途关闭 | 原事务握手、超时、重试正常结束；旧 epoch 不显示不报警 | NOT_RUN |
| 关闭再开启 | 不恢复旧结果；新 epoch 正常自动工作 | NOT_RUN |
| 新有效 UNKNOWN | SW5 接通时连续 5 秒低电平，记录逻辑/声音测量 | NOT_RUN |
| 登记 WARN | 有 WARN 标记但不触发蜂鸣 | NOT_RUN |
| 重复、坏包、LAST | 不触发、不延长已有 5 秒蜂鸣 | NOT_RUN |
| 非 UNKNOWN 到达 | 不提前终止已启动的 5 秒 | NOT_RUN |
| 关 AI / 复位 | 立即停止蜂鸣 | NOT_RUN |
| 原视频功能 | SW4、普通视频键、画质、HDMI/DDR/MIPI 正常 | NOT_RUN |
| 10 分钟运行 | 帧、超时、错误、报警与资源异常完整记录 | NOT_RUN |
| 正式 A/B/A | 同场景、同模型、同采样口径，保存原始日志和 median/P95 | NOT_RUN |

记录执行时间、操作者、两板版本、模型哈希、SW5 状态、每项观察与日志路径。任何未执行或证据不足项目继续记 NOT_RUN。正式 A/B/A 之前不发布物理速度提升结论。
