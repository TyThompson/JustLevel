#Requires -Version 5.1
<#
.SYNOPSIS
  Extract JustLevelTraceDB.text from a WoW SavedVariables file for Cursor handoff.

.DESCRIPTION
  WoW cannot HTTP-upload from the addon. This script runs on Windows outside the
  client. Default handoff is Cursor-only: write latest.txt, mirror into the
  JustLevel checkout traces\ folder (gitignored), copy dump to clipboard, toast,
  and auto-send into the Cursor Agent CLI (agent -p) when installed. No gh CLI
  required. Opening latest.txt in Cursor Desktop is opt-in (-OpenInCursor).

.PARAMETER SavedVariablesPath
  Path to JustLevelTrace.lua. Default: known Forever account SV, else newest.

.PARAMETER OutDir
  Directory for latest.txt and timestamped archives.
  Default: %LOCALAPPDATA%\JustLevel\traces

.PARAMETER CheckoutTraceDir
  Optional mirror directory under the JustLevel checkout (traces\).
  Default: <repo>\traces next to tools\trace-handoff.

.PARAMETER Repo
  GitHub repo for the optional rolling handoff issue. Default: TyThompson/JustLevel

.PARAMETER GitHub
  Opt-in: also update a rolling GitHub issue labeled "trace-handoff" (requires gh).

.PARAMETER NoAgent
  Skip Cursor Agent CLI auto-send (env JL_TRACE_NO_AGENT=1 also skips).

.PARAMETER OpenInCursor
  Open latest.txt in Cursor Desktop via the cursor CLI (opt-in; not default).

.PARAMETER AgentAsk
  Auto-send in ask/plan mode without --force (propose only; no file edits).

.PARAMETER Quiet
  Suppress non-error console output.
#>
[CmdletBinding()]
param(
    [string]$SavedVariablesPath = "",
    [string]$OutDir = "",
    [string]$CheckoutTraceDir = "",
    [string]$Repo = "TyThompson/JustLevel",
    [switch]$GitHub,
    [switch]$NoAgent,
    [switch]$OpenInCursor,
    [switch]$AgentAsk,
    [switch]$Quiet
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Info([string]$Message) {
    if (-not $Quiet) {
        Write-Host $Message
    }
}

function Get-DefaultSvPath {
    $forever = "E:\World of Warcraft\_forever_\WTF\Account"
    # Known Forever account from Trace setup; fall back to newest JustLevelTrace.lua.
    $known = Join-Path $forever "139543#3\SavedVariables\JustLevelTrace.lua"
    if (Test-Path -LiteralPath $known) {
        return $known
    }
    if (-not (Test-Path -LiteralPath $forever)) {
        return $known
    }
    $hits = Get-ChildItem -LiteralPath $forever -Recurse -Filter "JustLevelTrace.lua" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending
    if ($hits -and $hits.Count -gt 0) {
        return $hits[0].FullName
    }
    return $known
}

function Unescape-LuaString([string]$Escaped) {
    # WoW SV strings use Lua short-string escapes.
    $sb = New-Object System.Text.StringBuilder
    $i = 0
    while ($i -lt $Escaped.Length) {
        $c = $Escaped[$i]
        if ($c -eq '\' -and ($i + 1) -lt $Escaped.Length) {
            $n = $Escaped[$i + 1]
            switch ($n) {
                'n' { [void]$sb.Append("`n"); $i += 2; continue }
                'r' { [void]$sb.Append("`r"); $i += 2; continue }
                't' { [void]$sb.Append("`t"); $i += 2; continue }
                '\' { [void]$sb.Append('\'); $i += 2; continue }
                '"' { [void]$sb.Append('"'); $i += 2; continue }
                "'" { [void]$sb.Append("'"); $i += 2; continue }
                default { [void]$sb.Append($n); $i += 2; continue }
            }
        }
        [void]$sb.Append($c)
        $i++
    }
    return $sb.ToString()
}

function Get-TraceTextFromSv([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "SavedVariables file not found: $Path"
    }
    # WoW may still be writing on logout; retry briefly.
    $raw = $null
    for ($attempt = 1; $attempt -le 8; $attempt++) {
        try {
            $raw = [System.IO.File]::ReadAllText($Path)
            break
        } catch {
            Start-Sleep -Milliseconds (100 * $attempt)
        }
    }
    if ($null -eq $raw) {
        throw "Could not read SavedVariables file: $Path"
    }

    # Match ["text"] = "..." or text = "..." with Lua escapes.
    $pattern = '(?:\["text"\]|\btext)\s*=\s*"((?:\\.|[^"\\])*)"'
    $m = [regex]::Match($raw, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if (-not $m.Success) {
        return @{
            Text         = ""
            SampleCount  = 0
            OverrunCount = 0
            ExportedAt   = $null
            Version      = $null
            Empty        = $true
            Reason       = "no text field"
        }
    }
    $text = Unescape-LuaString $m.Groups[1].Value

    function Get-NumField([string]$Name) {
        $pm = [regex]::Match($raw, '(?:\["' + $Name + '"\]|\b' + $Name + ')\s*=\s*(-?\d+(?:\.\d+)?)')
        if ($pm.Success) { return [double]$pm.Groups[1].Value }
        return $null
    }
    function Get-StrField([string]$Name) {
        $pm = [regex]::Match($raw, '(?:\["' + $Name + '"\]|\b' + $Name + ')\s*=\s*"((?:\\.|[^"\\])*)"')
        if ($pm.Success) { return Unescape-LuaString $pm.Groups[1].Value }
        return $null
    }

    $trimmed = if ($null -eq $text) { "" } else { $text.Trim() }
    return @{
        Text         = $text
        SampleCount  = Get-NumField "sampleCount"
        OverrunCount = Get-NumField "overrunCount"
        ExportedAt   = Get-NumField "exportedAt"
        Version      = Get-StrField "version"
        Empty        = ($trimmed.Length -eq 0)
        Reason       = $(if ($trimmed.Length -eq 0) { "empty text" } else { "ok" })
    }
}

function Get-ContentHash([string]$Text) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hash = $sha.ComputeHash($bytes)
        return ([System.BitConverter]::ToString($hash) -replace '-', '').ToLowerInvariant()
    } finally {
        $sha.Dispose()
    }
}

