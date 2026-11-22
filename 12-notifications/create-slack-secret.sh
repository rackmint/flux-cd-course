#!/usr/bin/env bash
# Stores your Slack incoming-webhook URL as the Secret the Provider references (the key must be "address").
#   SLACK_WEBHOOK_URL=https://hooks.slack.com/services/XXX/YYY/ZZZ ./12-notifications/create-slack-secret.sh
set -euo pipefail
: "${SLACK_WEBHOOK_URL:?Set SLACK_WEBHOOK_URL}"
kubectl create secret generic slack-url --namespace=flux-system \
  --from-literal=address="$SLACK_WEBHOOK_URL" --dry-run=client -o yaml | kubectl apply -f -
