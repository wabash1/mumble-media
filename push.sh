#!/usr/bin/env bash
# Usage: ./push.sh "what changed"   Commits, pushes and releases under the next version tag.
set -euo pipefail
cd "$(dirname "$0")"
[ $# -eq 1 ] || { echo 'Usage: ./push.sh "what changed"'; exit 1; }

git pull --ff-only
git fetch -q --tags
last="$(git tag -l 'v1.5.939-*' | sed 's/.*-//' | grep -E '^[0-9]+$' | sort -n | tail -1 || true)"
tag="v1.5.939-$(( ${last:-0} + 1 ))"

git add -A
git status --short
read -r -p "Commit the above and release $tag? [y/N] " answer
[ "$answer" = y ] || { git reset -q; echo "Cancelled."; exit 0; }

git diff --cached --quiet || git commit -m "$1"
git push
git tag "$tag"
git push origin "$tag"

if command -v gh >/dev/null; then
  sleep 10
  id="$(gh run list --workflow release.yml --branch "$tag" --limit 1 --json databaseId -q '.[0].databaseId')"
  [ -n "$id" ] && gh run watch "$id" --exit-status
fi
