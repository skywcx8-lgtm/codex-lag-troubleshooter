# Codex Lag Troubleshooter 中文说明

这是一个面向 **Windows 上 OpenAI Codex 卡顿问题** 的证据驱动诊断与保守修复 Skill。

**v1.1.0** 在 1.0.0 的只读诊断基础上新增四项核心能力：

- 自动 Before / After 性能对比；
- Codex 本地会话/状态错误的只读检查；
- 更可靠的 MCP 根进程与子进程分组；
- 在用户明确授权后，先备份 `config.toml`，再只修改指定 MCP 的 `enabled` 状态。

## 核心原则

> **存在不等于因果；修改必须可逆；修复必须复测。**

例如：

- 服务存在 ≠ 服务正在运行；
- 服务正在运行 ≠ 服务就是卡顿主因；
- WMI 5857/5858 存在 ≠ 某个厂商服务就是调用源；
- `Get-Process` 的 `CPU` 是累计 CPU 时间 ≠ 当前 CPU 占用；
- `node.exe` 很多 ≠ 一定存在 MCP 重复启动；
- 大会话/大 JSONL 文件存在 ≠ 应该直接删除。

## 1.1.0 使用流程

### 1. 采集 Before

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 10 -CaptureLabel before
```

采集 CPU、可用内存、磁盘队列/延迟、GPU、Codex/ChatGPT/node/npx/Chrome/Defender/WMI 进程组、MCP 配置与候选根进程等信息。

### 2. 检查 Codex 本地状态（需要时）

如果卡顿和“切换账户、重新打开大型旧任务、unknown conversation、Conversation state not found”等现象相关：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Inspect-CodexState.ps1
```

它只统计错误模式和大型 JSON/JSONL 文件，不导出匹配原文和绝对根路径，也不会删除任何数据。

### 3. 如果证据支持 MCP 问题，可做受控测试

只有在用户明确授权“具体哪个 MCP、改成 enabled=true/false”后，才运行：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Set-CodexMcpEnabled.ps1 `
  -ServerName <server> `
  -Enabled $false
```

脚本会先创建时间戳备份，再只修改目标 MCP 的 `enabled` 状态。

### 4. 采集 After

使用和 Before 尽可能一致的负载/采样条件再次运行 collector。

### 5. 自动比较

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Compare-CodexPerformance.ps1 `
  -BeforeReport .\before\report.json `
  -AfterReport .\after\report.json
```

重点比较：

- Codex 主进程当前 CPU；
- Codex 工作集；
- MCP 候选进程数量；
- MCP 根进程数量；
- MCP 总工作集；
- 可用内存；
- 系统 CPU。

最终结论仍要结合“实际卡顿是否改善”。

## 1.1.0 不做什么

本版本仍然不会自动：

- 关闭或削弱 Defender；
- 删除 System32 文件；
- 删除 Codex 会话、项目、账户、本地状态或缓存；
- 批量结束 Codex/MCP/Chrome/WMI 进程；
- 删除服务、计划任务、驱动；
- 修改注册表。

1.1.0 唯一提供的修改类脚本，是**带备份、需要明确授权的 MCP enabled 切换**。

## MCP 判断升级

1.0.0 已经会检查 MCP 候选进程，但 1.1.0 进一步区分：

- 重复子进程；
- 候选根进程；
- 相同签名是否跨多个不同根进程出现。

因此“多个 node 子进程”不会直接被判为重复 MCP；**多个等价根实例**才是更强证据。

## 安装位置

用户级：

```text
$HOME/.agents/skills/codex-lag-troubleshooter
```

仓库级：

```text
.agents/skills/codex-lag-troubleshooter
```

## 版本定位

- **1.0.0**：采集 → 判断 → 证据排序 → 报告。
- **1.1.0**：增加 Before/After、状态诊断、MCP 根进程分析、授权后可逆 MCP 切换。

详见 [`CHANGELOG.md`](CHANGELOG.md) 与 [`docs/release-notes/v1.1.0.md`](docs/release-notes/v1.1.0.md)。

## 声明

本项目为独立社区项目，与 OpenAI 无隶属、赞助或官方背书关系。OpenAI、Codex 仅用于说明目标产品。
