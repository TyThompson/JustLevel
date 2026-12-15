#!/usr/bin/env python3
"""Fixture checks for JustLevelTrace.lua text extraction (mirrors Export-JustLevelTrace.ps1)."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / "fixtures" / "JustLevelTrace.lua"

TEXT_RE = re.compile(r'(?:\["text"\]|\btext)\s*=\s*"((?:\\.|[^"\\])*)"', re.S)
NUM_RE = re.compile(r'(?:\["{name}"\]|\b{name})\s*=\s*(-?\d+(?:\.\d+)?)')
STR_RE = re.compile(r'(?:\["{name}"\]|\b{name})\s*=\s*"((?:\\.|[^"\\])*)"')


def unescape_lua(s: str) -> str:
    out = []
    i = 0
    while i < len(s):
        if s[i] == "\\" and i + 1 < len(s):
            n = s[i + 1]
            out.append(
                {
                    "n": "\n",
                    "r": "\r",
                    "t": "\t",
                    "\\": "\\",
                    '"': '"',
                    "'": "'",
                }.get(n, n)
            )
            i += 2
            continue
        out.append(s[i])
        i += 1
    return "".join(out)


def extract(raw: str) -> dict:
    m = TEXT_RE.search(raw)
    if not m:
        return {"text": "", "empty": True}
    text = unescape_lua(m.group(1))

    def num(name: str):
        pm = re.search(NUM_RE.pattern.format(name=name), raw)
        return float(pm.group(1)) if pm else None

    def strn(name: str):
        pm = re.search(STR_RE.pattern.format(name=name), raw)
        return unescape_lua(pm.group(1)) if pm else None

    return {
        "text": text,
        "empty": not text.strip(),
        "sampleCount": num("sampleCount"),
        "overrunCount": num("overrunCount"),
        "exportedAt": num("exportedAt"),
        "version": strn("version"),
    }


def main() -> int:
    raw = FIXTURE.read_text(encoding="utf-8")
    got = extract(raw)
    assert not got["empty"], "fixture text should be non-empty"
    assert got["version"] == "1.1.22"
    assert got["sampleCount"] == 3
    assert got["overrunCount"] == 2
    assert got["text"].startswith("JustLevel trace")
    assert "checking pickups" in got["text"]
    assert "\n" in got["text"]
    # Escaped quotes round-trip
    escaped = raw.replace(
        '["text"] = "JustLevel trace\\n',
        '["text"] = "He said \\"hi\\"\\nJustLevel trace\\n',
        1,
    )
    quoted = extract(escaped)
    assert 'He said "hi"' in quoted["text"]
    print("ok: tools/trace-handoff fixture extract")
    return 0


if __name__ == "__main__":
    sys.exit(main())
