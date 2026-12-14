#!/usr/bin/env bash
# Temporary: upload 1.1.17 zip via authors API and dump the response (do not keep).
set -euo pipefail

echo "token_set=$([ -n "${CF_API_TOKEN:-}" ] && echo yes || echo no)"

curl -sSL -o /tmp/jl.zip \
  "https://github.com/TyThompson/JustLevel/releases/download/1-1-17-release/JustLevel-1-1-17-release-forever.zip"
ls -la /tmp/jl.zip

curl -sS -H "x-api-token: ${CF_API_TOKEN}" \
  "https://wow.curseforge.com/api/game/wow/versions" -o /tmp/versions.json

python3 <<'PY'
import json
vs = json.load(open("/tmp/versions.json"))
if isinstance(vs, dict) and "errorMessage" in vs:
    print("versions error", vs)
    raise SystemExit(1)
matches = [v for v in vs if v.get("gameVersionTypeID") == 88568 and v.get("name") == "1.60.1"]
print("matches", matches[:3])
if not matches:
    raise SystemExit("no forever 1.60.1 game version")
open("/tmp/gvid.txt", "w").write(str(matches[0]["id"]))
PY

GVID=$(cat /tmp/gvid.txt)
echo "gameVersionId=${GVID}"
META=$(python3 -c "import json; print(json.dumps({'displayName':'1-1-17-release-forever','gameVersions':[int('${GVID}')],'releaseType':'release','changelog':'Debounce Quest Pane resize layout (1.1.17).','changelogType':'text'}))")
echo "metadata=${META}"

code=$(curl -sS -o /tmp/upload.json -w "%{http_code}" \
  -H "x-api-token: ${CF_API_TOKEN}" \
  -F "metadata=${META}" \
  -F "file=@/tmp/jl.zip;filename=JustLevel-1-1-17-release-forever.zip" \
  "https://wow.curseforge.com/api/projects/1860282/upload-file" || true)
echo "upload HTTP ${code}"
echo "upload body:"
cat /tmp/upload.json
echo

# Public listing check
echo "=== public files (top 5) ==="
curl -sS "https://www.curseforge.com/api/v1/mods/1860282/files?pageSize=5&index=0&sortBy=dateCreated&sortOrder=desc" \
  -H "Accept: application/json" | head -c 4000
echo
