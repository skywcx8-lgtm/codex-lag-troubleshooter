---
name: codex-lag-troubleshooter
description: Diagnose OpenAI Codex lag, slow UI, high CPU or memory, excessive MCP/node/npx processes, disk or GPU stalls, and Windows background interference. Use on Windows when Codex feels slow or makes the PC stutter. Prefer read-only evidence collection; do not modify Codex, MCP, Defender, services, registry, or user data in v1.0.0.
---

# Codex Lag Troubleshooter v1.0.0

Diagnose Codex performance problems on Windows using an evidence-driven, read-only-first workflow.

## Scope

Use this skill when the user reports any of the following:

- Codex is slow, laggy, freezing, or makes Windows stutter.
- `ChatGPT.exe`, `codex.exe`, `node.exe`, or `npx` appears to consume unusual resources.
- Codex becomes slow when multiple MCP servers are enabled.
- The user suspects Defender, WMI, Chrome, GPU, SSD, vendor utilities, or background services.
- The machine has strong hardware but still becomes sluggish after Codex starts.

This v1.0.0 skill targets Windows diagnostics. Do not pretend it is a macOS/Linux remediation skill.

## Non-negotiable reasoning rules

1. **Presence is not causality.** A service, process, event, file, or installed component being present is not enough to blame it.
2. **Measure current load.** `Get-Process ... CPU` is lifetime CPU seconds, not current CPU percent. Use a delta over a known interval.
3. **Capture the lag window.** If the slowdown is not occurring during sampling, state that the bottleneck was not captured.
4. **Separate saturation from inefficiency.** A Codex process can be abnormally busy even while total system CPU is far below 100%.
5. **Rank evidence.** Report primary suspect, secondary suspects, and rejected/unsupported hypotheses.
6. **Prefer before/after evidence.** Any future optimization claim must be validated with a comparable re-sample.
7. **Do not over-interpret heuristics.** Thresholds are triage signals, not universal hardware limits.

## Safety boundary for v1.0.0

Default to read-only diagnostics.

Do not:

- disable or weaken Windows Defender;
- delete signed files from `C:\Windows\System32`;
- delete Codex conversations, projects, accounts, cache, or config;
- edit `~/.codex/config.toml`;
- stop/kill MCP, Codex, Chrome, Defender, or WMI processes;
- delete/disable services, scheduled tasks, drivers, startup entries, or registry keys;
- reinstall Codex or Windows as a first-line step.

If a user explicitly asks for a fix, v1.0.0 may **recommend** a reversible next action, but must not execute modification steps as part of this skill. Explain that reversible remediation is intentionally deferred to a later workflow/version.

## Preferred workflow

### 1. Reproduce before diagnosing

Ask the user to reproduce the slowdown if it is not currently happening. If Codex is already slow, continue immediately; do not delay collection unnecessarily.

Record useful context if available:

- Does lag begin only after Codex opens?
- Does it disappear after Codex fully exits?
- Did it begin after enabling MCP servers, switching accounts, or reopening a large task?
- Is the symptom UI stutter, typing latency, task execution slowness, or whole-system lag?

Do not require these answers if the collector can already gather useful evidence.

### 2. Run the bundled read-only collector

From the skill directory, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 10
```

If PowerShell 7 is available, `pwsh` is also acceptable.

If WMI activity is specifically suspected, use:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 10 -IncludeWmiEvents
```

Do not add `-IncludeCommandLines` because v1.0.0 intentionally does not export full command lines.

### 3. Read `report.md` first

Use the generated Markdown report as the compact evidence summary. Use `report.json` only when exact structured values are needed.

### 4. Decide whether system saturation was captured

Evaluate:

- total CPU average/max;
- available memory minimum;
- disk queue and disk transfer latency;
- GPU utilization/VRAM when available.

If no resource is near pressure and the system still felt laggy, do not say "hardware is insufficient". Continue to Codex-specific load.

### 5. Evaluate Codex-specific load

Inspect:

- current CPU delta for `ChatGPT`, `codex`, `node`, `npx` and related processes;
- total working set;
- process count;
- which process groups rise above the rest.

A sustained Codex main-process CPU load while otherwise idle can be relevant even when total CPU is low. Describe it as an application-load anomaly, not system CPU saturation.

### 6. Evaluate MCP evidence

Use both sources:

- MCP server names/status discovered from `~/.codex/config.toml`;
- MCP candidate process groups inferred from active process command lines in memory.

Important:

- Process grouping is heuristic.
- Child processes can make one MCP server appear several times.
- Only call duplication high-confidence if evidence shows repeated equivalent roots/sets or a clear before/after relationship.
- Never expose secrets or full command lines in the final report.

### 7. Evaluate competing/background processes

Check Defender/WMI/Chrome only against measured current load.

Examples:

- Defender enabled + `MsMpEng` idle => Defender is not supported as the active cause.
- Vendor update service installed + stopped + no matching active process => residual installation is not evidence of current performance impact.
- WMI 5857/5858 exists => inspect frequency/origin before attributing causality.
- Chrome working set is large but available RAM remains high => memory capacity is not demonstrated as the bottleneck.

### 8. Produce an evidence-ranked conclusion

Use this structure:

```text
CODEX PERFORMANCE DIAGNOSIS

Capture quality:
- Lag reproduced during sample: YES / NO / UNKNOWN

System saturation:
- CPU: ...
- RAM: ...
- Disk: ...
- GPU: ...
- Conclusion: ...

Codex-specific load:
- Process count: ...
- Current CPU: ...
- Working set: ...
- Conclusion: ...

MCP:
- Configured/enabled servers: ...
- Candidate groups: ...
- Duplication evidence: NONE / POSSIBLE / STRONG

External/background:
- Defender: ...
- WMI: ...
- Chrome/other: ...

Primary suspect:
...

Secondary suspects:
...

Rejected / unsupported hypotheses:
...

Next read-only validation:
...

Recommended reversible action for a later authorized remediation step:
...
```

### 9. If no bottleneck was captured

Say so explicitly. Recommend re-running the exact collector while the lag is active. Do not fill the gap with speculation.

## Historical patterns to use as reasoning precedents

Read [`references/KNOWN_PATTERNS.md`](references/KNOWN_PATTERNS.md) when a case resembles:

- vendor-service residue after uninstall;
- WMI 5857/5858 suspicion;
- MCP process multiplication;
- high lifetime CPU time mistaken for current CPU;
- high Chrome memory with abundant free RAM;
- Codex main-process load without system saturation.

Treat these as **diagnostic precedents, not parameter donors or universal thresholds**.

## References

- [`references/CASE_STUDIES.md`](references/CASE_STUDIES.md)
- [`references/DIAGNOSTIC_MODEL.md`](references/DIAGNOSTIC_MODEL.md)
- [`references/KNOWN_PATTERNS.md`](references/KNOWN_PATTERNS.md)
- [`references/PRIVACY_AND_SAFETY.md`](references/PRIVACY_AND_SAFETY.md)
