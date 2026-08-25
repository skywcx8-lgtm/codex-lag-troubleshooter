# Changelog

All notable changes to this project will be documented in this file.

The project uses Semantic Versioning-style version numbers for releases.

## [1.1.0] - 2026-08-25

### Added

- Explicit `CaptureLabel` support in the collector for baseline/after workflows.
- `Compare-CodexPerformance.ps1` for structured before/after comparison.
- `Inspect-CodexState.ps1` for read-only detection of conversation-state error strings and large JSON/JSONL state files.
- MCP candidate parent/root process analysis and distinct-root signature grouping.
- `Set-CodexMcpEnabled.ps1`, a narrowly scoped user-authorized MCP enable/disable tool with timestamped `config.toml` backup and PowerShell confirmation semantics.
- GitHub Actions smoke tests for collector, comparison, state inspection, and MCP toggle against temporary test data.
- v1.1.0 release notes and updated English/Chinese documentation.

### Changed

- Collector/report schema version updated to `1.1`.
- MCP duplication evidence now distinguishes repeated child signatures from repeated equivalent signatures across distinct candidate roots.
- Repository validation now parses all bundled PowerShell scripts and enforces the v1.1.0 safety boundary.
- Safety wording now permits only the backed-up, explicitly authorized MCP `enabled` toggle as a bundled modifying operation.
- Corrected the v1.0.0 changelog date to the public release-commit date.

### Still intentionally excluded

- Automatic process termination.
- Conversation/account-state deletion or reset.
- Cache deletion.
- Defender exclusions or disabling.
- Windows service/driver/task/registry modifications.

## [1.0.0] - 2026-08-20

### Added

- Initial public Windows-focused Codex performance troubleshooting skill.
- Read-only PowerShell collector with configurable sampling duration.
- Current CPU delta calculation instead of relying on cumulative process CPU time.
- Top system process groups by current CPU and working set.
- CPU, available-memory, disk-queue, and disk-latency collection.
- Physical disk inventory.
- Optional NVIDIA GPU/VRAM/driver collection using `nvidia-smi`.
- Windows Defender status and selected process-load collection.
- Codex `config.toml` MCP section discovery without exporting the full config.
- Heuristic MCP process-group analysis using in-memory command-line inspection.
- Optional WMI-Activity 5857/5858 event counts.
- Markdown and JSON diagnostic reports.
- Evidence-ranking references, case studies, privacy/safety rules, and GitHub project infrastructure.
