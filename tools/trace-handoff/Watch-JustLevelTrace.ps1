#Requires -Version 5.1
<#
.SYNOPSIS
  Always-on FileSystemWatcher for JustLevelTrace.lua -> Export-JustLevelTrace.ps1

.DESCRIPTION
  Default loop: wait until the WTF Account folder exists, then watch for
  JustLevelTrace.lua creates/writes (logout /reload after /jl trace copy),
  debounce, and export. Missing Account root or missing SV file is not fatal —
  the script keeps waiting so you can start it before WoW. Runs until Ctrl+C.
  Prefer Register-JustLevelTraceWatch.ps1 for logon. Default export is Cursor-only
  with Agent CLI auto-send when agent is on PATH.

.PARAMETER AccountRoot
  WTF Account folder. Default: E:\World of Warcraft\_forever_\WTF\Account

.PARAMETER DebounceMs
  Wait after the last write before exporting (WoW may rewrite the file twice).

.PARAMETER PollSeconds
  How often to re-check for AccountRoot when it is missing (or after it vanishes).

.PARAMETER GitHub
  Pass -GitHub through to the exporter (optional; requires gh).

.PARAMETER NoAgent
  Pass -NoAgent through to the exporter (skip Cursor Agent CLI auto-send).

.PARAMETER OpenInCursor
  Pass -OpenInCursor through to the exporter (opt-in open latest.txt in Desktop).

.PARAMETER AgentAsk
  Pass -AgentAsk through to the exporter (propose only; no --force edits).
#>
[CmdletBinding()]
param(
    [string]$AccountRoot = "E:\World of Warcraft\_forever_\WTF\Account",
    [int]$DebounceMs = 1500,
    [int]$PollSeconds = 5,
    [switch]$GitHub,
    [switch]$NoAgent,
    [switch]$OpenInCursor,
    [switch]$AgentAsk
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exportScript = Join-Path $here "Export-JustLevelTrace.ps1"
if (-not (Test-Path -LiteralPath $exportScript)) {
    throw "Missing exporter: $exportScript"
}
if ($PollSeconds -lt 1) {
    $PollSeconds = 1
}

function Invoke-TraceExport([string]$Path) {
    if (-not $Path) { return }
    if ([System.IO.Path]::GetFileName($Path) -ne "JustLevelTrace.lua") { return }
    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Host "$(Get-Date -Format o) SV not ready yet: $Path"
        return
    }
    Write-Host "$(Get-Date -Format o) Exporting $Path"
    # Start-Process joins -ArgumentList with spaces and does not quote tokens.
    # Paths like E:\World of Warcraft\... must be wrapped or they truncate at the first space.
    $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$exportScript`" -SavedVariablesPath `"$Path`""
    if ($GitHub) {
        $argList += " -GitHub"
    }
    if ($NoAgent) {
        $argList += " -NoAgent"
    }
    if ($OpenInCursor) {
        $argList += " -OpenInCursor"
    }
    if ($AgentAsk) {
        $argList += " -AgentAsk"
    }
    $p = Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0) {
        Write-Warning "Export exited $($p.ExitCode) for $Path"
    }
}

function Wait-AccountRoot {
    $announced = $false
    while (-not (Test-Path -LiteralPath $AccountRoot)) {
        if (-not $announced) {
            Write-Host "$(Get-Date -Format o) Waiting for Account root (will keep trying): $AccountRoot"
            $announced = $true
        }
        Start-Sleep -Seconds $PollSeconds
    }
    if ($announced) {
        Write-Host "$(Get-Date -Format o) Account root is available."
    }
}

Write-Host "JustLevel Trace watcher. Ctrl+C to stop."
Write-Host "After /jl trace copy, /reload or logout so WoW writes the SV file."
Write-Host "Default handoff: latest.txt + Cursor Agent CLI auto-send (no gh)."
Write-Host "Pass -NoAgent to skip agent; -OpenInCursor to open the dump file; -GitHub only if gh is installed."

try {
    while ($true) {
        Wait-AccountRoot

        $watcher = $null
        try {
            $watcher = New-Object System.IO.FileSystemWatcher
            $watcher.Path = $AccountRoot
            $watcher.Filter = "JustLevelTrace.lua"
            $watcher.IncludeSubdirectories = $true
            $watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor
                [System.IO.NotifyFilters]::FileName -bor
                [System.IO.NotifyFilters]::CreationTime
            $watcher.EnableRaisingEvents = $true

            Write-Host "Watching $AccountRoot\**\JustLevelTrace.lua (debounce ${DebounceMs}ms)."

            # Seed: export any dump already on disk; skip quietly if none yet.
            $existing = @(Get-ChildItem -LiteralPath $AccountRoot -Recurse -Filter "JustLevelTrace.lua" -ErrorAction SilentlyContinue)
            if ($existing.Count -eq 0) {
                Write-Host "$(Get-Date -Format o) No JustLevelTrace.lua yet - waiting for WoW to create it."
            } else {
                foreach ($hit in $existing) {
                    Invoke-TraceExport $hit.FullName
                }
            }

            $lastPath = $null
            $lastSignal = [datetime]::MinValue
            $lastRootCheck = [datetime]::UtcNow

            while ($true) {
                if ((([datetime]::UtcNow - $lastRootCheck).TotalSeconds -ge $PollSeconds)) {
                    $lastRootCheck = [datetime]::UtcNow
                    if (-not (Test-Path -LiteralPath $AccountRoot)) {
                        Write-Warning "Account root disappeared; waiting for it again."
                        break
                    }
                }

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
            if ($null -ne $watcher) {
                $watcher.EnableRaisingEvents = $false
                $watcher.Dispose()
            }
        }
    }
} finally {
    Write-Host "$(Get-Date -Format o) Watcher stopped."
}
