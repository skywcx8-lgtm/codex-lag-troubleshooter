[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

$required = @(
    'SKILL.md',
    'README.md',
    'README.zh-CN.md',
    'VERSION',
    'CHANGELOG.md',
    'LICENSE',
    'CONTRIBUTING.md',
    'CODE_OF_CONDUCT.md',
    'SECURITY.md',
    'agents\openai.yaml',
    'docs\ROADMAP.md',
    'docs\release-notes\v1.1.0.md',
    'scripts\Collect-CodexPerformance.ps1',
    'scripts\Compare-CodexPerformance.ps1',
    'scripts\Inspect-CodexState.ps1',
    'scripts\Set-CodexMcpEnabled.ps1',
    'references\CASE_STUDIES.md',
    'references\DIAGNOSTIC_MODEL.md',
    'references\KNOWN_PATTERNS.md',
    'references\PRIVACY_AND_SAFETY.md'
)

foreach ($relative in $required) {
    $path = Join-Path $Root $relative
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing required file: $relative"
    }
}

$version = (Get-Content -LiteralPath (Join-Path $Root 'VERSION') -Raw).Trim()
if ($version -ne '1.1.0') {
    throw "VERSION must be 1.1.0 for this release, found: $version"
}

$skill = Get-Content -LiteralPath (Join-Path $Root 'SKILL.md') -Raw
if ($skill -notmatch '(?s)^---\s*\r?\n.*?name:\s*codex-lag-troubleshooter\s*\r?\n.*?description:\s*.+?\r?\n---') {
    throw 'SKILL.md frontmatter must contain the expected name and a non-empty description.'
}
if ($skill -notmatch 'v1\.1\.0') {
    throw 'SKILL.md must identify v1.1.0.'
}

$scriptFiles = @(
    'scripts\Collect-CodexPerformance.ps1',
    'scripts\Compare-CodexPerformance.ps1',
    'scripts\Inspect-CodexState.ps1',
    'scripts\Set-CodexMcpEnabled.ps1'
)

foreach ($relative in $scriptFiles) {
    $scriptPath = Join-Path $Root $relative
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        $parseErrors | ForEach-Object { Write-Error "$relative : $($_.Message)" }
        throw "PowerShell syntax validation failed: $relative"
    }
}

$forbidden = @(
    'Set-MpPreference',
    'Stop-Process',
    'sc.exe delete',
    'Set-Service',
    'Disable-ScheduledTask',
    'Remove-CimInstance',
    'reg delete',
    'Remove-Service'
)
foreach ($relative in $scriptFiles) {
    $text = Get-Content -LiteralPath (Join-Path $Root $relative) -Raw
    foreach ($term in $forbidden) {
        if ($text -match [regex]::Escape($term)) {
            throw "v1.1.0 script contains forbidden destructive command/text: $relative : $term"
        }
    }
}

$mcpScript = Get-Content -LiteralPath (Join-Path $Root 'scripts\Set-CodexMcpEnabled.ps1') -Raw
foreach ($requiredText in @('SupportsShouldProcess','Copy-Item','BackupPath','enabled =')) {
    if ($mcpScript -notmatch [regex]::Escape($requiredText)) {
        throw "MCP toggle safety requirement missing: $requiredText"
    }
}

Write-Host "Repository validation passed for v$version."
