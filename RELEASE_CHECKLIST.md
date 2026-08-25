# v1.1.0 GitHub Release Checklist

## Repository

- [ ] Repository is public and named `codex-lag-troubleshooter`.
- [ ] Description includes Codex, lag/performance, MCP, and Windows terms.
- [ ] Default branch is `main`.
- [ ] Security settings are enabled where available.

## Required files

- [ ] `VERSION` contains `1.1.0`.
- [ ] `SKILL.md` frontmatter is valid and describes the v1.1.0 authorization boundary.
- [ ] `README.md` and `README.zh-CN.md` document Before/After and MCP backup behavior.
- [ ] `CHANGELOG.md` includes `1.1.0`.
- [ ] `docs/release-notes/v1.1.0.md` exists.
- [ ] All four PowerShell scripts are present.

## Automated validation

GitHub Actions must pass:

```powershell
.\tests\Validate-Repository.ps1
.\scripts\Collect-CodexPerformance.ps1 -Seconds 3
.\scripts\Compare-CodexPerformance.ps1 -BeforeReport <before> -AfterReport <after>
.\scripts\Inspect-CodexState.ps1 -RootPath <temporary-test-root>
.\scripts\Set-CodexMcpEnabled.ps1 -ServerName demo -Enabled $false -ConfigPath <temporary-config> -Confirm:$false
```

The MCP toggle smoke test must use only a temporary CI fixture, never the runner's real Codex config.

## Safety review

- [ ] No Defender disabling/exclusions.
- [ ] No service/task/driver/registry deletion or disabling.
- [ ] No automatic process termination.
- [ ] No conversation/cache deletion.
- [ ] MCP modifying script creates a backup before the write.
- [ ] MCP modifying script is limited to one named server's `enabled` state.
- [ ] Documentation requires explicit user authorization before noninteractive `-Confirm:$false`.

## Release

- [ ] Commit title: `Release Codex Lag Troubleshooter v1.1.0`.
- [ ] Create tag `v1.1.0`.
- [ ] Release title: `Codex Lag Troubleshooter v1.1.0`.
- [ ] Use `docs/release-notes/v1.1.0.md` as the release body.
- [ ] Mark latest; do not mark pre-release.
