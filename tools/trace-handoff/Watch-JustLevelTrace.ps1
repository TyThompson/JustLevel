#Requires -Version 5.1
<#
.SYNOPSIS
  Always-on FileSystemWatcher for JustLevelTrace.lua → Export-JustLevelTrace.ps1

.DESCRIPTION
  Default loop: watch WTF Account SavedVariables for JustLevelTrace.lua changes
  (logout /reload after /jl trace copy flushes the file), debounce, then export.
  Runs until Ctrl+C. Prefer starting via Register-JustLevelTraceWatch.ps1 so it
  survives logon.

.PARAMETER AccountRoot
  WTF Account folder. Default: E:\World of Warcraft\_forever_\WTF\Account

.PARAMETER DebounceMs
  Wait after the last write before exporting (WoW may rewrite the file twice).

.PARAMETER NoGitHub
  Pass -NoGitHub through to the exporter.
#>
[CmdletBinding()]
param(
    [string]$AccountRoot = "E:\World of Warcraft\_forever_\WTF\Account",
    [int]$DebounceMs = 1500,
    [switch]$NoGitHub
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exportScript = Join-Path $here "Export-JustLevelTrace.ps1"
if (-not (Test-Path -LiteralPath $exportScript)) {
    throw "Missing exporter: $exportScript"
}

if (-not (Test-Path -LiteralPath $AccountRoot)) {
    throw "WTF Account root not found: $AccountRoot"
}

function Invoke-TraceExport([string]$Path) {
    if (-not $Path) { return }
    if ([System.IO.Path]::GetFileName($Path) -ne "JustLevelTrace.lua") { return }
    Write-Host "$(Get-Date -Format o) Exporting $Path"
    $argList = @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", $exportScript,
        "-SavedVariablesPath", $Path
    )
    if ($NoGitHub) {
        $argList += "-NoGitHub"
    }
    $p = Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0) {
        Write-Warning "Export exited $($p.ExitCode) for $Path"
    }
}

$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $AccountRoot
$watcher.Filter = "JustLevelTrace.lua"
$watcher.IncludeSubdirectories = $true
$watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor
    [System.IO.NotifyFilters]::FileName -bor
    [System.IO.NotifyFilters]::CreationTime
$watcher.EnableRaisingEvents = $true

Write-Host "Watching $AccountRoot\**\JustLevelTrace.lua (debounce ${DebounceMs}ms). Ctrl+C to stop."
Write-Host "After /jl trace copy, /reload or logout so WoW writes the SV file."

# One-shot seed so an already-flushed dump is handed off without waiting for another write.
Get-ChildItem -LiteralPath $AccountRoot -Recurse -Filter "JustLevelTrace.lua" -ErrorAction SilentlyContinue |
    ForEach-Object { Invoke-TraceExport $_.FullName }

$lastPath = $null
$lastSignal = [datetime]::MinValue

try {
    while ($true) {
        $result = $watcher.WaitForChanged(
            [System.IO.WatcherChangeTypes]::Created -bor
            [System.IO.WatcherChangeTypes]::Changed -bor
            [System.IO.WatcherChangeTypes]::Renamed,
            500
        )
        if (-not $result.TimedOut) {
            $name = $result.Name
            # Name may be Account\...\JustLevelTrace.lua relative to AccountRoot.
            $full = Join-Path $AccountRoot $name
            if ($result.ChangeType -eq [System.IO.WatcherChangeTypes]::Renamed -and $result.OldName) {
                $full = Join-Path $AccountRoot $result.Name
            }
            $lastPath = $full
            $lastSignal = [datetime]::UtcNow
        }
        if ($lastPath -and (([datetime]::UtcNow - $lastSignal).TotalMilliseconds -ge $DebounceMs)) {
            $path = $lastPath
            $lastPath = $null
            Invoke-TraceExport $path
        }
    }
} finally {
    $watcher.EnableRaisingEvents = $false
    $watcher.Dispose()
}
