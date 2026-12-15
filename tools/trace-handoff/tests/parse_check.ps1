# Parse-check Export-JustLevelTrace.ps1 (and sibling watchers).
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

if ($failed -gt 0) { exit 1 }
exit 0
