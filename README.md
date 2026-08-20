# Codex Lag Troubleshooter

Evidence-driven troubleshooting for **OpenAI Codex performance problems on Windows**: lag, high CPU, high memory, excessive MCP helper processes, disk stalls, GPU pressure, Defender/WMI interference, and cases where the machine feels slow even though no hardware resource is saturated.

> **v1.0.0 scope:** diagnostics first. This release is intentionally read-only and does not disable Defender, delete Codex data, edit `config.toml`, kill processes, remove services, or modify the registry.

## Why this exists

Codex lag is easy to misdiagnose. A residual Windows service, a large Chrome working set, an Event Viewer entry, or a high cumulative CPU time can look suspicious without actually causing the slowdown.

This skill follows a stricter rule:

> **Presence is not causality. Measure the system while the slowdown is occurring, rank hypotheses by evidence, and validate changes with before/after data.**

Common mistakes this project is designed to avoid:

- `Service exists` does not mean `service is running`.
- `Service is running` does not mean `service is consuming meaningful resources`.
- `Event ID exists` does not prove the suspected application generated it.
- `Process.CPU` is cumulative CPU time, not current CPU utilization.
- High memory use does not prove memory pressure when plenty of RAM remains available.
- Many `node.exe` processes are not automatically abnormal; process grouping and MCP context matter.

## What v1.0.0 checks

The included PowerShell collector gathers:

- Total CPU utilization over a configurable sample window.
- Available physical memory.
- Physical-disk queue length and transfer latency.
- Current CPU delta, working set, and handle count for Codex-related/selected competing processes, plus top system process groups by current CPU and memory.
- Physical disk model/media information.
- Windows Defender status and current `MsMpEng.exe` load when available.
- NVIDIA driver/GPU utilization/VRAM using `nvidia-smi` when available.
- Codex `config.toml` MCP server names and enabled/disabled state without exposing config contents.
- Heuristic MCP process-group counts using redacted in-memory command-line inspection.
- Optional recent WMI-Activity 5857/5858 event counts.
- A Markdown report and machine-readable JSON snapshot.

## Installation as a Codex skill

A Codex skill is a directory containing `SKILL.md`, with optional `scripts/` and `references/` resources. Put this repository folder in a Codex skill location. For a user-wide install, use `$HOME/.agents/skills/codex-lag-troubleshooter`; for a repository-scoped install, use `.agents/skills/codex-lag-troubleshooter`. Codex can also install skills from other repositories through its skill installer workflow.

Example repository-scoped layout:

```text
my-project/
└─ .agents/
   └─ skills/
      └─ codex-lag-troubleshooter/
         ├─ SKILL.md
         ├─ agents/
│  └─ openai.yaml
├─ scripts/
         └─ references/
```

Then invoke it explicitly in Codex with the skill selector/name, or ask Codex to diagnose a performance problem that matches the skill description.

## Run the collector manually

Open PowerShell in the skill directory and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1
```

Default sampling is 10 seconds. For a shorter smoke test:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 3
```

To include recent WMI-Activity 5857/5858 counts:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -IncludeWmiEvents
```

The script writes a timestamped directory similar to:

```text
codex-performance-report-20260818-010203/
├─ report.md
└─ report.json
```

Review the report before sharing it publicly. v1.0.0 avoids exporting full process command lines by default, but diagnostic data can still reveal machine characteristics and process names.

## Diagnostic order

```text
Codex feels slow
      |
      v
1. Capture system saturation
   CPU / RAM / disk / GPU
      |
      +--> Saturated? Identify the actual saturated resource.
      |
      v
2. Measure Codex current process load
   current CPU delta / RAM / process count
      |
      v
3. Inspect MCP candidates
   configured servers / repeated process groups
      |
      v
4. Check competing/background load
   Defender / WMI / Chrome / other processes
      |
      v
5. Rank evidence
   primary suspect / secondary suspect / rejected hypotheses
      |
      v
