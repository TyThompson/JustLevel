# JustLevel Trace handoff (Windows)

WoW cannot upload from the addon. This folder is the **outside-client** loop for Cursor:

1. Trace session writes `JustLevelTraceDB` (companion addon → separate SV file).
2. `/jl trace copy` (or logout) flushes; **`/reload` or logout** writes  
   `E:\World of Warcraft\_forever_\WTF\Account\<Account>\SavedVariables\JustLevelTrace.lua`.
3. `Watch-JustLevelTrace.ps1` notices the file change, extracts `JustLevelTraceDB.text`, and:
   - writes `%LOCALAPPDATA%\JustLevel\traces\latest.txt` (+ a timestamped archive)
   - mirrors the same text to `<checkout>\traces\latest.txt` (gitignored)
   - copies the dump to the clipboard and shows a toast
   - opens `latest.txt` in Cursor Desktop when the `cursor` CLI is on PATH

**Default is Cursor-only.** No `gh` CLI and no GitHub issues.

## Turn it on (once)

In PowerShell, from this checkout:

```powershell
cd E:\WoWAddons\JustLevel\tools\trace-handoff   # or wherever this repo lives
.\Register-JustLevelTraceWatch.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Watch-JustLevelTrace.ps1
```

`Register-JustLevelTraceWatch.ps1` adds a **Startup** shortcut so the watcher comes back after sign-in. It is machine-local — not a git hook and not part of CurseForge packaging.

`Watch-JustLevelTrace.ps1` stays running if the Account folder or `JustLevelTrace.lua` is missing yet — it polls until they appear (set-and-forget before WoW).

One-shot without watching:

```powershell
.\Export-JustLevelTrace.ps1
# or
.\Export-JustLevelTrace.ps1 -SavedVariablesPath "E:\World of Warcraft\_forever_\WTF\Account\139543#3\SavedVariables\JustLevelTrace.lua"
```

## Play loop (Cursor only)

1. Options → Debug → **Trace session** (or `/jl trace on`).
2. Play.
3. `/jl trace copy` (opens the copy window; also flushes memory).
4. `/reload` or logout so the SV file hits disk.
5. Watcher exports → toast / `%LOCALAPPDATA%\JustLevel\traces\latest.txt`.
6. Hand off to Cursor (one step):
   - **JustLevel workspace in Cursor Desktop:** `@traces/latest.txt` in chat, or
   - **JustLevel Project chat:** attach / drag  
     `%LOCALAPPDATA%\JustLevel\traces\latest.txt`  
     (clipboard already has the dump if you prefer paste).

## Optional GitHub issue

Only if you install `gh` and want a rolling issue:

```powershell
.\Watch-JustLevelTrace.ps1 -GitHub
# or
.\Export-JustLevelTrace.ps1 -GitHub
.\Register-JustLevelTraceWatch.ps1 -GitHub
```

## Env overrides

| Variable | Meaning |
| --- | --- |
| `JL_TRACE_SV` | Full path to `JustLevelTrace.lua` |
| `JL_TRACE_OUT` | Output directory (default `%LOCALAPPDATA%\JustLevel\traces`) |
| `JL_TRACE_CHECKOUT` | Checkout mirror dir (default `<repo>\traces`) |

## Unregister

```powershell
.\Register-JustLevelTraceWatch.ps1 -Unregister
```

## Packaging

Listed in `.pkgmeta` `ignore` so CurseForge zips do not ship these scripts. `traces/` is gitignored.
