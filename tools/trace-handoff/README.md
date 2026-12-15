# JustLevel Trace handoff (Windows)

WoW cannot upload from the addon. This folder is the **outside-client** loop for Cursor:

1. Trace session writes `JustLevelTraceDB` (companion addon → separate SV file).
2. `/jl trace copy` (or logout) flushes; **`/reload` or logout** writes  
   `E:\World of Warcraft\_forever_\WTF\Account\<Account>\SavedVariables\JustLevelTrace.lua`.
3. `Watch-JustLevelTrace.ps1` notices the file change, extracts `JustLevelTraceDB.text`, and:
   - writes `%LOCALAPPDATA%\JustLevel\traces\latest.txt` (+ a timestamped archive)
   - mirrors the same text to `<checkout>\traces\latest.txt` (gitignored)
   - copies the dump to the clipboard and shows a toast
   - **auto-sends** into the Cursor Agent CLI (`agent -p --force --trust --workspace`) when `agent` / `cursor-agent` is on PATH
   - does **not** open the dump file in Cursor Desktop unless you pass `-OpenInCursor`

**Default is Cursor-only.** No `gh` CLI and no GitHub issues.

Desktop `cursor path\to\latest.txt` only opens a buffer — it cannot inject + send a Composer chat. Deeplinks prefills only and have a 10k URL cap. Headless Agent CLI is the zero-touch path on Windows.

## One-time setup

### 1) Cursor Agent CLI (required for auto-send)

In PowerShell:

```powershell
irm 'https://cursor.com/install?win32=true' | iex
agent --version
agent login
```

### 2) Trace watcher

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

## Play loop (zero-touch)

1. Options → Debug → **Trace session** (or `/jl trace on`).
2. Play.
3. `/jl trace copy` (opens the copy window; also flushes memory).
4. `/reload` or logout so the SV file hits disk.
5. Watcher exports → toast → **Agent CLI starts** with a prompt that points at `traces\latest.txt`.
6. You do nothing else. Log: `%LOCALAPPDATA%\JustLevel\traces\agent-last.log`.

## Switches

| Switch | Meaning |
| --- | --- |
| `-NoAgent` | Skip Agent CLI auto-send (clipboard / latest.txt only) |
| `-OpenInCursor` | Also open `latest.txt` in Cursor Desktop (`cursor` CLI) |
| `-AgentAsk` | Auto-send in ask mode (propose only; no `--force` edits) |
| `-GitHub` | Optional rolling GitHub issue (needs `gh`) |

Same switches work on `Register-JustLevelTraceWatch.ps1`, `Watch-JustLevelTrace.ps1`, and `Export-JustLevelTrace.ps1`.

## Env overrides

| Variable | Meaning |
| --- | --- |
| `JL_TRACE_SV` | Full path to `JustLevelTrace.lua` |
| `JL_TRACE_OUT` | Output directory (default `%LOCALAPPDATA%\JustLevel\traces`) |
| `JL_TRACE_CHECKOUT` | Checkout mirror dir (default `<repo>\traces`) |
| `JL_TRACE_NO_AGENT=1` | Same as `-NoAgent` |
| `JL_TRACE_OPEN_CURSOR=1` | Same as `-OpenInCursor` |
| `JL_TRACE_AGENT_ASK=1` | Same as `-AgentAsk` |

## Optional GitHub issue

Only if you install `gh` and want a rolling issue:

```powershell
.\Watch-JustLevelTrace.ps1 -GitHub
# or
.\Export-JustLevelTrace.ps1 -GitHub
.\Register-JustLevelTraceWatch.ps1 -GitHub
```

## Unregister

```powershell
.\Register-JustLevelTraceWatch.ps1 -Unregister
```

## Packaging

Listed in `.pkgmeta` `ignore` so CurseForge zips do not ship these scripts. `traces/` is gitignored.
