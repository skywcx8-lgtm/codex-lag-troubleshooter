# Roadmap

## 1.0.x — Stabilize diagnostics

Delivered the read-only evidence collection baseline.

## 1.1.0 — Reversible remediation and deeper Codex state diagnostics

Delivered:

- explicit before/after baseline comparison;
- deeper account-switch / large-conversation / local-state error detection;
- automatic backup before any approved MCP configuration change;
- optional, user-authorized `mcp_servers.<id>.enabled` changes;
- stronger distinction between MCP child multiplication and distinct equivalent roots;
- post-change validation workflow.

## 1.1.x — Harden and stabilize

- Improve Windows locale compatibility.
- Add more test fixtures for TOML section shapes and PowerShell 5.1.
- Refine state-file discovery using new verified Codex storage patterns when available.
- Reduce false positives in MCP root-signature grouping.

## 1.2.0 — Candidate future work

Subject to evidence and safety review:

- guided restore from a generated MCP config backup;
- richer report bundling/redaction;
- optional diagnostic capture around Codex restart;
- safer cache/state *recommendations* without automatic deletion;
- additional Windows scheduling/process-tree telemetry.

Automatic destructive cleanup remains out of scope unless a later design can provide clear rollback and strong evidence.
