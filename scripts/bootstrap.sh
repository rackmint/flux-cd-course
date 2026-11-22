#!/usr/bin/env bash
# Guide 02: bootstrap Flux into the current cluster, syncing from YOUR FORK of this repository.
#
#   export GITHUB_USER=<your-github-user>
#   export GITHUB_TOKEN=<personal access token with repo scope>
#   ./scripts/bootstrap.sh [cluster-path]            # default: clusters/dev
#
# Optional environment:
#   FLUX_REPO=flux-cd-course   repository name of your fork
#   IMAGE_AUTOMATION=true      also install the image controllers and make the deploy key writable (guide 08)
#   KUBE_CONTEXT=<context>     bootstrap a specific cluster (guide 10)
set -euo pipefail
: "${GITHUB_USER:?Set GITHUB_USER to your GitHub username}"
: "${GITHUB_TOKEN:?Set GITHUB_TOKEN to a personal access token (repo scope)}"
REPO="${FLUX_REPO:-flux-cd-course}"
CLUSTER_PATH="${1:-clusters/dev}"

EXTRA=()
if [[ "${IMAGE_AUTOMATION:-false}" == "true" ]]; then
  EXTRA+=(--components-extra=image-reflector-controller,image-automation-controller --read-write-key)
fi
CTX=()
[[ -n "${KUBE_CONTEXT:-}" ]] && CTX+=(--context="$KUBE_CONTEXT")

flux check --pre ${CTX[@]+"${CTX[@]}"}

# Bootstrap is safe to repeat: re-running it with new flags or a newer CLI upgrades Flux in place.
flux bootstrap github \
  --owner="$GITHUB_USER" \
  --repository="$REPO" \
  --branch=main \
  --path="$CLUSTER_PATH" \
  --personal \
  ${EXTRA[@]+"${EXTRA[@]}"} \
  ${CTX[@]+"${CTX[@]}"}

echo
echo "Bootstrap committed to $GITHUB_USER/$REPO. Pull it into your local clone: git pull --rebase"
