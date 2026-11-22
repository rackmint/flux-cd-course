#!/usr/bin/env bash
# Guide 05: a read-only tour of the Flux CLI against your cluster. Nothing is changed.
set -uo pipefail
run() { printf '\n\033[1m$ %s\033[0m\n' "$*"; "$@" 2>&1 | head -${LINES_MAX:-25}; }

run flux --version
run flux check
run flux get all -A
run flux get sources git
run flux get kustomizations
run flux get helmreleases -A
run flux tree kustomization flux-system
run flux stats
echo
echo "Next: flux trace deployment webapp -n webapp   |   flux events --for Kustomization/webapp"
