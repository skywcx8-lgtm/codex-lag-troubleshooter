# Security Policy

## Supported versions

| Version | Supported |
|---|---|
| 1.0.x | Yes |
| < 1.0.0 | No public support commitment |

## Reporting a vulnerability

Do not publish a public issue if the problem could expose secrets, private local data, command-line credentials, or enable unsafe system modification.

Prefer GitHub Private Vulnerability Reporting when enabled for the repository. If it is not enabled, contact the repository maintainer through a private channel listed on the maintainer's GitHub profile.

Include:

- affected version;
- minimal reproduction steps;
- security impact;
- whether diagnostic output exposes private data;
- proposed mitigation if known.

## Security design of v1.0.0

The collector is intended to be read-only. It does not modify Windows security settings, services, registry, Codex configuration, or user data. Full process command lines are not exported by default.
