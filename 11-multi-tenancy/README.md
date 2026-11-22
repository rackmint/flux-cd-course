# 11 · Set Up Multi-Tenancy with Flux

Each tenant gets a namespace, a service account, and a role binding, and Flux applies the tenant's manifests while
**impersonating that service account**. Isolation is enforced by Kubernetes RBAC. Tenant `dev-team` owns namespace `apps`.

| Role | Owns |
|------|------|
| Platform admin | the cluster, the Flux install, the tenant definitions (`tenants/`) |
| Tenant | their own repository, applied inside their namespace only |

## What's in the repo

- [`tenants/base/dev-team/rbac.yaml`](../tenants/base/dev-team/rbac.yaml): Namespace `apps`, ServiceAccount `dev-team`, and a
  RoleBinding giving it `cluster-admin` **within `apps` only** (what `flux create tenant dev-team --with-namespace=apps --export` produces).
- [`tenants/base/dev-team/sync.yaml`](../tenants/base/dev-team/sync.yaml): the tenant's `GitRepository` and a `Kustomization` with
  `serviceAccountName: dev-team`. That one line is the isolation.
- [`tenant-repo-example/`](tenant-repo-example): what goes in the tenant's own repository.

## Set up

```bash
# 1. Create a repository named dev-team-apps in your account and push the example manifests to it
cp 11-multi-tenancy/tenant-repo-example/deployment.yaml /tmp/ && cd /tmp && git init dev-team-apps && cd dev-team-apps
cp /tmp/deployment.yaml . && git add . && git commit -m "Initial" && git branch -M main
git remote add origin https://github.com/<you>/dev-team-apps.git && git push -u origin main
cd -

# 2. Point the tenant at it (fills in your GitHub username), then register tenants
./scripts/set-github-user.sh <you> && git commit -am "Set GitHub user" && git push
./scripts/activate.sh 11-multi-tenancy

# 3. Watch the tenant come up
flux get kustomizations -n apps
kubectl get all -n apps
```

For a private tenant repository, create the credentials **in the tenant's namespace** with `flux create secret git ... --namespace=apps`
and add `secretRef` to the source.

## Lock down the controllers

Service accounts only help if tenants can't bypass them. [`flux-system-kustomization.lockdown.yaml`](flux-system-kustomization.lockdown.yaml)
patches the controllers with:

- `--no-cross-namespace-refs=true`: tenants can't reference sources (or credentials) in other namespaces.
- `--default-service-account=default`: an object that forgets `serviceAccountName` gets almost no permissions, not Flux's cluster-admin identity.

```bash
./11-multi-tenancy/apply-lockdown.sh --yes     # DISPOSABLE cluster only; read the warning in the script
git add -A && git commit -m "Lock down Flux controllers" && git push
```

## Verify the isolation

Add `tenant-repo-example/violation/clusterrole.yaml` to the **tenant's** repository and push. Then:

```bash
flux get kustomizations -n apps
kubectl describe kustomization dev-team -n apps      # forbidden error naming the service account: exactly what you want
```

Remove the file and Flux recovers on its own.

## Beyond the namespace boundary

Narrower RBAC than `cluster-admin`, admission policy (Kyverno or ValidatingAdmissionPolicy), `ResourceQuota` and `LimitRange`
in the tenant namespace, and default-deny `NetworkPolicy` objects. Flux has no tenant/project object: a tenant is a namespace plus a
service account Flux impersonates, so the Kubernetes API server is the one place permissions are enforced.

## Clean up

```bash
./scripts/deactivate.sh 11-multi-tenancy
```
