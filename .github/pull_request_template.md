## What changed?

Describe the focused change.

## Why?

What diagnostic gap, bug, safety issue, or documentation problem does this address?

## Evidence / reproduction

Provide minimal reproduction steps and before/after observations if applicable.

## Safety and privacy

- [ ] Read-only behavior remains unchanged, or any change is clearly documented.
- [ ] No secrets/private diagnostic data are included.
- [ ] No Defender/service/registry destructive behavior was added.

## Validation

- [ ] `tests/Validate-Repository.ps1` passes.
- [ ] Collector smoke test ran successfully on Windows, or the reason it could not be run is documented.
- [ ] README/CHANGELOG updated when user-visible behavior changed.
