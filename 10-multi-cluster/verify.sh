#!/usr/bin/env bash
# Flux has no central dashboard, so check each cluster from its own context.
set -uo pipefail
for ctx in kind-flux-staging kind-flux-production; do
  echo "== $ctx"
  flux get kustomizations --context "$ctx"
  echo
done
echo "Staging runs apps/staging, production runs apps/production, from the same repository."
echo "Inspect one: flux tree kustomization apps --context kind-flux-production"
