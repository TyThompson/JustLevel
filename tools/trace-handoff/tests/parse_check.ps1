﻿# Parse-check Export-JustLevelTrace.ps1 (and sibling watchers).
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$files = @(
    (Join-Path $root "Export-JustLevelTrace.ps1"),
    (Join-Path $root "Watch-JustLevelTrace.ps1"),
    (Join-Path $root "Register-JustLevelTraceWatch.ps1")
)
$failed = 0
foreach ($f in $files) {
    $tokens = $null
    $errs = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$tokens, [ref]$errs)
    $name = Split-Path -Leaf $f
    if ($errs -and $errs.Count -gt 0) {
        Write-Host "FAIL $name ($($errs.Count) errors)"
        foreach ($e in $errs) {
            Write-Host ("  L{0} C{1}: {2}" -f $e.Extent.StartLineNumber, $e.Extent.StartColumnNumber, $e.Message)
        }
        $failed++
    } else {
        Write-Host "OK   $name"
    }
}

# Regression: the old fence form must not parse.
$broken = '$body = $header + "```text`n" + $DumpText + "`n```"'
$tokens = $null
$errs = $null
$null = [System.Management.Automation.Language.Parser]::ParseInput($broken, [ref]$tokens, [ref]$errs)
if (-not $errs -or $errs.Count -eq 0) {
    Write-Host "FAIL expected broken fence form to produce parse errors"
    $failed++
} else {
    Write-Host "OK   broken fence form still rejected ($($errs.Count) errors)"
}

$export = Join-Path $root "Export-JustLevelTrace.ps1"
$exportText = Get-Content -LiteralPath $export -Raw
if ($exportText -match '\$header\s*=\s*@"') {
    Write-Host "FAIL Export still uses expandable `$header here-string"
    $failed++
} else {
    Write-Host "OK   Export has no expandable `$header here-string"
}
if ($exportText -match '\$pointer\s*=\s*@"') {
    Write-Host "FAIL Export still uses expandable `$pointer here-string"
    $failed++
} else {
    Write-Host "OK   Export has no expandable `$pointer here-string"
}

$bytes = [System.IO.File]::ReadAllBytes($export)
$hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
if (-not $hasBom) {
    Write-Host "FAIL Export missing UTF-8 BOM (needed for Windows PowerShell 5.1)"
    $failed++
} else {
    Write-Host "OK   Export has UTF-8 BOM"
}

$watch = Join-Path $root "Watch-JustLevelTrace.ps1"
$watchText = Get-Content -LiteralPath $watch -Raw
# Regression: unquoted -SavedVariablesPath $Path truncates at spaces under Start-Process.
if ($watchText -match '-SavedVariablesPath",\s*\$Path\b') {
    Write-Host "FAIL Watch passes -SavedVariablesPath without quoting (spaces truncate)"
    $failed++
} elseif ($watchText -notmatch '-SavedVariablesPath `"\$Path`"') {
    Write-Host "FAIL Watch missing quoted -SavedVariablesPath for Start-Process"
    $failed++
} else {
    Write-Host "OK   Watch quotes -SavedVariablesPath for Start-Process"
}

if ($exportText -notmatch 'must end with JustLevelTrace\.lua') {
    Write-Host "FAIL Export missing SavedVariablesPath leaf harden"
    $failed++
} else {
    Write-Host "OK   Export hardens SavedVariablesPath leaf"
}


if ($exportText -notmatch 'function Start-CursorAgentHandoff') {
    Write-Host "FAIL Export missing Start-CursorAgentHandoff"
    $failed++
} else {
    Write-Host "OK   Export has Start-CursorAgentHandoff"
}

if ($exportText -notmatch 'Find-CursorAgentCommand') {
    Write-Host "FAIL Export missing Find-CursorAgentCommand"
    $failed++
} else {
    Write-Host "OK   Export has Find-CursorAgentCommand"
}

if ($exportText -notmatch '\[switch\]\$NoAgent') {
    Write-Host "FAIL Export missing -NoAgent switch"
    $failed++
} else {
    Write-Host "OK   Export has -NoAgent"
}

if ($exportText -notmatch '\[switch\]\$OpenInCursor') {
    Write-Host "FAIL Export missing -OpenInCursor switch"
    $failed++
} else {
    Write-Host "OK   Export has -OpenInCursor"
}

# Default must not always open Desktop; Open-CursorHandoff only when -OpenInCursor.
if ($exportText -match '\$opened = Open-CursorHandoff \$latestPath\s*\r?\n\s*\$issueUrl') {
    Write-Host "FAIL Export still opens Cursor Desktop unconditionally"
    $failed++
} elseif ($exportText -notmatch 'if \(\$OpenInCursor\)') {
    Write-Host "FAIL Export missing OpenInCursor gate around Open-CursorHandoff"
    $failed++
} else {
    Write-Host "OK   Export gates Open-CursorHandoff behind -OpenInCursor"
}

if ($exportText -notmatch 'agent -p|--force|--trust|--workspace') {
    Write-Host "FAIL Export missing agent -p/--force/--trust/--workspace handoff"
    $failed++
} else {
    Write-Host "OK   Export uses agent CLI flags"
}

if ($watchText -notmatch '\$NoAgent') {
    Write-Host "FAIL Watch missing -NoAgent passthrough"
    $failed++
} else {
    Write-Host "OK   Watch passes -NoAgent"
}

$reg = Join-Path $root "Register-JustLevelTraceWatch.ps1"
$regText = Get-Content -LiteralPath $reg -Raw
if ($regText -notmatch '\$NoAgent') {
    Write-Host "FAIL Register missing -NoAgent passthrough"
    $failed++
} else {
    Write-Host "OK   Register passes -NoAgent"
}

if ($failed -gt 0) { exit 1 }
exit 0
