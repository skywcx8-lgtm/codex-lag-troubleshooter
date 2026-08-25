[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
param(
  [Parameter(Mandatory=$true)][string]$ServerName,
  [Parameter(Mandatory=$true)][bool]$Enabled,
  [string]$ConfigPath = (Join-Path $HOME '.codex\config.toml'),
  [string]$BackupDirectory
)
$ErrorActionPreference='Stop'

if(-not (Test-Path -LiteralPath $ConfigPath)){throw "Codex config not found: $ConfigPath"}
if([string]::IsNullOrWhiteSpace($ServerName)){throw 'ServerName cannot be empty.'}

$lines=@(Get-Content -LiteralPath $ConfigPath)
$headerRegex='^\s*\[mcp_servers\.(?<name>[^\]]+)\]\s*$'
$start=-1
for($i=0;$i-lt$lines.Count;$i++){
  if($lines[$i] -match $headerRegex){
    $name=$matches['name'].Trim().Trim('"',"'")
    if($name -eq $ServerName){$start=$i;break}
  }
}
if($start -lt 0){throw "MCP server section not found: $ServerName"}

$end=$lines.Count
for($i=$start+1;$i-lt$lines.Count;$i++){
  if($lines[$i] -match '^\s*\['){$end=$i;break}
}

$enabledIndex=-1
for($i=$start+1;$i-lt$end;$i++){
  if($lines[$i] -match '^\s*enabled\s*='){$enabledIndex=$i;break}
}

$newValue=if($Enabled){'true'}else{'false'}
if($enabledIndex -ge 0){
  $indent=''
  if($lines[$enabledIndex] -match '^(\s*)'){$indent=$matches[1]}
  $lines[$enabledIndex]="${indent}enabled = $newValue"
} else {
  $before=@()
  if($start -ge 0){$before=@($lines[0..$start])}
  $after=@()
  if($start+1 -lt $lines.Count){$after=@($lines[($start+1)..($lines.Count-1)])}
  $lines=@($before + "enabled = $newValue" + $after)
}

if(!$BackupDirectory){$BackupDirectory=Join-Path (Split-Path -Parent $ConfigPath) 'backups'}
New-Item -ItemType Directory -Force -Path $BackupDirectory|Out-Null
$backup=Join-Path $BackupDirectory ("config.toml."+ (Get-Date -Format 'yyyyMMdd-HHmmssfff') + '.bak')

$action="set enabled = $newValue for mcp_servers.$ServerName"
if($PSCmdlet.ShouldProcess($ConfigPath,$action)){
  Copy-Item -LiteralPath $ConfigPath -Destination $backup -Force
  $temp="$ConfigPath.v1.1.0.tmp"
  $utf8=New-Object System.Text.UTF8Encoding($false)
  [IO.File]::WriteAllLines($temp,$lines,$utf8)
  Move-Item -LiteralPath $temp -Destination $ConfigPath -Force
  Write-Host "Updated: mcp_servers.$ServerName enabled = $newValue"
  Write-Host "Backup: $backup"
  [pscustomobject]@{
    ServerName=$ServerName
    Enabled=$Enabled
    ConfigPath=$ConfigPath
    BackupPath=$backup
    Changed=$true
  }
} else {
  Write-Host 'No change made.'
  [pscustomobject]@{
    ServerName=$ServerName
    Enabled=$Enabled
    ConfigPath=$ConfigPath
    BackupPath=$null
    Changed=$false
  }
}
