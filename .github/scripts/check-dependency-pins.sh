#!/usr/bin/env bash
# Compare .github/dependency-pins.json to upstream GitHub releases.
# Writes machine-readable outputs under $GITHUB_OUTPUT (when set) and a human
# summary to stdout. Optionally rewrites pins when APPLY=1 and upstream moved.
#
# Exit codes:
#   0 — pins current (or updated when APPLY=1) and contract check passed
#   1 — hard failure (network, parse, contract break, missing tools)
#   2 — upstream moved; pins not applied (caller should open a PR / issue)

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PINS_FILE="${PINS_FILE:-$ROOT/.github/dependency-pins.json}"
APPLY="${APPLY:-0}"
FORCE="${FORCE:-0}"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "error: missing required tool: $1" >&2
    exit 1
  }
}

need curl
need python3

if [[ ! -f "$PINS_FILE" ]]; then
  echo "error: pins file not found: $PINS_FILE" >&2
  exit 1
fi

AUTH_HEADER=()
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  AUTH_HEADER=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

api_get() {
  local url="$1"
  curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "${AUTH_HEADER[@]}" \
    "$url"
}

resolve_tag_commit() {
  local repo="$1" tag="$2"
  local ref object_type object_sha
  ref="$(api_get "https://api.github.com/repos/${repo}/git/ref/tags/${tag}")"
  object_type="$(printf '%s' "$ref" | python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["type"])')"
  object_sha="$(printf '%s' "$ref" | python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["sha"])')"
  if [[ "$object_type" == "commit" ]]; then
    printf '%s\n' "$object_sha"
    return
  fi
  api_get "https://api.github.com/repos/${repo}/git/tags/${object_sha}" \
    | python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["sha"])'
}

latest_release() {
  local repo="$1"
  # releases/latest skips drafts and prereleases
  api_get "https://api.github.com/repos/${repo}/releases/latest"
}

check_questiedb_contract() {
  local repo="$1" sha="$2" want_contract="$3" config_path="$4"
  local raw
  raw="$(api_get "https://raw.githubusercontent.com/${repo}/${sha}/${config_path}")"
  printf '%s' "$raw" | python3 -c '
import re, sys
want = int(sys.argv[1])
text = sys.stdin.read()

def grab(name):
    m = re.search(r"config\.%s\s*=\s*(\d+)" % name, text)
    if not m:
        print("error: could not find config.%s in QuestieDB config" % name, file=sys.stderr)
        sys.exit(1)
    return int(m.group(1))

contract = grab("contractVersion")
min_supported = grab("minSupportedContract")
planned = grab("plannedMinSupportedContract")
print("questiedb_contract=%s" % contract)
print("questiedb_min_supported=%s" % min_supported)
print("questiedb_planned_min=%s" % planned)
ok = min_supported <= want <= contract
print("contract_ok=%s" % ("true" if ok else "false"))
if not ok:
    print(
        "error: JustLevel GetLibQuestieDB(%s) is outside [%s, %s] at this QuestieDB pin"
        % (want, min_supported, contract),
        file=sys.stderr,
    )
    sys.exit(1)
if want < planned:
    print(
        "warning: JustLevel contract %s is below plannedMinSupportedContract=%s; "
        "players may see a deprecation warning" % (want, planned),
        file=sys.stderr,
    )
' "$want_contract"
}

