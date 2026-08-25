[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$BeforeReport,
  [Parameter(Mandatory=$true)][string]$AfterReport,
  [string]$OutputDirectory
)
$ErrorActionPreference='Stop'

function Read-Report([string]$Path) {
  if(-not (Test-Path -LiteralPath $Path)){throw "Report not found: $Path"}
  Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}
function Num($Value) {
  if($null -eq $Value){return $null}
  try { return [double]$Value } catch { return $null }
}
function Delta($Before,$After) {
  $b=Num $Before; $a=Num $After
  if($null -eq $b -or $null -eq $a){return $null}
  [math]::Round($a-$b,3)
}
function Sum-Group($Report,[string]$Pattern,[string]$Property) {
  $rows=@($Report.Processes.SelectedGroups | Where-Object {$_.Name -match $Pattern})
  if(-not $rows){return 0}
  [math]::Round(($rows | Measure-Object -Property $Property -Sum).Sum,3)
}
function Metric($BeforeValue,$AfterValue) {
  [pscustomobject]@{
    Before=$BeforeValue
    After=$AfterValue
    Delta=(Delta $BeforeValue $AfterValue)
  }
}

$before=Read-Report $BeforeReport
$after=Read-Report $AfterReport

$metrics=[ordered]@{
  CodexCpuPct=Metric (Sum-Group $before '^(ChatGPT|codex)$' 'CurrentCpuMachinePct') (Sum-Group $after '^(ChatGPT|codex)$' 'CurrentCpuMachinePct')
  CodexWorkingSetMB=Metric (Sum-Group $before '^(ChatGPT|codex)$' 'WorkingSetMB') (Sum-Group $after '^(ChatGPT|codex)$' 'WorkingSetMB')
  McpCandidateProcesses=Metric (Num $before.MCP.CandidateProcessCount) (Num $after.MCP.CandidateProcessCount)
  McpCandidateRoots=Metric (Num $before.MCP.CandidateRootCount) (Num $after.MCP.CandidateRootCount)
  McpWorkingSetMB=Metric (Num $before.MCP.CandidateWorkingSetMB) (Num $after.MCP.CandidateWorkingSetMB)
  AvailableMemoryMinMB=Metric (Num $before.System.AvailableMemoryMB.Minimum) (Num $after.System.AvailableMemoryMB.Minimum)
  SystemCpuAveragePct=Metric (Num $before.System.CpuPct.Average) (Num $after.System.CpuPct.Average)
}

$improvements=0; $regressions=0
if($null-ne$metrics.CodexCpuPct.Delta){
  if($metrics.CodexCpuPct.Delta -le -1){$improvements++}
  elseif($metrics.CodexCpuPct.Delta -ge 1){$regressions++}
}
if($null-ne$metrics.McpCandidateProcesses.Delta){
  if($metrics.McpCandidateProcesses.Delta -lt 0){$improvements++}
  elseif($metrics.McpCandidateProcesses.Delta -gt 0){$regressions++}
}
if($null-ne$metrics.McpCandidateRoots.Delta){
  if($metrics.McpCandidateRoots.Delta -lt 0){$improvements++}
  elseif($metrics.McpCandidateRoots.Delta -gt 0){$regressions++}
}
if($null-ne$metrics.McpWorkingSetMB.Delta){
  if($metrics.McpWorkingSetMB.Delta -le -100){$improvements++}
  elseif($metrics.McpWorkingSetMB.Delta -ge 100){$regressions++}
}
if($null-ne$metrics.AvailableMemoryMinMB.Delta){
  if($metrics.AvailableMemoryMinMB.Delta -ge 256){$improvements++}
  elseif($metrics.AvailableMemoryMinMB.Delta -le -256){$regressions++}
}

$class=if($improvements-ge2 -and $regressions-eq0){'IMPROVED'}
elseif($regressions-ge2 -and $improvements-eq0){'REGRESSED'}
elseif($improvements-eq0 -and $regressions-eq0){'NO_CLEAR_CHANGE'}
else{'MIXED'}

if(!$OutputDirectory){$OutputDirectory=Join-Path (Split-Path -Parent $AfterReport) 'comparison'}
New-Item -ItemType Directory -Force -Path $OutputDirectory|Out-Null

$out=[ordered]@{
  SchemaVersion='1.1'
  SkillVersion='1.1.0'
  GeneratedAt=(Get-Date).ToString('o')
  BeforeLabel=$before.CaptureLabel
  AfterLabel=$after.CaptureLabel
  Classification=$class
  ImprovementSignals=$improvements
  RegressionSignals=$regressions
  Metrics=$metrics
  Note='Comparison signals are directional heuristics. Use comparable workload and sampling conditions.'
}
$out|ConvertTo-Json -Depth 6|Set-Content (Join-Path $OutputDirectory 'comparison.json') -Encoding UTF8

$md=@(
  '# Codex Performance Before/After Comparison',
  '',
  "- Before: $($out.BeforeLabel)",
  "- After: $($out.AfterLabel)",
  "- Classification: **$class**",
  "- Improvement signals: $improvements",
  "- Regression signals: $regressions",
  '',
  '| Metric | Before | After | Delta |',
  '|---|---:|---:|---:|'
)
foreach($name in $metrics.Keys){
  $m=$metrics[$name]
  $md += "| $name | $($m.Before) | $($m.After) | $($m.Delta) |"
}
$md += @(
  '',
  '> Compare only samples taken under similar workloads. A lower process count or working set is useful evidence only when the user-visible lag also improves.'
)
$md|Set-Content (Join-Path $OutputDirectory 'comparison.md') -Encoding UTF8
Write-Host "Comparison written to: $OutputDirectory"
Write-Host "Classification: $class"
