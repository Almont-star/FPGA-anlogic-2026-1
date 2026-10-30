# L09 实板验收（尚未执行）

L08 的单条定位观察、旧实拍成功或离线回归均不能填作 L09 通过记录。

| 项目 | 状态 |
|---|---|
| L09 实际 SRAM 下载及文件哈希记录 | NOT_RUN |
| 已登记身份 1/2/3、陌生人、无人、质量不足分场景 A/B/A | NOT_RUN |
| 每轮预热 5 个不同事务、至少 30 个有效样本 | NOT_RUN |
| AI 分段/总时间与视频 FID、CAP/TX/WAIT/UPD 关联 | NOT_RUN |
| 换人、离开、2 秒新鲜/10 秒清除、LAST、原报警 | NOT_RUN |
| 原视频模式、按键和独立复位 | NOT_RUN |
| 掉电后重新确认运行配置与模型加载 | NOT_RUN |
| 至少 10 分钟持续运行 | NOT_RUN |
| 实板速度资格与最终放行 | NOT_RUN |
| 模型 Flash 写入 | NOT_PERFORMED / NOT_REQUIRED |
| 配置 Flash 持久化 | NOT_PERFORMED / OUT_OF_SCOPE |

每次登记包含本地时间、操作者、板卡、模型和 bit SHA-256、环境/靶图、原始 JSONL/CSV/录像、异常/重试、下载器完成日志。出现模型/推理/通信异常或复位，本轮标记无效并保留原始记录，排查后重采。
