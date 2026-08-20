# Codex Lag Troubleshooter 中文说明

这是一个面向 **Windows 上 OpenAI Codex 卡顿问题** 的证据驱动诊断 Skill，重点排查：Codex/ChatGPT 进程持续占用、MCP 辅助进程异常增殖、内存压力、磁盘延迟、GPU 压力、Defender/WMI 干扰，以及“电脑资源明明没满但 Codex 一开就卡”的情况。

> **1.0.0 的边界：只读诊断优先。** 本版本不会自动关闭 Defender、删除 Codex 数据、修改 `config.toml`、结束进程、删除服务或修改注册表。

## 核心原则

**存在不等于因果。**

- 服务存在 ≠ 服务正在运行。
- 服务正在运行 ≠ 它正在造成性能问题。
- 5857/5858 事件存在 ≠ 就是某个厂商服务导致。
- `Get-Process` 的 `CPU` 是累计 CPU 时间 ≠ 当前 CPU 占用率。
- Chrome/ChatGPT 内存占用高 ≠ 内存已经成为瓶颈。
- `node.exe` 数量多 ≠ 一定异常，需要结合 MCP 配置和重复分组判断。

因此 1.0.0 的工作流是：**复现卡顿 → 同时采样 → 找到实际饱和或异常层 → 给证据排序 → 没抓到就明确说没抓到。**

## 1.0.0 能检查什么

- CPU 总占用率（默认 10 秒）。
- 可用内存。
- 磁盘队列与响应时间。
- Codex/ChatGPT、codex、node/npx、Chrome、Defender、WMI 等相关进程的当前 CPU delta、工作集、句柄数，并列出全系统当前 CPU/内存最高的进程组。
- 系统物理磁盘型号/介质类型。
- Defender 实时保护状态和 `MsMpEng.exe` 当前负载（若可读取）。
- NVIDIA 驱动、GPU 利用率、显存占用（存在 `nvidia-smi` 时）。
- `~/.codex/config.toml` 中 MCP server 名称及 enabled/disabled 状态；不会导出完整配置。
- 基于内存中已脱敏命令行的 MCP 进程候选分组和潜在重复情况。
- 可选统计最近 WMI-Activity 5857/5858 事件数量。
- 自动生成 `report.md` 和 `report.json`。

## 手动运行

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1
```

默认采样 10 秒。快速测试：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 3
```

包含 WMI 事件统计：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -IncludeWmiEvents
```

## 诊断顺序

```text
Codex 卡顿
  ↓
系统资源是否饱和？
CPU / RAM / Disk / GPU
  ↓
Codex 当前 CPU / RAM 是否异常？
  ↓
MCP 是否存在重复/过量候选进程？
  ↓
Defender / WMI / Chrome 等是否同期抢占？
  ↓
证据排序
  ↓
复测并做 Before / After 对照
```

如果采样期间 CPU、内存、磁盘、GPU 都没有接近瓶颈，且 Codex 当前 CPU 也不异常，Skill 应输出类似 **NO BOTTLENECK CAPTURED**，而不是强行归因。此时应该在真正发生卡顿时重新采样。

## 为什么 1.0.0 不做自动修复

公开发布的首版首先要可靠。以前真实排查中已经出现过这种情况：ASUS 服务残留确实存在，但服务处于停止状态、没有对应活动进程，WMI 事件调用源也不支持 ASUS 为主因。如果仅凭“残留存在”就自动删除服务或 System32 文件，风险大于收益。

另一方面，真实 Codex 排查也出现过更强的因果证据：多个旧 MCP 重复启动，辅助进程和内存占用显著膨胀；在后续可逆优化后，进程数与内存占用明显下降。这种 **操作前/操作后可以量化验证** 的证据，才适合在未来 1.1.0 进入可逆修复层。

## 1.1.0 计划边界

计划加入但 **不属于 1.0.0**：

- 更深的 Codex 本地状态/会话状态诊断。
- 账户切换后的旧会话状态异常检查。
- 在明确授权后备份并修改 MCP `enabled` 状态。
- 安全停止明确识别出的孤儿 MCP 进程。
- 缓存清理前备份与 Before/After 自动验证。

## 安全

请先阅读 [`references/PRIVACY_AND_SAFETY.md`](references/PRIVACY_AND_SAFETY.md)。诊断报告虽默认不导出完整命令行，但仍可能包含硬件型号、进程名等环境信息，公开发 Issue 前请自行检查。

## 官方参考

- OpenAI Codex Skills: https://developers.openai.com/codex/build-skills
- OpenAI Codex Config Reference: https://developers.openai.com/codex/config-reference
- OpenAI Codex MCP: https://developers.openai.com/codex/mcp
- GitHub Repository Best Practices: https://docs.github.com/en/repositories/creating-and-managing-repositories/best-practices-for-repositories

## 声明

本项目为独立社区项目，与 OpenAI 无隶属、赞助或官方背书关系。文中 OpenAI、Codex 仅用于说明目标产品。

## Skill 安装位置

用户级安装可放在 `$HOME/.agents/skills/codex-lag-troubleshooter`；单个仓库使用可放在该仓库的 `.agents/skills/codex-lag-troubleshooter`。

## 开发案例

`references/CASE_STUDIES.md` 保存了形成本 Skill 判断规则的匿名真实排查案例，包括 ASUS 残留误判、MCP 重复进程、Codex 主进程持续 CPU 和双 Chrome Profile 但资源未饱和等。案例用于机制先例，不作为通用阈值。
