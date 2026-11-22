#!/usr/bin/env bash
# "Turn on" a guide: copy its Flux resources into clusters/dev, commit, push, and ask Flux to sync.
#   ./scripts/activate.sh 03-first-application
#   ./scripts/activate.sh 04-sync-control/variants/webapp-2-prune.yaml --as webapp.yaml
# The copy is just a Git commit; Flux picks it up like any other change.
set -euo pipefail
cd "$(dirname "$0")/.."
SRC="${1:?Usage: $0 <guide-folder | file.yaml> [--as <name.yaml>]}"
AS=""
[[ "${2:-}" == "--as" ]] && AS="${3:?--as needs a file name}"
DEST="clusters/dev"

git pull --rebase --quiet || echo "(could not pull; continuing)"
mkdir -p "$DEST"

if [[ -d "$SRC" ]]; then
  [[ -d "$SRC/flux" ]] && SRC="$SRC/flux"
  for f in "$SRC"/*.yaml; do
    cp "$f" "$DEST/$(basename "$f")"; echo "added $DEST/$(basename "$f")"
  done
elif [[ -f "$SRC" ]]; then
  cp "$SRC" "$DEST/${AS:-$(basename "$SRC")}"; echo "added $DEST/${AS:-$(basename "$SRC")}"
else
  echo "Not found: $SRC" >&2; exit 1
fi

git add "$DEST"
git commit -m "Activate $1" || echo "(nothing new to commit)"
git push
command -v flux >/dev/null && flux reconcile source git flux-system || true
echo "Watch it: flux get kustomizations --watch"
