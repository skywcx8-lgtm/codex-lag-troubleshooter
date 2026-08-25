[CmdletBinding()]
param(
  [ValidateRange(3,60)][int]$Seconds = 10,
  [string]$OutputDirectory,
  [switch]$IncludeWmiEvents,
  [string]$CaptureLabel = 'capture'
)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'

function Get-ProcSnapshot {
  $map=@{}
  Get-Process -ErrorAction SilentlyContinue | Where-Object {$_.Id -ne 0 -and $_.ProcessName -ne 'Idle'} | ForEach-Object {
    $cpu=$null; try {$cpu=[double]$_.TotalProcessorTime.TotalSeconds} catch {}
    $ws=0; try {$ws=[math]::Round($_.WorkingSet64/1MB,1)} catch {}
    $handles=0; try {$handles=$_.HandleCount} catch {}
    $map[$_.Id]=[pscustomobject]@{Id=$_.Id;Name=$_.ProcessName;Cpu=$cpu;WorkingSetMB=$ws;Handles=$handles}
  }
  $map
}

function Get-ProcessLoad([int]$Interval=2) {
  $a=Get-ProcSnapshot
  Start-Sleep $Interval
  $b=Get-ProcSnapshot
  $logical=[Environment]::ProcessorCount
  foreach($id in $b.Keys) {
    $r=$b[$id]; $pct=$null
    if($a.ContainsKey($id) -and $null-ne$r.Cpu -and $null-ne$a[$id].Cpu) {
      $pct=[math]::Round(([math]::Max(0,$r.Cpu-$a[$id].Cpu)/$Interval/$logical)*100,2)
    }
    [pscustomobject]@{Id=$id;Name=$r.Name;CurrentCpuMachinePct=$pct;WorkingSetMB=$r.WorkingSetMB;Handles=$r.Handles}
  }
}

function Group-Processes($Rows) {
  @($Rows | Group-Object Name | ForEach-Object {
    $g=$_.Group
    [pscustomobject]@{
      Name=$_.Name
      Count=$g.Count
      CurrentCpuMachinePct=[math]::Round(($g|Measure-Object CurrentCpuMachinePct -Sum).Sum,2)
      WorkingSetMB=[math]::Round(($g|Measure-Object WorkingSetMB -Sum).Sum,1)
      Handles=($g|Measure-Object Handles -Sum).Sum
    }
  })
}

function Get-SystemSamples([int]$Duration) {
  $rows=@(); $errorText=$null
  try {
    $paths=@(
      '\Processor(_Total)\% Processor Time',
      '\Memory\Available MBytes',
      '\PhysicalDisk(_Total)\Avg. Disk Queue Length',
      '\PhysicalDisk(_Total)\Avg. Disk sec/Transfer'
    )
    $set=Get-Counter -Counter $paths -SampleInterval 1 -MaxSamples $Duration
    foreach($s in $set.CounterSamples) {
      $kind=if($s.Path-match'% Processor Time$'){'cpu'}elseif($s.Path-match'Available MBytes$'){'mem'}elseif($s.Path-match'Queue Length$'){'queue'}elseif($s.Path-match'sec/Transfer$'){'latency'}else{'other'}
      $rows += [pscustomobject]@{Kind=$kind;Value=[double]$s.CookedValue}
    }
  } catch {
    $errorText=$_.Exception.Message
    for($i=0;$i-lt$Duration;$i++) {
      try {
        $cpu=Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'"
        $mem=Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
        $rows += [pscustomobject]@{Kind='cpu';Value=[double]$cpu.PercentProcessorTime}
        $rows += [pscustomobject]@{Kind='mem';Value=[double]$mem.AvailableMBytes}
      } catch {}
      Start-Sleep 1
    }
  }
  [pscustomobject]@{Rows=$rows;Error=$errorText}
}

function Stat($Rows,$Kind) {
  $v=@($Rows|Where-Object Kind -eq $Kind|ForEach-Object {[double]$_.Value})
  if(!$v){return $null}
  $m=$v|Measure-Object -Average -Minimum -Maximum
  [pscustomobject]@{
    Average=[math]::Round($m.Average,3)
    Minimum=[math]::Round($m.Minimum,3)
    Maximum=[math]::Round($m.Maximum,3)
  }
}

