#!/usr/bin/env bash
# A few manifests point at repositories under your GitHub account (guides 06 and 11). Replace the
# placeholder with your username in every YAML file, then commit and push.
# Usage: ./scripts/set-github-user.sh <your-github-user>
set -euo pipefail
NEW="${1:-}"
[[ -n "$NEW" ]] || { echo "Usage: $0 <your-github-user>" >&2; exit 1; }
PLACEHOLDER='YOUR-GITHUB''-USER'   # split so this script doesn't match itself

cd "$(dirname "$0")/.."
FILES=$(grep -rlF "$PLACEHOLDER" --include='*.yaml' . || true)
[[ -n "$FILES" ]] || { echo "Placeholder not found. Already replaced?"; exit 0; }
for f in $FILES; do
  sed -i.bak "s|$PLACEHOLDER|$NEW|g" "$f" && rm -f "$f.bak"
  echo "updated $f"
done
echo "Now: git commit -am 'Set GitHub user' && git push"
