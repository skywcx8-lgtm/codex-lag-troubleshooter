# Development Case Studies

These anonymized observations motivated the v1.0.0 diagnostic rules. They are **not benchmarks, universal limits, or promises that another machine will behave the same way**.

## Case 1 — Vendor residue looked suspicious but was not the active cause

Initial clue:

- `AsusUpdateCheck` still existed after ASUS software removal.
- Startup mode was `Auto`.
- The executable remained under `C:\Windows\System32`.

Deeper evidence:

- Service state was `Stopped`.
- PID was `0`.
- No active ASUS process or scheduled task was found.
- `driverquery` did not show an ASUS driver in the checked result.
- WMI 5858 activity observed during the investigation was associated mainly with other Windows/application components, not `AsusUpdateCheck`.

Lesson:

**Residual installation state is not enough to establish performance causality.** A stopped service should not be deleted merely because it exists.

## Case 2 — Repeated MCP sets produced a measurable Codex-side load

Observed before optimization:

- Seven older MCP services appeared in approximately three repeated sets.
- Roughly 100 helper processes accumulated.
- MCP-related memory was approximately 3.4 GiB.

After a later reversible configuration change that disabled unused MCP servers and a clean restart:

- Helper-process count fell to approximately 7.
- MCP-related memory fell to approximately 294 MiB.
- A follow-up system sample showed low CPU, low disk queue, and ample available memory.

Lesson:

This is much stronger evidence than a static process list because the suspected mechanism changed and the measured load changed in the expected direction.

v1.0.0 therefore detects MCP process volume and repeated signatures, but it does **not** automatically edit MCP configuration.

## Case 3 — Codex main-process load without whole-system saturation

In another investigation after an account change:

- The Codex/ChatGPT Electron main process sustained about 6.9% of total machine CPU.
- Its working set was roughly 0.7–1.1 GiB.
- Minimizing the window did not remove the CPU load.
- Defender, WMI, disk queue, hardware interrupts, and GPU were low at the same time.

A very large historical task was also present:

- approximately 8.77 MiB;
- 1775 records;
- logs included messages similar to `unknown conversation` and `Conversation state not found`.

Lesson:

A many-core system can feel application-level lag even when total CPU is nowhere near 100%. Account/conversation-state clues may matter, but v1.0.0 records them as diagnostic context rather than deleting or repairing local state.

## Case 4 — Two Chrome profiles used substantial RAM without creating a captured bottleneck

A 10-second sample with two Chrome profiles showed approximately:

- 22 Chrome processes;
- 3.41 GiB total Chrome working set;
- total system CPU around 8.3–16.3%;
- available memory around 17.7–18.0 GiB;
- disk queue approximately 0;
- disk response roughly 0.08–2.11 ms;
- NVIDIA GPU utilization around 3%.

Lesson:

Several GiB of Chrome working set did not prove a memory bottleneck because the machine still had abundant available RAM and no disk or CPU saturation was captured.

## Cross-case rule

The strongest recurring pattern is:

> **Broadly inspect possible causes, but narrowly accept a cause only when current measurements and before/after behavior support it.**
