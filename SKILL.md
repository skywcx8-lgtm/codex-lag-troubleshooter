---
name: codex-lag-troubleshooter
description: Diagnose and safely remediate OpenAI Codex lag on Windows, including high CPU or memory, excessive MCP/node/npx processes, disk or GPU stalls, local conversation-state errors, and background interference. Use evidence first; only modify MCP enabled state after explicit user authorization and automatic config backup.
---

# Codex Lag Troubleshooter v1.1.0

Diagnose Codex performance problems on Windows with evidence-ranked collection, before/after comparison, read-only local-state inspection, and a narrowly scoped reversible MCP remediation path.

## Core rules

1. **Presence is not causality.** A service, process, event, file, or installed component is not guilty merely because it exists.
2. **Measure current load.** `Get-Process ... CPU` is lifetime CPU seconds, not current CPU percentage.
3. **Capture the lag window.** If the slowdown was not active during sampling, say that the bottleneck was not captured.
4. **Separate system saturation from application inefficiency.** Codex can be abnormally busy while total CPU remains low.
5. **Rank evidence.** Identify the primary suspect, secondary suspects, and rejected hypotheses.
6. **Prefer before/after proof.** A claimed fix should be followed by a comparable re-sample.
7. **Modification requires explicit authorization.** Do not change MCP configuration merely because it looks suspicious.
8. **Back up before changing.** Any authorized MCP `enabled` change must create a timestamped backup first.
9. **Do not widen scope.** v1.1.0 does not delete conversations/cache, disable Defender, alter Windows services, or mass-kill processes.

## v1.1.0 capabilities

### A. Read-only performance capture

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 10 -CaptureLabel before
```

The collector records:

- CPU, available memory, disk queue, and disk latency;
- Codex/ChatGPT, node/npx, Chrome, Defender, WMI, and top competing process groups;
- physical disks;
- NVIDIA GPU/driver/VRAM when `nvidia-smi` is available;
- configured MCP server names and enabled state;
- MCP candidate process roots, child groups, signatures, and working set;
- optional WMI 5857/5858 counts;
- `report.md` and `report.json`.

Full process command lines are not exported.

### B. Before/after comparison

Collect two comparable reports, then run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Compare-CodexPerformance.ps1 `
  -BeforeReport .\before\report.json `
  -AfterReport .\after\report.json
```

Use the comparison as evidence, not as an automatic causal proof. Workload and sampling conditions should be similar.

### C. Codex local-state inspection

When lag begins after account switching, reopening a large historical task, or when logs mention conversation-state errors, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Inspect-CodexState.ps1
```

The scan is read-only. It counts patterns such as:

- `unknown conversation`;
- `Conversation state not found`;
- conversation-not-found/load failures;
- unusually large JSON/JSONL state files.

It does not export matching lines or absolute root paths.

### D. Reversible MCP enabled-state change

Only after the user explicitly authorizes a specific MCP change, use:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Set-CodexMcpEnabled.ps1 `
  -ServerName <server> `
  -Enabled $false
```

Requirements:

- name the exact MCP server;
- explain why its measured evidence justifies a test;
- create a timestamped `config.toml` backup;
- change only that server's `enabled` value;
- restart/reproduce as appropriate;
- collect an `after` report;
- compare before vs. after;
- revert if the result is neutral or worse.

For noninteractive automation, `-Confirm:$false` may be used **only after the user has already explicitly authorized that exact change**.

## Safety boundary

v1.1.0 must not:

- disable or weaken Windows Defender;
- delete signed files from `C:\Windows\System32`;
- delete Codex conversations, projects, accounts, cache, or local state;
- delete or rewrite the whole Codex config when a targeted change is sufficient;
- stop/kill Codex, MCP, Chrome, Defender, or WMI processes automatically;
- delete/disable Windows services, scheduled tasks, drivers, startup entries, or registry keys;
- reinstall Codex or Windows as a first-line step.

The only bundled modifying operation is the narrowly scoped, backed-up MCP `enabled` toggle, and it requires explicit authorization.

## Diagnostic workflow

### 1. Establish context

Determine whether lag:

- starts only after Codex opens;
- disappears after full Codex exit;
- follows enabling MCP servers;
- follows switching accounts;
- follows reopening a large/old conversation;
- affects only Codex UI or the whole PC.

Do not block useful collection if the user cannot answer every question.

### 2. Capture `before`

Run the collector while lag is active if possible.

### 3. Classify the layer

Check in this order:

1. system CPU/RAM/disk/GPU saturation;
2. Codex main-process current CPU/RAM;
3. MCP candidate roots and repeated equivalent signatures;
4. Defender/WMI/Chrome/other competing process groups;
5. local-state indicators if account/conversation symptoms fit.

### 4. Rank the evidence

Use:

```text
Primary suspect:
Secondary suspects:
Rejected / unsupported hypotheses:
Confidence:
Next validation:
```

### 5. If no bottleneck was captured

State `NO BOTTLENECK CAPTURED` and re-sample during the real lag. Do not invent a cause.

### 6. If a reversible MCP test is justified

Ask for explicit authorization naming the server and intended enabled state. After approval, back up, change only that server, restart/reproduce if needed, capture `after`, and run the comparison script.

### 7. Judge the intervention

A stronger result combines:

- lower Codex CPU or MCP root/process count;
- lower MCP working set;
- no new system pressure;
- user-visible lag improvement.

A process-count reduction without user-visible improvement is not enough to declare the problem solved.

## Evidence interpretation notes

- Repeated child signatures alone can be normal.
- Repeated equivalent signatures across distinct candidate roots are stronger duplication evidence.
- A stopped vendor service is not an active load.
- WMI 5857/5858 requires frequency/origin context.
- High Chrome working set with abundant free RAM is not demonstrated memory pressure.
- Large local state files are a lead, not a deletion instruction.
- State-error strings support a local-state hypothesis but do not prove sole causality.

## References

- [`references/CASE_STUDIES.md`](references/CASE_STUDIES.md)
- [`references/DIAGNOSTIC_MODEL.md`](references/DIAGNOSTIC_MODEL.md)
- [`references/KNOWN_PATTERNS.md`](references/KNOWN_PATTERNS.md)
- [`references/PRIVACY_AND_SAFETY.md`](references/PRIVACY_AND_SAFETY.md)
- [`docs/release-notes/v1.1.0.md`](docs/release-notes/v1.1.0.md)
