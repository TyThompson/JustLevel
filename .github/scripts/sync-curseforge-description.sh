#!/usr/bin/env bash
# Push README.md to the CurseForge project description for JustLevel (1860282).
#
# Official Upload API (CF_API_TOKEN / upload-file) has no description write endpoint
# (CF-I-6366). This script tries the Authors console API that the author site uses:
#   PUT https://authors.curseforge.com/_api/projects/description/{id}
# with X-Api-Token. That path is undocumented for author tokens; if CurseForge
# rejects it, we print paste instructions and exit non-zero only when STRICT=1.
#
# Env:
#   CF_API_TOKEN   required — same author token used by BigWigs packager uploads
#   CF_PROJECT_ID  optional — defaults to X-Curse-Project-ID from JustLevel.toc
#   README_PATH    optional — defaults to README.md
#   STRICT         optional — 1 fail the job when sync is refused (dispatch); 0 soft (release)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
README_PATH="${README_PATH:-$ROOT/README.md}"
STRICT="${STRICT:-0}"
PROJECT_ID="${CF_PROJECT_ID:-}"

if [[ -z "$PROJECT_ID" ]]; then
  PROJECT_ID="$(
    sed -e $'1s/^\xEF\xBB\xBF//' -e $'s/\r//g' "$ROOT/JustLevel.toc" |
      awk -F: '/^## X-Curse-Project-ID:/ { gsub(/[ \t]/, "", $2); print $2; exit }'
  )"
fi

if [[ -z "${CF_API_TOKEN:-}" ]]; then
  echo "::error::CF_API_TOKEN is not set (repo secret used for CurseForge uploads)."
  exit 1
fi
if [[ -z "$PROJECT_ID" ]]; then
  echo "::error::Could not resolve CurseForge project id."
  exit 1
fi
if [[ ! -f "$README_PATH" ]]; then
  echo "::error::Missing description source: $README_PATH"
  exit 1
fi
if [[ ! -s "$README_PATH" ]]; then
  echo "::error::Description source is empty: $README_PATH"
  exit 1
fi

BODY_FILE="$(mktemp)"
RESP_FILE="$(mktemp)"
trap 'rm -f "$BODY_FILE" "$RESP_FILE"' EXIT

# MarkupType.Markdown = 5 (CurseForge for Studios / Authors descriptionType).
python3 -c '
import json, pathlib, sys
readme = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
project_id = int(sys.argv[2])
pathlib.Path(sys.argv[3]).write_text(
    json.dumps({
        "description": readme,
        "descriptionType": 5,
        "id": project_id,
    }),
    encoding="utf-8",
)
' "$README_PATH" "$PROJECT_ID" "$BODY_FILE"

URL="https://authors.curseforge.com/_api/projects/description/${PROJECT_ID}"
echo "Syncing CurseForge project ${PROJECT_ID} description from $(basename "$README_PATH")..."
echo "PUT $URL (descriptionType=Markdown/5)"

HTTP_CODE="$(
  curl -sS -o "$RESP_FILE" -w "%{http_code}" \
    -X PUT "$URL" \
    -H "Accept: application/json" \
    -H "Content-Type: application/json" \
    -H "X-Api-Token: ${CF_API_TOKEN}" \
    --data-binary @"$BODY_FILE"
)"

echo "HTTP $HTTP_CODE"
if [[ -s "$RESP_FILE" ]]; then
  head -c 2000 "$RESP_FILE"
  echo
fi

PASTE_URL="https://authors.curseforge.com/#/projects/${PROJECT_ID}/description"
PAGE_URL="https://www.curseforge.com/wow/addons/justlevel"

if [[ "$HTTP_CODE" =~ ^2 ]]; then
  echo "::notice::CurseForge project description updated from README.md."
  exit 0
fi

echo "::warning::CurseForge description sync failed (HTTP $HTTP_CODE)."
echo "The official Upload API cannot set project descriptions (feature request CF-I-6366)."
echo "Authors console write path above may require a browser session rather than CF_API_TOKEN."
echo "Paste README.md manually at: $PASTE_URL"
echo "Public page: $PAGE_URL"

if [[ "$STRICT" == "1" ]]; then
  exit 1
fi
exit 0
