# Roadmap

## 1.0.x — Stabilize diagnostics

- Fix collector compatibility issues without changing the read-only safety boundary.
- Improve locale handling and report clarity.
- Refine MCP grouping only when new evidence reduces false positives.

## 1.1.0 — Reversible remediation and deeper Codex state diagnostics

Planned candidates, subject to testing:

- Explicit before/after baseline mode.
- Deeper account-switch / large-conversation / local-state error detection.
- Back up `~/.codex/config.toml` before any approved MCP change.
- Optional, user-authorized use of the supported `mcp_servers.<id>.enabled` configuration switch.
- Safer identification of orphan/repeated MCP process trees before offering termination.
- Cache/state remediation only with explicit scope, backup when applicable, and post-change validation.

The 1.1.0 plan must preserve the 1.0.0 rule: diagnosis and evidence come before modification.
