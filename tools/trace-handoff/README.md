# JustLevel Trace handoff (Ty-AMD)

WoW cannot upload from the addon. This folder is the **outside-client** loop:

1. Trace session writes `JustLevelTraceDB` (companion addon → separate SV file).
2. `/jl trace copy` (or logout) flushes; **`/reload` or logout** writes  
   `E:\World of Warcraft\_forever_\WTF\Account\<Account>\SavedVariables\JustLevelTrace.lua`.
3. `Watch-JustLevelTrace.ps1` notices the file change, extracts `JustLevelTraceDB.text`, and:
   - writes `%LOCALAPPDATA%\JustLevel\traces\latest.txt` (+ a timestamped archive)
   - updates one rolling GitHub issue labeled `trace-handoff` (when `gh` is logged in)
   - copies the dump to the clipboard and shows a toast

Cursor Project agents open that issue (or the local `latest.txt` Ty @-mentions / drops into chat).

## Turn it on (once)

In PowerShell on Ty-AMD, from this checkout (symlink or copy of `tools\trace-handoff` is fine):

```powershell
cd E:\WoWAddons\JustLevel\tools\trace-handoff   # or wherever this repo lives
# Optional: local files only
# .\Register-JustLevelTraceWatch.ps1 -NoGitHub
.\Register-JustLevelTraceWatch.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Watch-JustLevelTrace.ps1
```

`Register-JustLevelTraceWatch.ps1` adds a **Startup** shortcut so the watcher comes back after sign-in. It is machine-local — not a git hook and not part of CurseForge packaging.

One-shot without watching:

```powershell
.\Export-JustLevelTrace.ps1
# or
.\Export-JustLevelTrace.ps1 -SavedVariablesPath "E:\World of Warcraft\_forever_\WTF\Account\139543#3\SavedVariables\JustLevelTrace.lua"
```

## Play loop

1. Options → Debug → **Trace session** (or `/jl trace on`).
2. Play.
3. `/jl trace copy` (opens the copy window; also flushes memory).
4. `/reload` or logout so the SV file hits disk.
5. Watcher exports → check toast / `%LOCALAPPDATA%\JustLevel\traces\latest.txt` / GitHub issue **JustLevel Trace handoff (auto)**.

## Env overrides

| Variable | Meaning |
| --- | --- |
| `JL_TRACE_SV` | Full path to `JustLevelTrace.lua` |
| `JL_TRACE_OUT` | Output directory (default `%LOCALAPPDATA%\JustLevel\traces`) |

## Unregister

```powershell
.\Register-JustLevelTraceWatch.ps1 -Unregister
```

## Packaging

Listed in `.pkgmeta` `ignore` so CurseForge zips do not ship these scripts.
