#!/usr/bin/env bash
# Encrypts the demo Secret into apps/secrets-demo/db-credentials.yaml, safe to commit.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -f .sops.yaml ]] || { echo "Run ./09-secrets-sops/generate-key.sh first" >&2; exit 1; }

cp 09-secrets-sops/db-credentials.plain.yaml apps/secrets-demo/db-credentials.yaml
sops --encrypt --in-place apps/secrets-demo/db-credentials.yaml

echo "Encrypted. The values should now be ciphertext:"
grep -E 'username|password' apps/secrets-demo/db-credentials.yaml
echo
echo "Commit apps/secrets-demo/ and push. To edit later: sops apps/secrets-demo/db-credentials.yaml"