function Set-ClipboardText([string]$Text) {
    try {
        Set-Clipboard -Value $Text -ErrorAction Stop
        return $true
    } catch {
        try {
            Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
            [System.Windows.Forms.Clipboard]::SetText($Text)
            return $true
        } catch {
            return $false
        }
    }
}

function Show-Toast([string]$Title, [string]$Body) {
    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        $template = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent(
            [Windows.UI.Notifications.ToastTemplateType]::ToastText02
        )
        $textNodes = $template.GetElementsByTagName("text")
        $textNodes.Item(0).AppendChild($template.CreateTextNode($Title)) | Out-Null
        $textNodes.Item(1).AppendChild($template.CreateTextNode($Body)) | Out-Null
        $toast = [Windows.UI.Notifications.ToastNotification]::new($template)
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("JustLevel Trace").Show($toast)
    } catch {
        try {
            Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
            $notify = New-Object System.Windows.Forms.NotifyIcon
            $notify.Icon = [System.Drawing.SystemIcons]::Information
            $notify.Visible = $true
            $notify.ShowBalloonTip(4000, $Title, $Body, [System.Windows.Forms.ToolTipIcon]::Info)
            Start-Sleep -Milliseconds 500
            $notify.Dispose()
        } catch {
            Write-Info "$Title - $Body"
        }
    }
}

function Open-CursorHandoff([string]$Path) {
    # Opt-in: open the dump in Cursor Desktop if the cursor CLI is on PATH.
    $cursor = Get-Command cursor -ErrorAction SilentlyContinue
    if ($cursor) {
        try {
            Start-Process -FilePath $cursor.Source -ArgumentList @($Path) -ErrorAction Stop | Out-Null
            return $true
        } catch {
            return $false
        }
    }
    return $false
}

function Find-CursorAgentCommand {
    foreach ($name in @("agent", "cursor-agent")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source) {
            return $cmd
        }
    }
    return $null
}

function Escape-SingleQuotes([string]$Value) {
    if ($null -eq $Value) { return "" }
    return ($Value -replace "'", "''")
}

