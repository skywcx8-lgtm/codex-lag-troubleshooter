# Diagnostic Model

## Goal

Identify what is measurably associated with Codex lag without forcing a root cause when the evidence is incomplete.

## Evidence levels

### Strong

- The anomaly occurs during the same sample window as the lag.
- Opening/closing Codex produces a repeatable change.
- A targeted reversible intervention later produces a measurable before/after improvement.
- Process grouping shows repeatable equivalent MCP server sets rather than merely many child processes.

### Moderate

- A Codex-related process has sustained current CPU load while system-wide CPU remains low.
- Disk queue/latency or memory pressure rises during the slowdown but has not yet been reproduced multiple times.
- A background process rises at the same time as the lag.

### Weak

- A service remains installed but is stopped.
- A vendor file remains on disk after uninstall.
- An event ID exists without attribution to the suspected process.
- A process has high lifetime CPU seconds.
- An application uses several GB of memory while the system still has abundant available memory.

## Layer 1: System saturation

Ask whether a shared resource is under pressure:

- CPU average/max.
- Minimum available memory.
- Disk queue/transfer latency.
- GPU utilization/VRAM if relevant and measurable.

If none is pressured, do not conclude that hardware is insufficient.

## Layer 2: Codex application load

Measure current CPU over a short interval for:

- `ChatGPT` / app host processes;
- `codex`;
- `node` / `npx` helper processes;
- related processes discovered in the active tree/grouping.

A process can create noticeable UI contention without saturating all logical CPUs.

## Layer 3: MCP process behavior

Cross-reference MCP server names discovered in `config.toml` with active process command lines **in memory**. Do not export full command lines by default.

Look for:

- unexpectedly repeated configured server names;
- multiple equivalent root command signatures;
- very high helper-process count or working set;
- repeatability across Codex restarts.

Do not mistake a normal parent+children process tree for multiple independent MCP roots.

## Layer 4: External interference

Examples:

- Defender real-time process CPU.
- WMI provider CPU and optional recent 5857/5858 counts.
- Chrome or other heavy apps.
- vendor services only if currently running/active.

Require measured current activity before assigning high confidence.

## Classification language

Prefer:

- `SUPPORTED`
- `POSSIBLE`
- `NOT CAPTURED`
- `UNSUPPORTED BY CURRENT SAMPLE`

Avoid:

- `definitely caused by ...` unless multiple pieces of direct evidence exist;
- absolute claims from one static snapshot.

## Suggested triage heuristics

These are intentionally conservative and are not hardware specifications:

- Sustained total CPU > 85%: CPU pressure signal.
- Available RAM < 10% of total or < 2 GiB: memory-pressure signal.
- Disk transfer latency > 50 ms together with meaningful queue growth: disk-pressure signal.
- GPU > 90% during a GPU-relevant UI symptom: GPU-pressure signal.
- Codex/app CPU > 5% of total-machine capacity while nominally idle and system CPU is otherwise low: application-load anomaly worth investigating.

Always report raw values beside any heuristic flag.
