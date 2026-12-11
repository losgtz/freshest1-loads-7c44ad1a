#!/usr/bin/env bash
# Replace loads.json on the live Load Scout page.
# Usage: ./update-loads.sh <file.json>
# Needs `gh` logged in as losgtz (already is on the shared box). GitHub Pages usually redeploys within ~1 minute.
set -euo pipefail

REPO="losgtz/freshest1-loads-7c44ad1a"
FILE="${1:-}"

if [[ -z "$FILE" || ! -f "$FILE" ]]; then
  echo "usage: $0 <file.json>" >&2
  exit 2
fi

python3 - "$FILE" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
if not isinstance(d, dict) or not isinstance(d.get("loads"), list):
    sys.exit("error: JSON must be an object with a \"loads\" array")
ids = [l.get("id") for l in d["loads"] if isinstance(l, dict)]
if any(not i for i in ids):
    sys.exit("error: every load needs a stable \"id\"")
if len(set(ids)) != len(ids):
    sys.exit("error: load ids must be unique")
PY

SHA=$(gh api "repos/$REPO/contents/loads.json?ref=main" --jq .sha 2>/dev/null || true)

ARGS=(-X PUT "repos/$REPO/contents/loads.json"
      -f "message=Update loads.json $(date -Iseconds)"
      -f "branch=main"
      -f "content=$(base64 -w0 "$FILE")")
[[ -n "$SHA" ]] && ARGS+=(-f "sha=$SHA")

gh api "${ARGS[@]}" --jq '"updated loads.json: commit " + .commit.sha[0:7]'
echo "live: https://losgtz.github.io/${REPO#losgtz/}/loads.json"
