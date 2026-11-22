#!/usr/bin/env bash
# Remove a guide's Flux resources from clusters/dev. The flux-system Kustomization has prune enabled,
# so Flux deletes the Kustomizations and, through their own prune setting, what they applied.
#   ./scripts/deactivate.sh 03-first-application
set -euo pipefail
cd "$(dirname "$0")/.."
SRC="${1:?Usage: $0 <guide-folder>}"
[[ -d "$SRC/flux" ]] && SRC="$SRC/flux"
git pull --rebase --quiet || true
for f in "$SRC"/*.yaml; do
  git rm -q --ignore-unmatch "clusters/dev/$(basename "$f")" && echo "removed clusters/dev/$(basename "$f")"
done
git commit -m "Deactivate $1" || echo "(nothing to commit)"
git push
command -v flux >/dev/null && flux reconcile source git flux-system || true