function Get-McpSummary {
  $path=Join-Path $HOME '.codex\config.toml'
  $servers=@()
  if(Test-Path $path) {
    $current=$null; $enabled=$true
    foreach($line in Get-Content $path) {
      if($line-match'^\s*\[mcp_servers\.([^\]]+)\]') {
        if($current){$servers += [pscustomobject]@{Name=$current;Enabled=$enabled}}
        $current=$matches[1].Trim('"',"'"); $enabled=$true
      } elseif($current -and $line-match'^\s*enabled\s*=\s*(true|false)') {
        $enabled=$matches[1]-eq'true'
      }
    }
    if($current){$servers += [pscustomobject]@{Name=$current;Enabled=$enabled}}
  }
  [pscustomobject]@{Found=(Test-Path $path);PathHint='~/.codex/config.toml';Servers=$servers}
}

function Get-McpCandidates($Mcp) {
  $rows=@()
  try {
    $names=@($Mcp.Servers|ForEach-Object {$_.Name})
    $all=@(Get-CimInstance Win32_Process -ErrorAction Stop)
    $index=@{}
    foreach($p in $all){$index[[int]$p.ProcessId]=$p}

    $raw=@()
    foreach($p in $all) {
      if($p.Name -notmatch '^(node|npx|cmd|powershell|pwsh|codex|ChatGPT)(\.exe)?$'){continue}
      $cmd=[string]$p.CommandLine
      if(!$cmd){continue}
      $matched=@($names|Where-Object {$cmd -match [regex]::Escape($_)})
      if(($cmd -notmatch '(?i)\bmcp\b') -and !$matched){continue}
      $safe=$cmd.ToLowerInvariant() -replace [regex]::Escape($HOME.ToLowerInvariant()),'%userprofile%'
      $safe=$safe -replace '(?i)(token|api[_-]?key|secret|password)\s*[=:]\s*[^\s"'']+','$1=<redacted>'
      $sha=[Security.Cryptography.SHA256]::Create()
      try {$hash=[BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($safe))).Replace('-','').Substring(0,12)}
      finally {$sha.Dispose()}
      $ws=0
      try {$ws=[math]::Round((Get-Process -Id $p.ProcessId).WorkingSet64/1MB,1)} catch {}
      $raw += [pscustomobject]@{
        ProcessId=[int]$p.ProcessId
        ParentProcessId=[int]$p.ParentProcessId
        Name=$p.Name
        Signature=$hash
        WorkingSetMB=$ws
        MatchedServers=$matched
      }
    }

    $candidateIds=@{}
    foreach($r in $raw){$candidateIds[$r.ProcessId]=$true}
    foreach($r in $raw) {
      $root=$r.ProcessId
      $parent=$r.ParentProcessId
      $seen=@{}
      while($parent -gt 0 -and $candidateIds.ContainsKey($parent) -and -not $seen.ContainsKey($parent)) {
        $seen[$parent]=$true
        $root=$parent
        if($index.ContainsKey($parent)){$parent=[int]$index[$parent].ParentProcessId}else{break}
      }
      $rows += [pscustomobject]@{
        ProcessId=$r.ProcessId
        ParentProcessId=$r.ParentProcessId
        RootProcessId=$root
        Name=$r.Name
        Signature=$r.Signature
        WorkingSetMB=$r.WorkingSetMB
        MatchedServers=$r.MatchedServers
      }
    }
  } catch {}

  $groups=@($rows|Group-Object Signature|ForEach-Object {
    $roots=@($_.Group.RootProcessId|Sort-Object -Unique)
    [pscustomobject]@{
      Signature=$_.Name
      Count=$_.Count
      DistinctRootCount=$roots.Count
      RootProcessIds=$roots
      WorkingSetMB=[math]::Round(($_.Group|Measure-Object WorkingSetMB -Sum).Sum,1)
      ProcessNames=@($_.Group.Name|Sort-Object -Unique)
      MatchedServers=@($_.Group.MatchedServers|ForEach-Object {$_}|Sort-Object -Unique)
    }
  })

  $rootGroups=@($rows|Group-Object RootProcessId|ForEach-Object {
    [pscustomobject]@{
      RootProcessId=[int]$_.Name
      ProcessCount=$_.Count
      WorkingSetMB=[math]::Round(($_.Group|Measure-Object WorkingSetMB -Sum).Sum,1)
      ProcessNames=@($_.Group.Name|Sort-Object -Unique)
      Signatures=@($_.Group.Signature|Sort-Object -Unique)
      MatchedServers=@($_.Group.MatchedServers|ForEach-Object {$_}|Sort-Object -Unique)
    }
  })

  [pscustomobject]@{
    CandidateProcessCount=$rows.Count
    CandidateRootCount=$rootGroups.Count
    TotalWorkingSetMB=[math]::Round(($rows|Measure-Object WorkingSetMB -Sum).Sum,1)
    Groups=$groups
    RootGroups=$rootGroups
    RepeatedRootSignatureGroups=@($groups|Where-Object {$_.DistinctRootCount -ge 2}).Count
    Note='Heuristic grouping. Repeated child processes alone are not proof of duplicate MCP roots; distinct equivalent roots are stronger evidence.'
  }
}

