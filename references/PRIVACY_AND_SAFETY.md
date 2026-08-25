# Privacy and Safety

## v1.1.0 safety model

Most bundled operations remain read-only. v1.1.0 adds one narrowly scoped modifying operation: changing a single named MCP server's `enabled` value **after explicit user authorization**.

That operation must:

- target one exact MCP server;
- create a timestamped backup of `config.toml` first;
- change only the target section's `enabled` value;
- preserve the server definition;
- be followed by a comparable after-sample;
- be reverted if the result is neutral or worse.

## Still prohibited by the bundled workflow

The project does not intentionally:

- stop or kill Codex/MCP/Chrome/Defender/WMI processes automatically;
- alter Windows services or scheduled tasks;
- edit the registry;
- disable or weaken Defender;
- delete signed system/vendor files;
- delete files, caches, conversations, projects, accounts, or local state;
- create Defender exclusions.

## Diagnostic data

Performance reports can include:

- computer/OS characteristics;
- disk/GPU models;
- process names, IDs, memory, handles, and current CPU estimates;
- MCP server names from Codex configuration;
- MCP candidate root/process counts;
- WMI event counts when requested.

The collector does not export full process command lines. It may inspect command lines in memory to classify MCP candidates.

The local-state inspector does not export matching log lines or absolute root paths. It reports pattern counts, relative file paths, file sizes, and timestamps.

## Redaction

Before opening a public issue, review generated reports and remove anything you consider private.

Never publish:

- API keys/tokens;
- authentication cookies;
- private repository contents;
- personal email addresses;
- credentials embedded in command arguments;
- confidential project names/paths if they appear in manually added logs.

## Why the project remains conservative

Troubleshooting often begins with weak clues. A stopped residual service, enabled antivirus feature, large state file, or many child processes may be unrelated to the actual lag.

v1.1.0 therefore permits only a tightly bounded, backed-up MCP enabled-state test. Destructive cleanup remains out of scope.
