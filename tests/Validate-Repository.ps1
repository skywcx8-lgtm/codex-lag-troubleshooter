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
    'scripts\Collect-CodexPerformance.ps1',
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
if ($version -notmatch '^\d+\.\d+\.\d+$') {
    throw "VERSION must be semantic-version shaped (x.y.z), found: $version"
}

$skill = Get-Content -LiteralPath (Join-Path $Root 'SKILL.md') -Raw
if ($skill -notmatch '(?s)^---\s*\r?\n.*?name:\s*codex-lag-troubleshooter\s*\r?\n.*?description:\s*.+?\r?\n---') {
    throw 'SKILL.md frontmatter must contain the expected name and a non-empty description.'
}

$scriptPath = Join-Path $Root 'scripts\Collect-CodexPerformance.ps1'
$tokens = $null
$parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) {
    $parseErrors | ForEach-Object { Write-Error $_.Message }
    throw 'PowerShell syntax validation failed.'
}

$forbidden = @(
    'Set-MpPreference',
    'Remove-Item',
    'Stop-Process',
    'sc.exe delete',
    'Set-Service',
    'Disable-ScheduledTask',
    'Remove-CimInstance',
    'reg delete'
)
$scriptText = Get-Content -LiteralPath $scriptPath -Raw
foreach ($term in $forbidden) {
    if ($scriptText -match [regex]::Escape($term)) {
        throw "v1.0.0 collector contains forbidden modifying command/text: $term"
    }
}

Write-Host "Repository validation passed for v$version."
