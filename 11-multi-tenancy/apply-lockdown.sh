#!/usr/bin/env bash
# Writes the lockdown patches into clusters/dev/flux-system/kustomization.yaml. Commit and push to apply.
# Use a DISPOSABLE cluster, and pass --yes to confirm: --default-service-account=default changes which
# identity Flux uses when an object sets no serviceAccountName, so check the Flux multi-tenancy docs
# for your version before using this anywhere that matters.
set -euo pipefail
cd "$(dirname "$0")/.."
TARGET="clusters/dev/flux-system/kustomization.yaml"
[[ -f "$TARGET" ]] || { echo "$TARGET not found: bootstrap and git pull first" >&2; exit 1; }
[[ "${1:-}" == "--yes" ]] || { echo "Re-run with --yes to overwrite $TARGET (see the comments in this script)." >&2; exit 1; }

cp 11-multi-tenancy/flux-system-kustomization.lockdown.yaml "$TARGET"
echo "Updated $TARGET. Commit and push: git add -A && git commit -m 'Lock down Flux controllers' && git push"
