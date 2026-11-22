# 06 · Structure a Repository with Kustomize Overlays per Environment

One branch, one folder per environment.

```text
apps/
├── base/webapp/     shared Deployment + Service (no namespace; overlays set it)
├── dev/             overlay: namespace webapp-dev, 2 replicas, HEADER=Hello from dev
├── staging/         overlay: namespace webapp-staging, 2 replicas
└── production/      overlay: namespace webapp-prod, 4 replicas
```

Repository strategies from the guide: **monorepo** (used here), repository per environment, repository per team/app.

## Preview an overlay

```bash
kubectl kustomize apps/dev           # or: kustomize build apps/dev
kubectl kustomize apps/production
```

## Apply it with Flux

```bash
./scripts/deactivate.sh 03-first-application   # optional: avoid running two webapps
./scripts/activate.sh 06-kustomize-overlays    # Flux Kustomization "apps" -> ./apps/dev
kubectl get all -n webapp-dev
```

Each cluster only sees its own folder (guide 10 uses `./apps/staging` and `./apps/production` from separate clusters).

## The ConfigMap rollout trap

Change `HEADER` in `apps/dev/kustomization.yaml`, push, and watch:

```bash
kubectl get configmap -n webapp-dev -w          # webapp-config-<hash> appears; the old one is pruned
kubectl exec -n webapp-dev deploy/webapp -- printenv HEADER
```

`configMapGenerator` hashes the ConfigMap name, so a change updates the Deployment's reference and rolls the Pods.
With `prune: true` Flux deletes the orphaned old ConfigMap. A hand-written ConfigMap read through `envFrom` would
**not** restart Pods when edited. Use `configMapGenerator` for config that should restart workloads.

## Make production deliberate

Flux applies automatically, so gate production in Git. [`examples/fleet-releases.yaml`](examples/fleet-releases.yaml)
shows a `GitRepository` that tracks a semver range of tags: production changes only when you tag a release.
(Run `./scripts/set-github-user.sh` first so the URL is yours.) Branch protection with required approvals is the other common gate.

## Per-cluster substitution

[`examples/postbuild-substitution.yaml`](examples/postbuild-substitution.yaml) shows `postBuild.substitute`.

## Promote through environments

Change the dev overlay (for example `kustomize edit set image nginx=nginx:1.26` in `apps/dev`), let Flux apply it, verify,
then make the same change in `apps/production` through a reviewed pull request. Guide 08 can automate the dev step.

## Clean up

```bash
./scripts/deactivate.sh 06-kustomize-overlays
```
