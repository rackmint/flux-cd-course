#!/usr/bin/env bash
# Deletes the local kind clusters used by the guides (Git repositories are untouched).
set -uo pipefail
for c in flux-demo flux-staging flux-production; do
  kind get clusters 2>/dev/null | grep -qx "$c" && kind delete cluster --name "$c"
done
echo "Done. To remove Flux from an existing cluster instead: flux uninstall"
