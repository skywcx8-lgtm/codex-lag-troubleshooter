# Codex Lag Troubleshooter

Evidence-driven troubleshooting for **OpenAI Codex lag on Windows**: high CPU, high memory, excessive MCP helper processes, application-state errors, disk/GPU stalls, Defender/WMI interference, and the common case where Codex feels slow even though the PC is not saturated.

> **v1.1.0 adds measured before/after comparison, read-only Codex local-state diagnostics, stronger MCP root grouping, and one narrowly scoped reversible remediation: changing an MCP server's `enabled` state only after explicit authorization and automatic config backup.**

## Why this project is different

Codex lag is easy to misdiagnose. This project follows a stricter rule:

> **Presence is not causality. Measure the lag, rank hypotheses by evidence, change as little as possible, then prove the result with a comparable after-sample.**

Examples:

- a service exists ≠ it is running;
- a service is running ≠ it is causing the lag;
- WMI 5857/5858 exists ≠ the suspected vendor generated it;
- `Get-Process ... CPU` is lifetime CPU seconds ≠ current CPU%;
- high working set ≠ memory pressure when plenty of RAM remains free;
- many `node.exe` children ≠ duplicated MCP roots.

## v1.1.0 highlights

### 1. Performance collector

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 10 -CaptureLabel before
```

Collects CPU/RAM/disk/GPU, selected and top process groups, Defender, WMI (optional), disk inventory, MCP configuration status, and MCP candidate roots. Outputs `report.md` + `report.json`.

### 2. Before/after comparison

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Compare-CodexPerformance.ps1 `
  -BeforeReport .\before\report.json `
  -AfterReport .\after\report.json
```

Compares Codex CPU/RAM, MCP candidate processes/roots/working set, system CPU, and available memory. Outputs `comparison.md` + `comparison.json`.

### 3. Codex local-state inspection

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Inspect-CodexState.ps1
```

Read-only scan for signals such as `unknown conversation`, `Conversation state not found`, failed conversation loads, and large JSON/JSONL state files. Matching lines and absolute root paths are not exported.

### 4. Authorized reversible MCP toggle

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Set-CodexMcpEnabled.ps1 `
  -ServerName <server> `
  -Enabled $false
```

This script:

- requires a specific MCP server name;
- uses PowerShell confirmation semantics;
- creates a timestamped `config.toml` backup first;
- changes only the target section's `enabled` value;
- does not delete the MCP server definition.

Use it only after the user explicitly approves the exact change, and always validate with an after-sample.

## Diagnostic flow

```text
Codex lag
   |
   v
Capture BEFORE while lag is active
   |
   +--> CPU/RAM/disk/GPU saturated? --> diagnose actual saturated layer
   |
   v
Codex main process abnormal?
   |
   v
MCP repeated equivalent roots / high MCP working set?
   |
   v
Account switch / large conversation / local state errors?
   |
   v
Rank evidence
   |
   v
Optional authorized reversible MCP test
   |
   v
Capture AFTER --> compare --> keep or revert
```

## Safety model

v1.1.0 remains conservative. It does **not**:

- disable Windows Defender;
- delete signed System32 files;
- delete Codex conversations, projects, cache, accounts, or local state;
- automatically terminate Codex/MCP processes;
- delete or disable Windows services/tasks/drivers;
- modify the registry.

The only bundled state-changing script is the backed-up MCP `enabled` toggle.

## Install as a Codex skill

User-wide:

```text
$HOME/.agents/skills/codex-lag-troubleshooter
```

Repository-scoped:

```text
.agents/skills/codex-lag-troubleshooter
```

Expected structure:

```text
codex-lag-troubleshooter/
├─ SKILL.md
├─ agents/
│  └─ openai.yaml
├─ scripts/
│  ├─ Collect-CodexPerformance.ps1
│  ├─ Compare-CodexPerformance.ps1
│  ├─ Inspect-CodexState.ps1
│  └─ Set-CodexMcpEnabled.ps1
├─ references/
├─ docs/
└─ tests/
```

## Interpreting results

The generated flags and comparison classification are **triage heuristics**, not universal hardware limits. A convincing fix should improve both measured behavior and the actual user-visible lag.

If a sample does not capture the slowdown, the correct conclusion is `NO BOTTLENECK CAPTURED`, not a guess.

## Compatibility

- Windows 11 is the primary target.
- Windows PowerShell 5.1 or PowerShell 7+.
- NVIDIA GPU data is optional.
- Performance counter names can vary by Windows locale; fallback collection is used where possible.

## Version history

- **1.0.0:** read-only collect → classify → rank → report.
- **1.1.0:** before/after comparison, local-state diagnostics, stronger MCP root grouping, backed-up authorized MCP enable/disable.

See [`CHANGELOG.md`](CHANGELOG.md) and [`docs/release-notes/v1.1.0.md`](docs/release-notes/v1.1.0.md).

## Official references

- OpenAI Codex skills: https://developers.openai.com/codex/build-skills
- OpenAI Codex configuration reference: https://developers.openai.com/codex/config-reference
- OpenAI Codex MCP documentation: https://developers.openai.com/codex/mcp
- GitHub repository best practices: https://docs.github.com/en/repositories/creating-and-managing-repositories/best-practices-for-repositories

## Disclaimer

This is an independent community project. It is not affiliated with, sponsored by, or endorsed by OpenAI. "OpenAI" and "Codex" are used only to identify the product this troubleshooting workflow targets.

## License

MIT. See [`LICENSE`](LICENSE).
