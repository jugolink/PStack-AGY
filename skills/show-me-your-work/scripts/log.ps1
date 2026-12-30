<#
.SYNOPSIS
Append a well-formed row to a show-me-your-work decision log (TSV) on Windows.
.USAGE
pwsh -File scripts/log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>
#>
$ErrorActionPreference = 'Stop'

# Use $args instead of [CmdletBinding()] param() so positional values starting
# with '-' (e.g., "-12ms latency") are not misparsed as PowerShell switches.
if ($args.Count -ne 6) {
  [Console]::Error.WriteLine('usage: log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>')
  exit 1
}

$LogFile  = [string]$args[0]
$Phase    = [string]$args[1]
$Decision = [string]$args[2]
$Why      = [string]$args[3]
$Evidence = [string]$args[4]
$Result   = [string]$args[5]

$logDir = Split-Path -Path $LogFile -Parent
if ($logDir -and $logDir -ne '.' -and -not (Test-Path -LiteralPath $logDir)) {
  New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path -LiteralPath $LogFile) -or (Get-Item -LiteralPath $LogFile).Length -eq 0) {
  [System.IO.File]::AppendAllText($LogFile, "ts`tphase`tdecision`twhy`tevidence`tresult`n", $utf8NoBom)
}

function Format-TsvCell {
  param([string]$Value)
  if ($null -eq $Value) { return '' }
  $v = $Value -replace "[\t\r\n]", ' '
  if ($v -match '^[=+\-@]') {
    return "'" + $v
  }
  return $v
}

$ts = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$cells = @(
  $ts,
  (Format-TsvCell $Phase),
  (Format-TsvCell $Decision),
  (Format-TsvCell $Why),
  (Format-TsvCell $Evidence),
  (Format-TsvCell $Result)
)
$line = ($cells -join "`t") + "`n"
[System.IO.File]::AppendAllText($LogFile, $line, $utf8NoBom)
