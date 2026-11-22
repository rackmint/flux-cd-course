#!/usr/bin/env bash
# 1. Generate an age key pair (age.agekey, git-ignored).
# 2. Write .sops.yaml at the repo root with your PUBLIC key, so everyone encrypts the same way.
# 3. Store the PRIVATE key in the cluster as the sops-age Secret.
# Needs age, sops, kubectl. BACK UP age.agekey somewhere safe: without it you can't decrypt your secrets.
set -euo pipefail
cd "$(dirname "$0")/.."

[[ -f age.agekey ]] && { echo "age.agekey already exists; not overwriting" >&2; exit 1; }
age-keygen -o age.agekey 2>&1 | tee /tmp/age-keygen.out
PUBLIC="$(grep -o 'age1[0-9a-z]*' age.agekey | head -1)"

cat > .sops.yaml <<YAML
creation_rules:
  - path_regex: .*\.yaml
    encrypted_regex: ^(data|stringData)$
    age: $PUBLIC
YAML
echo "Wrote .sops.yaml for public key $PUBLIC"

kubectl create secret generic sops-age \
  --namespace=flux-system \
  --from-file=age.agekey=age.agekey \
  --dry-run=client -o yaml | kubectl apply -f -
echo "Created Secret flux-system/sops-age (the key name ends in .agekey, as Flux requires)."
echo "Commit .sops.yaml. Do NOT commit age.agekey (it is in .gitignore)."
