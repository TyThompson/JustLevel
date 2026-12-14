#!/usr/bin/env bash
set -euo pipefail

echo "token_set=$([ -n "${CF_API_TOKEN:-}" ] && echo yes || echo no)"
echo "key_set=$([ -n "${CF_API_KEY:-}" ] && echo yes || echo no)"

probe_list() {
  local label="$1"
  local token="$2"
  echo "=== list with ${label} ==="
  local code
  code=$(curl -sS -o /tmp/cf.json -w "%{http_code}" \
    -H "x-api-token: ${token}" \
    -H "Accept: application/json" \
    "https://wow.curseforge.com/api/projects/1860282/files?pageSize=20&index=0" || true)
  echo "HTTP ${code}"
  head -c 4000 /tmp/cf.json
  echo
}

if [ -n "${CF_API_TOKEN:-}" ]; then
  probe_list CF_API_TOKEN "$CF_API_TOKEN"
fi
if [ -n "${CF_API_KEY:-}" ]; then
  probe_list CF_API_KEY "$CF_API_KEY"
fi

echo "=== reupload probe ==="
curl -sSL -o /tmp/jl.zip \
  "https://github.com/TyThompson/JustLevel/releases/download/1-1-16-release/JustLevel-1-1-16-release-forever.zip"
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
META=$(python3 -c "import json; print(json.dumps({'displayName':'1-1-16-release-forever','gameVersions':[int('${GVID}')],'releaseType':'release','changelog':'verify upload','changelogType':'text'}))")
echo "metadata=${META}"

code=$(curl -sS -o /tmp/upload.json -w "%{http_code}" \
  -H "x-api-token: ${CF_API_TOKEN}" \
  -F "metadata=${META}" \
  -F "file=@/tmp/jl.zip;filename=JustLevel-1-1-16-release-forever.zip" \
  "https://wow.curseforge.com/api/projects/1860282/upload-file" || true)
echo "upload HTTP ${code}"
cat /tmp/upload.json
echo
