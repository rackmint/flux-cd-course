#!/usr/bin/env bash
# One Flux installation per cluster, all following the same repository at different paths.
#   export GITHUB_USER=<you> GITHUB_TOKEN=<token>
set -euo pipefail
cd "$(dirname "$0")/.."

KUBE_CONTEXT=kind-flux-staging    ./scripts/bootstrap.sh clusters/staging
KUBE_CONTEXT=kind-flux-production ./scripts/bootstrap.sh clusters/production
git pull --rebase
echo "Both clusters bootstrapped. Check them with ./10-multi-cluster/verify.sh"
