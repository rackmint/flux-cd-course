#!/usr/bin/env bash
# The notification API versions are changing (v1beta2 was removed in Flux 2.9; v1 is planned for 2.10).
# See what YOUR cluster supports, then adjust apiVersion in apps/notifications/ if needed.
set -euo pipefail
for crd in providers alerts receivers; do
  printf '%-10s ' "$crd"
  kubectl get crd "$crd.notification.toolkit.fluxcd.io" -o jsonpath='{.spec.versions[*].name}'; echo
done
