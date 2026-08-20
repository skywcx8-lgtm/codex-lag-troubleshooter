# Privacy and Safety

## Read-only promise for v1.0.0

The bundled collector is intended to inspect Codex/Windows state, not change it. It does create the requested `report.md`/`report.json` output files in a new or user-specified report directory.

It does not intentionally:

- modify `config.toml`;
- stop or kill processes;
- alter Windows services or scheduled tasks;
- edit the registry;
- disable Defender;
- delete files, caches, conversations, or projects;
- create Defender exclusions.

## Diagnostic data

`report.json` and `report.md` can include:

- computer/OS characteristics;
- disk/GPU models;
- process names, IDs, memory, handles, and current CPU estimates;
- MCP server names from Codex configuration;
- WMI event counts when requested.

The script does not export full process command lines by default. It may inspect command lines in memory to classify MCP candidates.

## Redaction

Before opening a public issue, review the report and remove anything you consider private.

Never publish:

- API keys/tokens;
- authentication cookies;
- private repository contents;
- personal email addresses;
- credentials embedded in command arguments;
- confidential project names/paths if they appear in manually added logs.

## Why no automatic Defender/service deletion

Troubleshooting often begins with weak clues. A stopped residual service or enabled antivirus feature may be unrelated to the actual lag. Destructive changes can create security and stability problems while failing to fix the performance issue.

v1.0.0 therefore separates **diagnosis** from **remediation**.
