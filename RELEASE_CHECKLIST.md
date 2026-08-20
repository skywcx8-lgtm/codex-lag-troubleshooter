# v1.0.0 GitHub Release Checklist

## Repository settings

- [ ] Repository name is `codex-lag-troubleshooter` (recommended).
- [ ] Short description includes: `Codex`, `performance`, `MCP`, `Windows`, `troubleshooting`.
- [ ] Topics include: `openai-codex`, `codex`, `codex-cli`, `mcp`, `model-context-protocol`, `windows`, `powershell`, `performance`, `troubleshooting`, `high-cpu`, `high-memory`, `electron`.
- [ ] Default branch is `main`.
- [ ] Secret scanning is enabled if available.
- [ ] Push protection is enabled if available.
- [ ] Private vulnerability reporting is enabled if available.
- [ ] Branch protection/ruleset for `main` is configured if desired.

## File validation

- [ ] `VERSION` contains `1.0.0`.
- [ ] `SKILL.md` has valid `name` and `description` frontmatter.
- [ ] `agents/openai.yaml` parses and matches the v1.0.0 scope.
- [ ] `README.md` installation and safety sections are current.
- [ ] `README.zh-CN.md` matches v1.0 scope.
- [ ] `CHANGELOG.md` includes `1.0.0`.
- [ ] `LICENSE`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, and `SECURITY.md` are present.
- [ ] Issue forms and PR template render correctly on GitHub.

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\Validate-Repository.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\Collect-CodexPerformance.ps1 -Seconds 3
```

## Release commit and tag

Recommended commands after reviewing all files:

```bash
git add .
git commit -m "release: v1.0.0"
git tag -a v1.0.0 -m "Codex Lag Troubleshooter v1.0.0"
git push origin main
git push origin v1.0.0
```

## GitHub Release

- [ ] Create a release from tag `v1.0.0`.
- [ ] Release title: `Codex Lag Troubleshooter v1.0.0`.
- [ ] Use `docs/release-notes/v1.0.0.md` as the release body.
- [ ] Mark as the latest release.
- [ ] Do not mark as pre-release.
- [ ] Verify GitHub-generated source ZIP/tarball.
- [ ] Optionally attach the prepared release ZIP and SHA-256 file.

## Post-release smoke check

- [ ] Clone the public repository into a clean folder.
- [ ] Run `tests/Validate-Repository.ps1`.
- [ ] Install/copy the skill into a Codex skill location.
- [ ] Confirm Codex recognizes `codex-lag-troubleshooter`.
- [ ] Run a 3-second collector smoke test.
- [ ] Open one test issue to verify the issue form, then close/delete if appropriate.
