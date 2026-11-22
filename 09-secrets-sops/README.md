# 09 · Manage Secrets in Git with SOPS and age

A plain Kubernetes Secret is only base64-encoded, so committing one exposes it. Flux's kustomize-controller can
decrypt [SOPS](https://github.com/getsops/sops)-encrypted files, so Secrets can live in Git encrypted. This uses
[age](https://github.com/FiloSottile/age) keys. Needs `age` and `sops` (`brew install age sops`).

## Steps

```bash
# 1. Key pair, .sops.yaml with your public key, and the private key stored in the cluster as flux-system/sops-age
./09-secrets-sops/generate-key.sh

# 2. Encrypt the demo Secret into apps/secrets-demo/db-credentials.yaml
./09-secrets-sops/encrypt-secret.sh

# 3. Commit the encrypted file and .sops.yaml, then turn on the Kustomization with decryption enabled
git add .sops.yaml apps/secrets-demo && git commit -m "Add encrypted secret" && git push
./scripts/activate.sh 09-secrets-sops

# 4. Flux decrypts in memory and applies a normal Secret
flux reconcile kustomization secrets-demo --with-source
kubectl get secret db-credentials -n secrets-demo -o jsonpath='{.data.password}' | base64 -d; echo
```

## What to look at

- `.sops.yaml`: `encrypted_regex: ^(data|stringData)$` encrypts only the values, so the rest of the manifest stays
  readable for review. List several `age` recipients (comma-separated) so teammates and the cluster key can all decrypt.
- `apps/secrets-demo/db-credentials.yaml`: ciphertext plus a `sops:` metadata block.
- [`flux/secrets-demo.yaml`](flux/secrets-demo.yaml): the `decryption` block with `provider: sops` and `secretRef: sops-age`.

> The plaintext template lives in `09-secrets-sops/` (not under `apps/`) so Flux can never apply it.
> `age.agekey` is git-ignored. Never commit a private key.

## Troubleshooting

If the Kustomization reports a decryption error: the `sops-age` Secret must be in the same namespace as the Kustomization,
its key name must end in `.agekey`, and the file must be encrypted to the matching public key.
`kubectl describe kustomization secrets-demo -n flux-system` shows the error.

## Good practice

- A different key per environment, so a dev key can't read production secrets.
- Rotate by adding the new recipient, `sops updatekeys`, then removing the old one.
- Cloud KMS (AWS, Azure, GCP), Vault or OpenBao avoid distributing key files.
- Prefer secrets out of Git entirely? Use the External Secrets Operator and let Flux manage the `ExternalSecret` objects.
- Flux 2.9 also supports age's post-quantum cipher, if your policies call for it.

## Clean up

```bash
./scripts/deactivate.sh 09-secrets-sops
kubectl delete secret sops-age -n flux-system
```
