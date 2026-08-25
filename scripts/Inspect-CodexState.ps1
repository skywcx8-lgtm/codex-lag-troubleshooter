[CmdletBinding()]
param(
  [string[]]$RootPath,
  [ValidateRange(10,1000)][int]$MaxFiles = 250,
  [ValidateRange(1,100)][int]$MaxFileMB = 20,
  [string]$OutputDirectory
)
$ErrorActionPreference='Stop'

if(-not $RootPath -or $RootPath.Count -eq 0){
  $candidates=@(
    (Join-Path $HOME '.codex'),
    (if($env:APPDATA){Join-Path $env:APPDATA 'ChatGPT'}else{$null}),
    (if($env:LOCALAPPDATA){Join-Path $env:LOCALAPPDATA 'ChatGPT'}else{$null})
  )
  $RootPath=@($candidates|Where-Object {$_ -and (Test-Path -LiteralPath $_)})
}

$patterns=[ordered]@{
  UnknownConversation='(?i)unknown conversation'
  ConversationStateNotFound='(?i)conversation state not found'
  ConversationNotFound='(?i)conversation.{0,40}not found'
  FailedConversationLoad='(?i)failed.{0,30}(load|restore).{0,30}conversation'
}

$roots=@()
$rootIndex=0
foreach($root in $RootPath){
  $rootIndex++
  if(-not (Test-Path -LiteralPath $root)){continue}
  $files=@(
    Get-ChildItem -LiteralPath $root -File -Recurse -ErrorAction SilentlyContinue |
      Where-Object {$_.Extension -in '.log','.txt','.json','.jsonl'} |
      Sort-Object LastWriteTime -Descending |
      Select-Object -First $MaxFiles
  )
  $patternCounts=[ordered]@{}
  foreach($key in $patterns.Keys){$patternCounts[$key]=0}
  $scanned=0
  $skippedLarge=0
  $matchedFiles=0
  $large=@()

  foreach($f in $files){
    $sizeMB=[math]::Round($f.Length/1MB,2)
    if($f.Extension -in '.json','.jsonl'){
      $large += [pscustomobject]@{RelativePath=$f.FullName.Substring($root.Length).TrimStart('\','/');SizeMB=$sizeMB;LastWriteTime=$f.LastWriteTime}
    }
    if($sizeMB -gt $MaxFileMB){$skippedLarge++;continue}
    $text=$null
    try {$text=Get-Content -LiteralPath $f.FullName -Raw -ErrorAction Stop} catch {continue}
    $scanned++
    $fileMatched=$false
    foreach($key in $patterns.Keys){
      $count=[regex]::Matches($text,$patterns[$key]).Count
      if($count -gt 0){$patternCounts[$key]+=$count;$fileMatched=$true}
    }
    if($fileMatched){$matchedFiles++}
  }

  $roots += [pscustomobject]@{
    RootLabel="root$rootIndex"
    RootExists=$true
    FilesConsidered=$files.Count
    FilesScanned=$scanned
    FilesSkippedLarge=$skippedLarge
    FilesWithStateErrors=$matchedFiles
    PatternCounts=[pscustomobject]$patternCounts
    LargestJsonFiles=@($large|Sort-Object SizeMB -Descending|Select-Object -First 10)
  }
}

$signals=@()
$totalUnknown=($roots|ForEach-Object {$_.PatternCounts.UnknownConversation}|Measure-Object -Sum).Sum
$totalState=($roots|ForEach-Object {$_.PatternCounts.ConversationStateNotFound}|Measure-Object -Sum).Sum
$totalMatched=($roots|ForEach-Object {$_.FilesWithStateErrors}|Measure-Object -Sum).Sum
$largest=@($roots|ForEach-Object {$_.LargestJsonFiles}|Sort-Object SizeMB -Descending|Select-Object -First 1)
if($totalUnknown -gt 0){$signals+='UNKNOWN_CONVERSATION_PRESENT'}
if($totalState -gt 0){$signals+='CONVERSATION_STATE_NOT_FOUND_PRESENT'}
if($totalMatched -gt 0){$signals+='LOCAL_STATE_ERROR_TEXT_PRESENT'}
if($largest -and $largest[0].SizeMB -ge 5){$signals+='LARGE_JSON_OR_JSONL_STATE_FILE_PRESENT'}
if(!$signals){$signals+='NO_TARGET_STATE_SIGNAL_FOUND'}

if(!$OutputDirectory){$OutputDirectory=Join-Path (Get-Location) ('codex-state-report-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))}
New-Item -ItemType Directory -Force -Path $OutputDirectory|Out-Null

$out=[ordered]@{
  SchemaVersion='1.1'
  SkillVersion='1.1.0'
  GeneratedAt=(Get-Date).ToString('o')
  RootCount=$roots.Count
  Roots=$roots
  Signals=$signals
  Privacy='File contents and absolute root paths are not exported. Only counts, relative paths, sizes, and timestamps are reported.'
}
$out|ConvertTo-Json -Depth 8|Set-Content (Join-Path $OutputDirectory 'state-report.json') -Encoding UTF8

$md=@(
  '# Codex Local State Diagnostic Report',
  '',
  "- Roots scanned: $($roots.Count)",
  '',
  '## Signals'
) + @($signals|ForEach-Object{"- **$_**"}) + @(
  '',
  '## Notes',
  '- This is a read-only text-pattern scan.',
  '- A matching error string is evidence of a state problem, not proof that it is the sole cause of lag.',
  '- Absolute paths and matching lines are not exported.'
)
$md|Set-Content (Join-Path $OutputDirectory 'state-report.md') -Encoding UTF8
Write-Host "State report written to: $OutputDirectory"
Write-Host "Signals: $($signals -join ', ')"
