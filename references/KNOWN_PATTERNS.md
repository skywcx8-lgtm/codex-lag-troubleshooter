# Known Diagnostic Patterns

These are reasoning precedents derived from real troubleshooting patterns. They are **not universal thresholds and not a substitute for live sampling**.

## Pattern A — Residual vendor service after uninstall

Observed pattern:

- A vendor update service still exists.
- Startup type may remain automatic.
- Current state is stopped.
- PID is zero/no matching active process.
- Driver/process/task checks do not show active vendor components.

Correct interpretation:

`RESIDUE_PRESENT = TRUE` does not imply `ACTIVE_PERFORMANCE_CAUSE = TRUE`.

A stopped residual service should be ranked low unless live data shows repeated starts, CPU/I/O, WMI activity, or other direct impact.

## Pattern B — WMI 5857/5858 over-attribution

Event IDs 5857/5858 can appear for many WMI clients/providers. Their presence alone does not identify the suspected application as the cause.

Check frequency, timing, and originating operation/process where available. If events primarily relate to Windows Security Center, GPU containers, Office, Photos, or other applications, do not attribute them to an unrelated vendor residue.

## Pattern C — MCP multiplication

A high-value Codex-specific pattern is multiple equivalent MCP server sets being launched repeatedly.

Possible indicators:

- several configured MCP servers appear to have multiple equivalent active instances;
- helper process count is far above expected;
- node/npx-related working set reaches a large fraction of system memory;
- after a later reversible MCP configuration change and full restart, process count and RAM fall sharply.

This is stronger evidence when the before/after relationship is repeatable.

Do not simply count every Node child as an MCP root.

## Pattern D — Lifetime CPU mistaken for current CPU

`Get-Process | Select CPU` returns CPU seconds accumulated since process start.

A process with hundreds or thousands of CPU seconds can currently be idle.

Use two snapshots separated by a known interval and compute the delta.

## Pattern E — High Chrome RAM without memory pressure

Multiple Chrome profiles can legitimately produce many processes and several GB of working set.

If the system still has abundant available memory, no paging pressure, low disk queue, and low current Chrome CPU, Chrome memory size alone does not prove that Chrome caused system lag.

## Pattern F — Codex app load without system saturation

A Codex/ChatGPT app-host process can maintain non-trivial CPU while the machine-wide CPU percentage remains low. On a many-core desktop, this may correspond to meaningful sustained work on one or more logical cores without appearing as 100% total CPU.

Classify this as a Codex application-load anomaly, not a total-system CPU bottleneck.

## Pattern G — Large/stale conversation state after account changes

This is reserved as a diagnostic precedent for future expansion. A slowdown that begins after account switching or reopening a very large historical task, especially alongside conversation-state errors, may point to local/application state rather than hardware saturation.

v1.0.0 does not delete or repair conversation state. Record the clue and defer remediation.
