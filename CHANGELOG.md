# Changelog

All notable changes to this project will be documented in this file.

The project uses Semantic Versioning-style version numbers for releases.

## [1.0.0] - 2026-08-18

### Added

- Initial public Windows-focused Codex performance troubleshooting skill.
- Read-only PowerShell collector with configurable sampling duration.
- Current CPU delta calculation instead of relying on cumulative process CPU time.
- Top system process groups by current CPU and working set to expose unexpected background competitors.
- CPU, available-memory, disk-queue, and disk-latency collection.
- Physical disk inventory.
- Optional NVIDIA GPU/VRAM/driver collection using `nvidia-smi`.
- Windows Defender status and selected process-load collection.
- Codex `config.toml` MCP section discovery without exporting the full config.
- Heuristic MCP process-group analysis using in-memory command-line inspection.
- Optional WMI-Activity 5857/5858 event counts.
- Markdown and JSON diagnostic reports.
- Evidence-ranking diagnostic model, anonymized development case studies, and known-pattern reference guide.
- Privacy/safety rules that prohibit destructive remediation in v1.0.0.
- Optional `agents/openai.yaml` UI metadata for Codex skill discovery.
- GitHub issue templates, pull-request template, repository validation workflow, security policy, contribution guide, code of conduct, roadmap, and release checklist.

### Intentionally not included

- Automatic MCP enable/disable changes.
- Process termination.
- Cache deletion.
- Conversation/account-state deletion or reset.
- Windows service/driver/registry modifications.
- Defender exclusions or disabling.

These are intentionally deferred beyond v1.0.0 so the first public release remains diagnosable, reviewable, and safe by default.