JL_CONTRACT="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["justlevel_contract"])' "$PINS_FILE")"
mapfile -t WATCH_IDS < <(python3 -c '
import json, sys
for d in json.load(open(sys.argv[1]))["deps"]:
    if d.get("watch") == "latest_release":
        print(d["id"])
' "$PINS_FILE")

CHANGED=0
CONTRACT_OK=true
SUMMARY_LINES=()

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT
cp "$PINS_FILE" "$TMPDIR/pins.json"

for id in "${WATCH_IDS[@]}"; do
  DEP_REPO="$(python3 -c 'import json,sys; deps=json.load(open(sys.argv[1]))["deps"]; print(next(d["repo"] for d in deps if d["id"]==sys.argv[2]))' "$TMPDIR/pins.json" "$id")"
  DEP_TAG="$(python3 -c 'import json,sys; deps=json.load(open(sys.argv[1]))["deps"]; print(next(d.get("tag","") for d in deps if d["id"]==sys.argv[2]))' "$TMPDIR/pins.json" "$id")"
  DEP_SHA="$(python3 -c 'import json,sys; deps=json.load(open(sys.argv[1]))["deps"]; print(next(d.get("sha","") for d in deps if d["id"]==sys.argv[2]))' "$TMPDIR/pins.json" "$id")"
  DEP_NAME="$(python3 -c 'import json,sys; deps=json.load(open(sys.argv[1]))["deps"]; d=next(x for x in deps if x["id"]==sys.argv[2]); print(d.get("name", d["id"]))' "$TMPDIR/pins.json" "$id")"
  DEP_CONTRACT_CONFIG="$(python3 -c 'import json,sys; deps=json.load(open(sys.argv[1]))["deps"]; print(next(d.get("contract_config","") for d in deps if d["id"]==sys.argv[2]))' "$TMPDIR/pins.json" "$id")"

  echo "::group::Check ${DEP_NAME} (${DEP_REPO})"
  release_json="$(latest_release "$DEP_REPO")"
  new_tag="$(printf '%s' "$release_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  new_sha="$(resolve_tag_commit "$DEP_REPO" "$new_tag")"
  echo "pinned: ${DEP_TAG} @ ${DEP_SHA}"
  echo "latest: ${new_tag} @ ${new_sha}"

  if [[ "$FORCE" == "1" || "$new_tag" != "$DEP_TAG" || "$new_sha" != "$DEP_SHA" ]]; then
    CHANGED=1
    SUMMARY_LINES+=("- **${DEP_NAME}**: \`${DEP_TAG}\` → \`${new_tag}\` (\`${DEP_SHA:0:7}\` → \`${new_sha:0:7}\`)")
    python3 -c '
import json, sys
path, dep_id, tag, sha = sys.argv[1:5]
data = json.load(open(path, encoding="utf-8"))
for dep in data["deps"]:
    if dep["id"] == dep_id:
        dep["tag"] = tag
        dep["sha"] = sha
        break
else:
    raise SystemExit("unknown dep id: %s" % dep_id)
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
' "$TMPDIR/pins.json" "$id" "$new_tag" "$new_sha"
  else
    SUMMARY_LINES+=("- **${DEP_NAME}**: unchanged at \`${DEP_TAG}\`")
  fi

  if [[ -n "$DEP_CONTRACT_CONFIG" ]]; then
    if ! contract_out="$(check_questiedb_contract "$DEP_REPO" "$new_sha" "$JL_CONTRACT" "$DEP_CONTRACT_CONFIG")"; then
      CONTRACT_OK=false
      SUMMARY_LINES+=("  - contract check **FAILED** for JustLevel contract ${JL_CONTRACT}")
    else
      echo "$contract_out"
      SUMMARY_LINES+=("  - GetLibQuestieDB(${JL_CONTRACT}) still supported")
    fi
  fi
  echo "::endgroup::"
done

SUMMARY="$(printf '%s\n' "${SUMMARY_LINES[@]}")"
echo "Dependency watch summary:"
echo "$SUMMARY"

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    if [[ "$CHANGED" -eq 1 ]]; then
      echo "changed=true"
    else
      echo "changed=false"
    fi
    echo "contract_ok=${CONTRACT_OK}"
    echo "summary<<EOF"
    echo "$SUMMARY"
    echo "EOF"
  } >>"$GITHUB_OUTPUT"
fi

if [[ "$CHANGED" -eq 1 && "$APPLY" == "1" ]]; then
  cp "$TMPDIR/pins.json" "$PINS_FILE"
  echo "updated pins written to $PINS_FILE"
fi

if [[ "$CONTRACT_OK" != "true" ]]; then
  exit 1
fi

if [[ "$CHANGED" -eq 1 && "$APPLY" != "1" ]]; then
  exit 2
fi

exit 0
