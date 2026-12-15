#Requires -Version 5.1
<#
.SYNOPSIS
  Install or remove a per-user Startup shortcut that runs Watch-JustLevelTrace.ps1.

.DESCRIPTION
  Machine-local only (not a git hook). Creates:
    %APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\JustLevelTraceWatch.lnk
  pointing at Watch-JustLevelTrace.ps1 in this checkout (or -WatchScript).
  Default watcher is Cursor-only with Agent CLI auto-send (no gh).

.PARAMETER Unregister
  Remove the Startup shortcut instead of creating it.

.PARAMETER GitHub
  Watcher runs exports with -GitHub (optional; requires gh).

.PARAMETER NoAgent
  Watcher runs exports with -NoAgent (skip Cursor Agent CLI auto-send).

.PARAMETER OpenInCursor
  Watcher runs exports with -OpenInCursor (opt-in open dump in Desktop).

.PARAMETER AgentAsk
  Watcher runs exports with -AgentAsk (propose only).

.PARAMETER WatchScript
  Override path to Watch-JustLevelTrace.ps1.
#>
[CmdletBinding()]
param(
    [switch]$Unregister,
    [switch]$GitHub,
    [switch]$NoAgent,
    [switch]$OpenInCursor,
    [switch]$AgentAsk,
    [string]$WatchScript = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$startup = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Startup"
$lnkPath = Join-Path $startup "JustLevelTraceWatch.lnk"

if ($Unregister) {
    if (Test-Path -LiteralPath $lnkPath) {
        Remove-Item -LiteralPath $lnkPath -Force
        Write-Host "Removed $lnkPath"
    } else {
        Write-Host "No Startup shortcut at $lnkPath"
    }
    exit 0
}

if (-not $WatchScript) {
    $WatchScript = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "Watch-JustLevelTrace.ps1"
}
if (-not (Test-Path -LiteralPath $WatchScript)) {
    throw "Watch script not found: $WatchScript"
}

$arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$WatchScript`""
if ($GitHub) {
    $arg += " -GitHub"
}
if ($NoAgent) {
    $arg += " -NoAgent"
}
if ($OpenInCursor) {
    $arg += " -OpenInCursor"
}
if ($AgentAsk) {
    $arg += " -AgentAsk"
}

$wscript = New-Object -ComObject WScript.Shell
$shortcut = $wscript.CreateShortcut($lnkPath)
$shortcut.TargetPath = "powershell.exe"
$shortcut.Arguments = $arg
$shortcut.WorkingDirectory = Split-Path -Parent $WatchScript
$shortcut.WindowStyle = 7
$shortcut.Description = "JustLevel Trace dump watcher (Windows handoff)"
$shortcut.Save()

$extra = ""
if ($GitHub) { $extra += " -GitHub" }
if ($NoAgent) { $extra += " -NoAgent" }
if ($OpenInCursor) { $extra += " -OpenInCursor" }
if ($AgentAsk) { $extra += " -AgentAsk" }

Write-Host "Registered Startup shortcut:"
Write-Host "  $lnkPath"
Write-Host "Start now with:"
Write-Host "  powershell -NoProfile -ExecutionPolicy Bypass -File `"$WatchScript`"$extra"
Write-Host "Or sign out/in. After /jl trace copy, /reload so the SV file updates."
Write-Host "One-time Agent CLI setup: irm 'https://cursor.com/install?win32=true' | iex ; agent login"
