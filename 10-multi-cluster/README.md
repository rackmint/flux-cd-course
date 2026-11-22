# 10 · Configure Multi-Cluster with Flux

One repository, one folder per cluster, one Flux installation per cluster. There's no central hub to register clusters with.

```text
clusters/staging/      infrastructure.yaml, apps.yaml     <- this cluster syncs only this folder
clusters/production/   infrastructure.yaml, apps.yaml
infrastructure/        base/, staging/, production/       shared + per-environment infrastructure
apps/                  base/webapp, staging/, production/ overlays from guide 06
```

Each cluster's `infrastructure` Kustomization has `wait: true`, and `apps` has `dependsOn: infrastructure`, so applications
start only after the platform pieces are ready.

## Run it

```bash
./10-multi-cluster/create-clusters.sh          # kind clusters flux-staging and flux-production
export GITHUB_USER=<you> GITHUB_TOKEN=<token>
./10-multi-cluster/bootstrap-all.sh            # bootstrap each cluster against its own path
./10-multi-cluster/verify.sh                   # flux get kustomizations, per context
```

```bash
kubectl --context kind-flux-staging get all -n webapp-staging
kubectl --context kind-flux-production get all -n webapp-prod        # 4 replicas
kubectl --context kind-flux-production get configmap -n platform
```

Adding a third cluster later is one more `bootstrap` with a new path.

## Promote staging to production

Both clusters read the same repository, so promotion is a commit: change `apps/staging` and let Flux apply it; test; then make
the same change in `apps/production` in a reviewed pull request, or track a release tag (guide 06).

## Alternative: one control cluster, many remote clusters

[`examples/remote-cluster-kustomization.yaml`](examples/remote-cluster-kustomization.yaml) sets `spec.kubeConfig` to a Secret
holding a remote cluster's kubeconfig. That differs from the usual model, where credentials never leave each cluster and a
compromised cluster can't reach the others. For fleets at scale, look at the Flux Operator.

## Good habits

- Keep each cluster's `flux-system` folder out of shared overlays; bootstrap owns it.
- Use `dependsOn` so infrastructure, CRDs, and controllers install before the apps that need them.
- Give each cluster its own SOPS key (guide 09) so staging can't decrypt production secrets.
- Upgrade Flux one cluster at a time, non-production first, by re-running bootstrap with a newer CLI.

## Clean up

```bash
./scripts/cleanup.sh                            # deletes the kind clusters
```
