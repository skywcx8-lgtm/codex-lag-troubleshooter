# Contributing

Thank you for helping improve Codex Lag Troubleshooter.

## Principles

Contributions should preserve the project's core diagnostic behavior:

1. Read-only first.
2. Presence is not causality.
3. Measure current load, not only cumulative counters.
4. Do not claim a root cause unless captured evidence supports it.
5. Prefer small, reversible, testable changes.
6. Never collect secrets unnecessarily.

## Development setup

No third-party PowerShell module is required for v1.0.0.

On Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\Validate-Repository.ps1
```

Then run a short collector smoke test:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 3
```

Inspect both generated `report.md` and `report.json`.

## Pull requests

Keep pull requests focused. Include:

- the problem being addressed;
- evidence/reproduction steps;
- before/after behavior when applicable;
- privacy or safety impact;
- test commands executed.

Do not include real API keys, tokens, private repository paths, user emails, or unredacted diagnostic command lines in tests/issues.

## Version scope

Bug fixes that preserve v1.0 behavior belong in `1.0.x`.

New backwards-compatible diagnostic capabilities can target a future minor release such as `1.1.0`.

Breaking workflow or report-schema changes require explicit review before a major release.
