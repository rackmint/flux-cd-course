#!/usr/bin/env bash
# Creates the shared secret token (key: "token") and prints it: paste it into your Git host's webhook settings.
set -euo pipefail
TOKEN="$(head -c 12 /dev/urandom | shasum | cut -d ' ' -f1)"
kubectl create secret generic webhook-token --namespace=flux-system \
  --from-literal=token="$TOKEN" --dry-run=client -o yaml | kubectl apply -f -
echo "Webhook token (paste into your repository's webhook settings): $TOKEN"