function Start-CursorAgentHandoff {
    param(
        [string]$DumpPath,
        [string]$Workspace,
        [string]$LogPath,
        [switch]$AskOnly
    )

    $agent = Find-CursorAgentCommand
    if (-not $agent) {
        return @{
            Ok     = $false
            Reason = "agent CLI not on PATH (install: irm 'https://cursor.com/install?win32=true' | iex ; then agent login)"
        }
    }

    $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"
    if ($AskOnly) {
        $promptLines = @(
            "JustLevel Trace performance handoff (auto, ask only) - $stamp"
            "WoW Trace dump was exported after /jl trace copy + /reload."
            ""
            "1. Read the full dump file at: $DumpPath"
            "2. Map hotspots, overruns, and tick-work counters to JustLevel code."
            "3. Propose a focused performance fix plan; do not edit files."
            "4. No gh CLI / no GitHub issues from Trace automation."
        )
    } else {
        $promptLines = @(
            "JustLevel Trace performance handoff (auto) - $stamp"
            "WoW Trace dump was exported after /jl trace copy + /reload."
            ""
            "1. Read the full dump file at: $DumpPath"
            "2. Map hotspots, overruns, and tick-work counters to JustLevel code."
            "3. Apply a focused performance fix when warranted; bump TOC Version patch digit."
            "4. Open a ready-for-review PR (do not merge). No gh CLI / no GitHub issues from Trace automation."
            "5. Summarize what you changed."
        )
    }
    $prompt = $promptLines -join "`n"

    $guid = [guid]::NewGuid().ToString("N")
    $promptFile = Join-Path $env:TEMP ("jl-trace-agent-{0}.txt" -f $guid)
    $runnerFile = Join-Path $env:TEMP ("jl-trace-agent-run-{0}.ps1" -f $guid)
    Set-Content -LiteralPath $promptFile -Value $prompt -Encoding UTF8

    $agentPath = Escape-SingleQuotes $agent.Source
    $promptEsc = Escape-SingleQuotes $promptFile
    $workspaceEsc = Escape-SingleQuotes $Workspace
    $logEsc = Escape-SingleQuotes $LogPath
    $runnerEsc = Escape-SingleQuotes $runnerFile

    # Runner script avoids nested -Command quoting. Stdin prompt is Windows-safe for size.
    $runnerLines = @(
        "Set-Location -LiteralPath '$workspaceEsc'"
        "`$ErrorActionPreference = 'Continue'"
        "`$agentArgs = @('-p', '--trust', '--workspace', '$workspaceEsc', '--output-format', 'text')"
    )
    if ($AskOnly) {
        $runnerLines += "`$agentArgs += @('--mode', 'ask')"
    } else {
        $runnerLines += "`$agentArgs += '--force'"
    }
    $runnerLines += @(
        "try {"
        "  Get-Content -LiteralPath '$promptEsc' -Raw | & '$agentPath' @agentArgs *>> '$logEsc'"
        "} finally {"
        "  Remove-Item -LiteralPath '$promptEsc' -Force -ErrorAction SilentlyContinue"
        "  Remove-Item -LiteralPath '$runnerEsc' -Force -ErrorAction SilentlyContinue"
        "}"
    )
    Set-Content -LiteralPath $runnerFile -Value ($runnerLines -join "`n") -Encoding UTF8

    try {
        $header = @(
            "==== JustLevel Trace agent handoff $(Get-Date -Format o) ===="
            "agent: $($agent.Source)"
            "workspace: $Workspace"
            "dump: $DumpPath"
            "askOnly: $AskOnly"
            ""
        ) -join "`n"
        Add-Content -LiteralPath $LogPath -Value $header -Encoding UTF8

        $argList = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$runnerFile`""
        Start-Process -FilePath "powershell.exe" -ArgumentList $argList -WorkingDirectory $Workspace -WindowStyle Hidden | Out-Null

        return @{
            Ok     = $true
            Reason = "started $($agent.Name) (log $LogPath)"
        }
    } catch {
        Remove-Item -LiteralPath $promptFile -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $runnerFile -Force -ErrorAction SilentlyContinue
        return @{
            Ok     = $false
            Reason = $_.Exception.Message
        }
    }
}

function Update-GitHubHandoff {
    param(
        [string]$RepoName,
        [string]$DumpText,
        [hashtable]$Meta,
        [string]$LocalPath
    )
    $gh = Get-Command gh -ErrorAction SilentlyContinue
    if (-not $gh) {
        throw "gh not on PATH (optional -GitHub handoff requires the GitHub CLI)."
    }

    $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"
    $samples = $Meta.SampleCount
    $overs = $Meta.OverrunCount
    $ver = $Meta.Version
    if (-not $ver) { $ver = "?" }

    # Build with single-quoted lines (no @" here-string): PS 5.1 treats markdown | as pipelines
    # if a here-string opener is lost to encoding / quote issues.
    $tick = [char]96
    $codeLocal = "$tick$tick$LocalPath$tick$tick"
    $codeSv = "$tick$tick$($Meta.SourcePath)$tick$tick"
    $header = @(
        '<!-- justlevel-trace-handoff -->'
        "**Auto Trace handoff** (Windows) - $stamp"
        ''
        '| Field | Value |'
        '| --- | --- |'
        "| Addon | $ver |"
        "| Samples | $samples |"
        "| Over budget | $overs |"
        "| Local file | $codeLocal |"
        "| Source SV | $codeSv |"
        ''
        'Agents: read the dump below (or the local latest.txt). Open a ready-for-review performance PR with a TOC patch bump when hotspots warrant it. Do not merge.'
        ''
        '---'
        ''
    ) -join "`n"

    # Single-quoted fences: in "..." a trailing ` before " escapes the closer (PS 5.1 parse break).
    $fence = '```'
    $body = $header + $fence + "text`n" + $DumpText + "`n" + $fence
    $maxBody = 60000
    if ($body.Length -gt $maxBody) {
        $gistFile = [System.IO.Path]::GetTempFileName() + '-justlevel-trace.txt'
        Set-Content -LiteralPath $gistFile -Value $DumpText -Encoding UTF8
        $gistUrl = & gh gist create --desc "JustLevel Trace handoff $stamp" $gistFile 2>$null
        Remove-Item -LiteralPath $gistFile -Force -ErrorAction SilentlyContinue
        if (-not $gistUrl) {
            throw "Trace dump exceeds GitHub issue size and gist create failed."
        }
        $body = $header + "Dump is large; full text: $gistUrl`n"
    }

    $existingJson = & gh issue list --repo $RepoName --label "trace-handoff" --state open --json number,title,body --limit 5 2>$null
    $existingNum = $null
    if ($existingJson) {
        $issues = @($existingJson | ConvertFrom-Json)
        foreach ($issue in $issues) {
            if ($issue.title -eq "JustLevel Trace handoff (auto)" -or ($issue.body -match "justlevel-trace-handoff")) {
                $existingNum = $issue.number
                break
            }
        }
        if (-not $existingNum -and $issues.Length -gt 0) {
            $existingNum = $issues[0].number
        }
    }

    if ($existingNum) {
        $tmp = [System.IO.Path]::GetTempFileName()
        Set-Content -LiteralPath $tmp -Value $body -Encoding UTF8
        & gh issue edit $existingNum --repo $RepoName --body-file $tmp | Out-Null
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        return "https://github.com/$RepoName/issues/$existingNum"
    }

    & gh label create "trace-handoff" --repo $RepoName --description "Auto Trace dump handoff for Cursor agents" --color "0E8A16" 2>$null | Out-Null

    $tmp = [System.IO.Path]::GetTempFileName()
    Set-Content -LiteralPath $tmp -Value $body -Encoding UTF8
    $created = & gh issue create --repo $RepoName --title "JustLevel Trace handoff (auto)" --label "trace-handoff" --body-file $tmp
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    return "$created"
}

# --- main ---
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent (Split-Path -Parent $here)

if (-not $SavedVariablesPath) {
    if ($env:JL_TRACE_SV) {
        $SavedVariablesPath = $env:JL_TRACE_SV
    } else {
        $SavedVariablesPath = Get-DefaultSvPath
    }
}
# Catch truncated / mis-bound paths (e.g. unquoted spaces via Start-Process).
if ($SavedVariablesPath -notmatch '(?i)(?:^|[/\\])JustLevelTrace\.lua$') {
    throw "SavedVariablesPath must end with JustLevelTrace.lua (got: $SavedVariablesPath). If the path has spaces, quote -SavedVariablesPath."
}
if (-not $OutDir) {
    if ($env:JL_TRACE_OUT) {
        $OutDir = $env:JL_TRACE_OUT
    } else {
        $OutDir = Join-Path $env:LOCALAPPDATA "JustLevel\traces"
    }
}
if (-not $CheckoutTraceDir) {
    if ($env:JL_TRACE_CHECKOUT) {
        $CheckoutTraceDir = $env:JL_TRACE_CHECKOUT
    } else {
        $CheckoutTraceDir = Join-Path $repoRoot "traces"
    }
}

if ($env:JL_TRACE_NO_AGENT -eq "1") { $NoAgent = $true }
if ($env:JL_TRACE_OPEN_CURSOR -eq "1") { $OpenInCursor = $true }
if ($env:JL_TRACE_AGENT_ASK -eq "1") { $AgentAsk = $true }

$parsed = Get-TraceTextFromSv -Path $SavedVariablesPath
$parsed.SourcePath = $SavedVariablesPath

if ($parsed.Empty) {
    Write-Info "No Trace text in $SavedVariablesPath ($($parsed.Reason)). Nothing to hand off."
    exit 0
}

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$latestPath = Join-Path $OutDir "latest.txt"
$hash = Get-ContentHash $parsed.Text
$statePath = Join-Path $OutDir "last-hash.txt"
if (Test-Path -LiteralPath $statePath) {
    $prev = (Get-Content -LiteralPath $statePath -Raw).Trim()
    if ($prev -eq $hash) {
        Write-Info "Trace dump unchanged (hash $hash). Skipping handoff."
        exit 0
    }
}

$stampName = Get-Date -Format "yyyyMMdd-HHmmss"
$archivePath = Join-Path $OutDir "trace-$stampName.txt"
Set-Content -LiteralPath $latestPath -Value $parsed.Text -Encoding UTF8
Set-Content -LiteralPath $archivePath -Value $parsed.Text -Encoding UTF8
Set-Content -LiteralPath $statePath -Value $hash -Encoding ASCII

$mirrorPath = $null
try {
    New-Item -ItemType Directory -Path $CheckoutTraceDir -Force | Out-Null
    $mirrorPath = Join-Path $CheckoutTraceDir "latest.txt"
    Set-Content -LiteralPath $mirrorPath -Value $parsed.Text -Encoding UTF8
    $pointer = @(
        'JustLevel Trace handoff (Cursor Agent CLI)'
        ''
        "1. Local dump: $latestPath"
        "2. Checkout mirror (gitignored): $mirrorPath"
        '3. Default: exporter auto-sends via agent -p --force --trust --workspace (stdin prompt).'
        '4. Backup: clipboard has the dump; attach latest.txt only if agent CLI is missing.'
        '5. Opt-in open file in Desktop: Export/Watch -OpenInCursor'
        ''
        'Install once: irm ''https://cursor.com/install?win32=true'' | iex ; agent login'
        'Watcher writes these after /jl trace copy + /reload. No gh required.'
    ) -join "`n"
    Set-Content -LiteralPath (Join-Path $OutDir "CURSOR_HANDOFF.txt") -Value $pointer -Encoding UTF8
    Set-Content -LiteralPath (Join-Path $CheckoutTraceDir "CURSOR_HANDOFF.txt") -Value $pointer -Encoding UTF8
} catch {
    Write-Warning "Checkout mirror skipped: $($_.Exception.Message)"
}

$clipOk = Set-ClipboardText $parsed.Text

$agentResult = $null
$agentOk = $false
if (-not $NoAgent) {
    $dumpForAgent = $latestPath
    if ($mirrorPath -and (Test-Path -LiteralPath $mirrorPath)) {
        $dumpForAgent = $mirrorPath
    }
    $agentLog = Join-Path $OutDir "agent-last.log"
    $agentResult = Start-CursorAgentHandoff -DumpPath $dumpForAgent -Workspace $repoRoot -LogPath $agentLog -AskOnly:$AgentAsk
    $agentOk = [bool]$agentResult.Ok
    if (-not $agentOk) {
        Write-Warning "Cursor Agent auto-send skipped: $($agentResult.Reason)"
    }
}

$opened = $false
if ($OpenInCursor) {
    $opened = Open-CursorHandoff $latestPath
}

$issueUrl = $null
if ($GitHub) {
    try {
        $issueUrl = Update-GitHubHandoff -RepoName $Repo -DumpText $parsed.Text -Meta $parsed -LocalPath $latestPath
    } catch {
        Write-Warning "Optional GitHub handoff failed: $($_.Exception.Message)"
    }
}

$summary = "Trace dump written to $latestPath"
if ($mirrorPath) {
    $summary = "$summary | mirrored $mirrorPath"
}
if ($agentOk) {
    $summary = "$summary | agent auto-send $($agentResult.Reason)"
} elseif (-not $NoAgent) {
    $summary = "$summary | agent not started"
}
if ($opened) {
    $summary = "$summary | opened in Cursor Desktop"
}
if ($issueUrl) {
    $summary = "$summary | issue $issueUrl"
}
if ($clipOk) {
    $summary = "$summary | clipboard set"
}
Write-Info $summary

if ($agentOk) {
    $toastBody = "Sent to Cursor Agent CLI (see agent-last.log)"
} elseif ($NoAgent) {
    $toastBody = "latest.txt ready (agent auto-send disabled)"
} else {
    $toastBody = "Install agent CLI then re-export, or paste clipboard"
}
if ($issueUrl) {
    $toastBody = "$toastBody | GitHub issue refreshed"
}
Show-Toast -Title "JustLevel Trace ready" -Body $toastBody
exit 0