function Get-Gpu {
  if(!(Get-Command nvidia-smi -ErrorAction SilentlyContinue)){return [pscustomobject]@{Available=$false}}
  try {
    $raw=& nvidia-smi '--query-gpu=name,driver_version,utilization.gpu,memory.used,memory.total' '--format=csv,noheader,nounits' 2>$null
    $g=@($raw|ForEach-Object {
      $p=$_-split',\s*'
      [pscustomobject]@{Name=$p[0];Driver=$p[1];UtilizationPct=[double]$p[2];MemoryUsedMB=[double]$p[3];MemoryTotalMB=[double]$p[4]}
    })
    [pscustomobject]@{Available=$true;Gpus=$g}
  } catch {[pscustomobject]@{Available=$false;Error=$_.Exception.Message}}
}

if(!$OutputDirectory){
  $OutputDirectory=Join-Path (Get-Location) ('codex-performance-report-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
}
New-Item -ItemType Directory -Force -Path $OutputDirectory|Out-Null
Write-Host "Sampling for $Seconds seconds..."

$sys=Get-SystemSamples $Seconds
$proc=Get-ProcessLoad 2
$groups=Group-Processes $proc
$selected=@($groups|Where-Object Name -match '^(ChatGPT|codex|node|npx|chrome|MsMpEng|WmiPrvSE)$')
$topCpu=@($groups|Sort-Object CurrentCpuMachinePct -Descending|Select-Object -First 10)
$topRam=@($groups|Sort-Object WorkingSetMB -Descending|Select-Object -First 10)
$cpu=Stat $sys.Rows 'cpu'
$mem=Stat $sys.Rows 'mem'
$queue=Stat $sys.Rows 'queue'
$lat=Stat $sys.Rows 'latency'

$disks=@()
try {
  $disks=@(Get-PhysicalDisk|Select-Object FriendlyName,MediaType,BusType,HealthStatus,@{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}})
} catch {
  $disks=@(Get-CimInstance Win32_DiskDrive|Select-Object Model,MediaType,InterfaceType,Status,@{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}})
}

$defender=try {
  Get-MpComputerStatus|Select-Object AntivirusEnabled,RealTimeProtectionEnabled,BehaviorMonitorEnabled,IoavProtectionEnabled
} catch {[pscustomobject]@{Available=$false;Error=$_.Exception.Message}}

$gpu=Get-Gpu
$mcp=Get-McpSummary
$mcpCandidates=Get-McpCandidates $mcp

$wmi=[pscustomobject]@{Included=$false}
if($IncludeWmiEvents){
  try{
    $e=Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-WMI-Activity/Operational';StartTime=(Get-Date).AddMinutes(-30);Id=5857,5858}
    $wmi=[pscustomobject]@{
      Included=$true
      Event5857Count=@($e|Where-Object Id -eq 5857).Count
      Event5858Count=@($e|Where-Object Id -eq 5858).Count
    }
  } catch {$wmi=[pscustomobject]@{Included=$true;Error=$_.Exception.Message}}
}

