#!/usr/bin/env bash
# Two local kind clusters standing in for staging and production (needs Docker and kind).
set -euo pipefail
kind create cluster --name flux-staging
kind create cluster --name flux-production
kubectl config get-contexts
