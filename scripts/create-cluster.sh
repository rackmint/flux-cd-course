#!/usr/bin/env bash
# Guide 02: a disposable local cluster (needs Docker and kind).
set -euo pipefail
NAME="${1:-flux-demo}"
kind create cluster --name "$NAME"
kubectl cluster-info --context "kind-$NAME"