$flags=@()
if($cpu -and $cpu.Maximum-ge85){$flags+='CPU_PRESSURE_SIGNAL'}
if($mem -and $mem.Minimum-lt2048){$flags+='LOW_AVAILABLE_MEMORY_SIGNAL'}
if($lat -and $queue -and $lat.Maximum-gt.05 -and $queue.Maximum-gt1){$flags+='DISK_PRESSURE_SIGNAL'}
if(@($selected|Where-Object {$_.Name-match'^(ChatGPT|codex)$' -and $_.CurrentCpuMachinePct-ge5}).Count){$flags+='CODEX_APP_CPU_ANOMALY'}
if($mcpCandidates.RepeatedRootSignatureGroups -gt 0){$flags+='MCP_REPEATED_ROOT_SIGNATURES_POSSIBLE'}
elseif(@($mcpCandidates.Groups|Where-Object Count -ge 2).Count){$flags+='MCP_REPEATED_CHILD_SIGNATURES_ONLY'}
if(!$flags){$flags+='NO_BOTTLENECK_CAPTURED'}

$report=[ordered]@{
  SchemaVersion='1.1'
  SkillVersion='1.1.0'
  CaptureLabel=$CaptureLabel
  GeneratedAt=(Get-Date).ToString('o')
  SamplingSeconds=$Seconds
  System=[ordered]@{
    CpuPct=$cpu
    AvailableMemoryMB=$mem
    DiskQueue=$queue
    DiskSecPerTransfer=$lat
    CounterError=$sys.Error
    Disks=$disks
    Nvidia=$gpu
  }
  Processes=[ordered]@{
    SelectedGroups=$selected
    TopCpuGroups=$topCpu
    TopMemoryGroups=$topRam
  }
  Defender=$defender
  MCP=[ordered]@{
    ConfigFound=$mcp.Found
    Servers=$mcp.Servers
    CandidateProcessCount=$mcpCandidates.CandidateProcessCount
    CandidateRootCount=$mcpCandidates.CandidateRootCount
    CandidateWorkingSetMB=$mcpCandidates.TotalWorkingSetMB
    CandidateGroups=$mcpCandidates.Groups
    RootGroups=$mcpCandidates.RootGroups
    RepeatedRootSignatureGroups=$mcpCandidates.RepeatedRootSignatureGroups
    Note=$mcpCandidates.Note
  }
  WmiActivity=$wmi
  Findings=$flags
  Privacy='Full process command lines are not exported. Review before public sharing.'
}

$report|ConvertTo-Json -Depth 10|Set-Content (Join-Path $OutputDirectory 'report.json') -Encoding UTF8

$md=@(
  '# Codex Performance Diagnostic Report',
  '',
  "- Label: $CaptureLabel",
  "- Generated: $($report.GeneratedAt)",
  "- Sample: $Seconds seconds",
  '',
  '## Findings'
) + @($flags|ForEach-Object{"- **$_**"}) + @(
  '',
  '> Triage signals are not proof. Capture the slowdown during the sample window.',
  '',
  '## System',
  "- CPU avg/max: $($cpu.Average)% / $($cpu.Maximum)%",
  "- Available memory min: $($mem.Minimum) MB",
  "- Disk queue max: $(if($queue){$queue.Maximum}else{'n/a'})",
  "- Disk latency max: $(if($lat){[math]::Round($lat.Maximum*1000,2)}else{'n/a'}) ms",
  '',
  '## Selected process groups',
  '| Process | Count | Current CPU % | Working set MB |',
  '|---|---:|---:|---:|'
)
$md += @($selected|ForEach-Object{"| $($_.Name) | $($_.Count) | $($_.CurrentCpuMachinePct) | $($_.WorkingSetMB) |"})
$md += @(
  '',
  '## MCP',
  "- Config found: $($mcp.Found)",
  "- Configured servers: $($mcp.Servers.Count)",
  "- Candidate processes: $($mcpCandidates.CandidateProcessCount)",
  "- Candidate roots: $($mcpCandidates.CandidateRootCount)",
  "- Candidate working set: $($mcpCandidates.TotalWorkingSetMB) MB",
  "- Repeated signature groups with distinct roots: $($mcpCandidates.RepeatedRootSignatureGroups)",
  '',
  '## Privacy',
  'Full process command lines are not exported. Review this report before posting it publicly.'
)
$md|Set-Content (Join-Path $OutputDirectory 'report.md') -Encoding UTF8
Write-Host "Report written to: $OutputDirectory"
Write-Host "Findings: $($flags -join ', ')"