6. Reproduce and compare before vs. after
```

## Interpreting results

The report uses conservative heuristic flags. They are **triage signals, not universal performance limits**. The most important outcome is whether the lag was captured at the same time as a measurable resource or Codex-process anomaly.

If the report says `NO BOTTLENECK CAPTURED`, do not force a diagnosis. Re-run the collector while the slowdown is actively occurring.

### Stronger evidence

Examples of evidence that deserves higher weight:

- Codex-related CPU rises when Codex opens and falls when Codex exits.
- Multiple repeated MCP process groups appear only with Codex active.
- MCP-related memory/process counts fall sharply after a later reversible configuration change.
- Disk latency/queue rises at the same moment as the UI stall.
- Defender or WMI process CPU rises at the same moment as the slowdown.

### Weaker evidence

- A stopped service remains installed.
- A signed vendor executable exists under `System32`.
- Event Viewer contains 5857/5858 records but the originating process is unrelated.
- Chrome has several GB of working set while the machine still has abundant free memory.
- A process has a large lifetime CPU-time value but negligible current CPU delta.

## Safety model

v1.0.0 is deliberately **read-only-first with respect to Codex and Windows state**. The collector only creates its own diagnostic output directory/files.

It does **not**:

- disable Windows Defender;
- delete signed system files;
- delete Codex conversations, projects, configuration, or account data;
- edit MCP configuration;
- terminate Codex/MCP processes;
- modify services, startup entries, tasks, or registry keys.

See [`references/PRIVACY_AND_SAFETY.md`](references/PRIVACY_AND_SAFETY.md) and the anonymized diagnostic precedents in [`references/CASE_STUDIES.md`](references/CASE_STUDIES.md).

## Repository structure

```text
codex-lag-troubleshooter/
├─ SKILL.md
├─ README.md
├─ README.zh-CN.md
├─ VERSION
├─ CHANGELOG.md
├─ LICENSE
├─ CONTRIBUTING.md
├─ CODE_OF_CONDUCT.md
├─ SECURITY.md
├─ SUPPORT.md
├─ RELEASE_CHECKLIST.md
├─ agents/
│  └─ openai.yaml
├─ scripts/
│  └─ Collect-CodexPerformance.ps1
├─ references/
│  ├─ CASE_STUDIES.md
│  ├─ DIAGNOSTIC_MODEL.md
│  ├─ KNOWN_PATTERNS.md
│  └─ PRIVACY_AND_SAFETY.md
├─ examples/
│  └─ sample-report.md
├─ tests/
│  └─ Validate-Repository.ps1
└─ .github/
   ├─ ISSUE_TEMPLATE/
   ├─ pull_request_template.md
   └─ workflows/validate.yml
```

## v1.0.0 vs. planned v1.1.0

**v1.0.0:** collect, classify, rank, report.

**Planned v1.1.0:** deeper Codex state analysis and optional reversible remediations only after explicit user approval, such as backed-up MCP enable/disable workflows and more targeted account/conversation-state diagnostics. Planned features are not part of the v1.0.0 compatibility promise.

## Official references

- OpenAI Codex skills: https://developers.openai.com/codex/build-skills
- OpenAI Codex configuration reference: https://developers.openai.com/codex/config-reference
- OpenAI Codex MCP documentation: https://developers.openai.com/codex/mcp
- GitHub repository best practices: https://docs.github.com/en/repositories/creating-and-managing-repositories/best-practices-for-repositories
- GitHub community profile guidance: https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/about-community-profiles-for-public-repositories

## Compatibility

- Windows 11 is the primary target for v1.0.0.
- Windows PowerShell 5.1 or PowerShell 7+ is intended.
- NVIDIA-specific GPU data is optional; the collector continues if `nvidia-smi` is unavailable.
- Some performance counters can vary by Windows locale. The collector records unavailable counters instead of treating missing data as zero.

## Disclaimer

This is an independent community project. It is not affiliated with, sponsored by, or endorsed by OpenAI. "OpenAI" and "Codex" are used only to identify the product this troubleshooting workflow targets.

## License

MIT. See [`LICENSE`](LICENSE).
