# Example: Codex Performance Diagnostic Report

> Synthetic example for documentation. Values are illustrative.

## Summary

- Capture duration: 10 s
- System saturation: **NO**
- Codex application-load anomaly: **YES**
- MCP duplication evidence: **POSSIBLE**
- Defender active-load evidence: **NO**
- Disk bottleneck evidence: **NO**
- GPU bottleneck evidence: **NO**

## System sample

| Metric | Average | Maximum / Minimum | Interpretation |
|---|---:|---:|---|
| CPU % | 14.2 | 21.0 max | Not saturated |
| Available memory | 16.8 GiB | 16.4 GiB min | No memory pressure |
| Disk queue | 0.02 | 0.10 max | Low |
| Disk latency | 1.4 ms | 4.1 ms max | Low |
| GPU utilization | 4% | 7% max | Low |

## Codex-related processes

| Process | Count | Current CPU % (machine) | Working set |
|---|---:|---:|---:|
| ChatGPT | 6 | 6.4% | 1.2 GiB |
| node | 24 | 2.1% | 1.6 GiB |
| codex | 2 | 0.7% | 310 MiB |

## MCP

- Configured servers: 8
- Enabled servers: 7
- MCP candidate groups: 12
- Repeated configured-server matches: 3 groups
- Duplication assessment: **POSSIBLE**

The collector does not claim these are 12 independent MCP roots; child processes can inflate counts. A restart/before-after test is required for stronger attribution.

## External/background

- Defender real-time protection: enabled
- `MsMpEng` current CPU: 0.1%
- WMI provider current CPU: 0.0%
- Chrome working set: 3.2 GiB
- Available system memory remains > 16 GiB

## Evidence-ranked conclusion

**Primary suspect:** Codex application/MCP load. Codex-related CPU increased during the sampled lag while total system CPU remained far below saturation.

**Secondary:** Possible repeated MCP groups; requires a controlled restart/before-after comparison.

**Unsupported in this sample:** SSD, GPU, Defender, memory capacity.

**Next read-only validation:** fully exit Codex, capture a baseline, reopen Codex with the same project, then repeat the same 10-second collector while the lag is visible.
