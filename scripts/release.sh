#!/usr/bin/env bash
# Release a new bhedan-smriti plugin build into this marketplace.
#
# Usage:
#   scripts/release.sh [--dry-run] <plugin.zip> <expected-sha256>
#
# The zip must contain one plugin directory (at the zip root or one directory
# down) with .claude-plugin/plugin.json whose "name" is bhedan-smriti and whose
# "version" is strictly higher than the currently published one. The plugin
# directory is replaced verbatim with the zip's contents. The script validates
# the JSON files, commits locally, and never pushes.

set -euo pipefail

usage() {
  echo "Usage: $0 [--dry-run] <plugin.zip> <expected-sha256>" >&2
  exit 2
}

DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run|-n) DRY_RUN=1; shift ;;
    -h|--help) usage ;;
    --) shift; break ;;
    -*) echo "Unknown option: $1" >&2; usage ;;
    *) break ;;
  esac
done

[[ $# -eq 2 ]] || usage
ZIP=$1
EXPECTED_SHA=$2

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
PLUGIN_DIR="$REPO_ROOT/plugins/bhedan-smriti"
PLUGIN_NAME="bhedan-smriti"
MARKETPLACE_JSON="$REPO_ROOT/.claude-plugin/marketplace.json"

[[ -f "$ZIP" ]] || { echo "ERROR: zip not found: $ZIP" >&2; exit 1; }
[[ -f "$MARKETPLACE_JSON" ]] || { echo "ERROR: marketplace file not found: $MARKETPLACE_JSON" >&2; exit 1; }
[[ -f "$PLUGIN_DIR/.claude-plugin/plugin.json" ]] || {
  echo "ERROR: current plugin.json not found under $PLUGIN_DIR" >&2
  exit 1
}

EXPECTED_SHA=${EXPECTED_SHA,,}
[[ "$EXPECTED_SHA" =~ ^[0-9a-f]{64}$ ]] || {
  echo "ERROR: expected sha256 must be 64 hex characters: $2" >&2
  exit 1
}

ACTUAL_SHA=$(sha256sum "$ZIP" | awk '{print $1}')
if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
  echo "ERROR: sha256 mismatch for $ZIP" >&2
  echo "  expected: $EXPECTED_SHA" >&2
  echo "  actual:   $ACTUAL_SHA" >&2
  exit 1
fi
echo "sha256 verified: $ACTUAL_SHA"

TMP_DIR=$(mktemp -d)
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

if unzip -Z1 "$ZIP" | grep -Eq '(^/|(^|/)\.\.(/|$))'; then
  echo "ERROR: zip contains an absolute or parent-traversing path" >&2
  exit 1
fi

unzip -q "$ZIP" -d "$TMP_DIR/unpacked"

mapfile -t PLUGIN_JSONS < <(find "$TMP_DIR/unpacked" -type f -path '*/.claude-plugin/plugin.json' | sort)
if [[ ${#PLUGIN_JSONS[@]} -ne 1 ]]; then
  echo "ERROR: expected exactly one .claude-plugin/plugin.json in zip, found ${#PLUGIN_JSONS[@]}" >&2
  exit 1
fi

NEW_PLUGIN_JSON=${PLUGIN_JSONS[0]}
NEW_PLUGIN_ROOT=$(dirname "$(dirname "$NEW_PLUGIN_JSON")")

read_json_field() {
  # read_json_field <file> <key>
  python3 -I - "$1" "$2" <<'PY'
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    sys.exit(f"invalid JSON in {sys.argv[1]}: {e}")
value = data.get(sys.argv[2], "")
if not isinstance(value, str):
    sys.exit(f"{sys.argv[2]} in {sys.argv[1]} is not a string")
print(value)
PY
}

NEW_NAME=$(read_json_field "$NEW_PLUGIN_JSON" name)
NEW_VERSION=$(read_json_field "$NEW_PLUGIN_JSON" version)
CUR_NAME=$(read_json_field "$PLUGIN_DIR/.claude-plugin/plugin.json" name)
CUR_VERSION=$(read_json_field "$PLUGIN_DIR/.claude-plugin/plugin.json" version)

[[ "$NEW_NAME" == "$PLUGIN_NAME" ]] || {
  echo "ERROR: zip plugin name is '$NEW_NAME', expected '$PLUGIN_NAME'" >&2
  exit 1
}
[[ "$CUR_NAME" == "$PLUGIN_NAME" ]] || {
  echo "ERROR: current plugin name is '$CUR_NAME', expected '$PLUGIN_NAME'" >&2
  exit 1
}
[[ -n "$NEW_VERSION" ]] || { echo "ERROR: zip plugin.json has no version" >&2; exit 1; }
[[ -n "$CUR_VERSION" ]] || { echo "ERROR: current plugin.json has no version" >&2; exit 1; }

python3 -I - "$CUR_VERSION" "$NEW_VERSION" <<'PY'
import re, sys
cur, new = sys.argv[1], sys.argv[2]
pat = re.compile(r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$')
def key(v):
    m = pat.match(v.strip())
    if not m:
        sys.exit(f"ERROR: unsupported version format: {v!r}")
    pre = m.group(4)
    # No prerelease ranks above a prerelease with the same core.
    return (int(m.group(1)), int(m.group(2)), int(m.group(3)), pre is None, pre or "")
k_cur, k_new = key(cur), key(new)
if k_new <= k_cur:
    sys.exit(f"ERROR: new version {new} is not higher than current version {cur}")
print(f"version bump: {cur} -> {new}")
PY

# Update the marketplace entry version if the entry carries one. Per the
# marketplace docs, version should not be set in both plugin.json and the
# marketplace entry; when absent from the entry, plugin.json is the source.
PYTHONPATH= python3 -I - "$MARKETPLACE_JSON" "$TMP_DIR/marketplace.json" "$PLUGIN_NAME" "$NEW_VERSION" <<'PY'
import json, sys
src, dst, name, new_version = sys.argv[1:5]
with open(src, encoding="utf-8") as f:
    data = json.load(f)
entries = [p for p in data.get("plugins", []) if p.get("name") == name]
if len(entries) != 1:
    sys.exit(f"ERROR: expected exactly one marketplace entry named {name!r}, found {len(entries)}")
entry = entries[0]
if "version" in entry:
    entry["version"] = new_version
with open(dst, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
if cmp -s "$MARKETPLACE_JSON" "$TMP_DIR/marketplace.json"; then
  MARKETPLACE_CHANGED=0
else
  MARKETPLACE_CHANGED=1
fi

# Validate every JSON file that will be published.
python3 -I - "$TMP_DIR/marketplace.json" "$NEW_PLUGIN_ROOT" <<'PY'
import json, os, sys
paths = [sys.argv[1]]
for root, _, files in os.walk(sys.argv[2]):
    for fn in files:
        if fn.endswith(".json"):
            paths.append(os.path.join(root, fn))
for p in sorted(paths):
    try:
        with open(p, encoding="utf-8") as f:
            json.load(f)
    except Exception as e:
        sys.exit(f"ERROR: invalid JSON in {p}: {e}")
with open(sys.argv[1], encoding="utf-8") as f:
    m = json.load(f)
if not isinstance(m.get("name"), str) or not m["name"]:
    sys.exit("ERROR: marketplace.json missing name")
if not isinstance(m.get("owner"), dict) or not m["owner"].get("name"):
    sys.exit("ERROR: marketplace.json missing owner.name")
if not isinstance(m.get("plugins"), list) or not m["plugins"]:
    sys.exit("ERROR: marketplace.json missing plugins")
print(f"JSON validation passed ({len(paths)} files)")
PY

COMMIT_MESSAGE="marketplace: ${PLUGIN_NAME} ${NEW_VERSION}"

if [[ $DRY_RUN -eq 1 ]]; then
  echo "[dry-run] Would replace plugins/bhedan-smriti with the zip contents (${CUR_VERSION} -> ${NEW_VERSION})"
  if [[ $MARKETPLACE_CHANGED -eq 1 ]]; then
    echo "[dry-run] Would update plugin entry version in .claude-plugin/marketplace.json"
  else
    echo "[dry-run] .claude-plugin/marketplace.json needs no version change"
  fi
  echo "[dry-run] Would run:"
  echo "git add -- .claude-plugin/marketplace.json plugins/bhedan-smriti"
  echo "git commit -m \"${COMMIT_MESSAGE}\""
  exit 0
fi

rm -rf "$PLUGIN_DIR"
mkdir -p "$PLUGIN_DIR"
cp -a "$NEW_PLUGIN_ROOT/." "$PLUGIN_DIR/"
if [[ $MARKETPLACE_CHANGED -eq 1 ]]; then
  cp "$TMP_DIR/marketplace.json" "$MARKETPLACE_JSON"
fi

if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$REPO_ROOT"
fi

echo "Running:"
echo "git add -- .claude-plugin/marketplace.json plugins/bhedan-smriti"
git -C "$REPO_ROOT" add -- .claude-plugin/marketplace.json plugins/bhedan-smriti
echo "git commit -m \"${COMMIT_MESSAGE}\""
git -C "$REPO_ROOT" commit -m "$COMMIT_MESSAGE" -- .claude-plugin/marketplace.json plugins/bhedan-smriti
echo "Committed locally (not pushed): $(git -C "$REPO_ROOT" rev-parse HEAD)"
