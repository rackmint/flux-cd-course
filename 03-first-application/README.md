# 03 · Deploy Your First Application with a GitRepository and Kustomization

The application manifests are in [`apps/webapp`](../apps/webapp) (Namespace, Deployment, Service). The Flux
Kustomization that deploys them is [`flux/webapp.yaml`](flux/webapp.yaml). Needs guide 02 (Flux bootstrapped
against your fork).

## Deploy it

```bash
./scripts/activate.sh 03-first-application    # copies flux/webapp.yaml into clusters/dev, commits, pushes
flux get kustomizations --watch               # webapp appears and becomes Ready
kubectl get all -n webapp
flux tree kustomization webapp
```

You never run `kubectl apply` for the application. `activate.sh` is only a Git commit; the
`flux-system` Kustomization discovers the new file under `./clusters/dev`.

The manifests name their namespace explicitly and the folder includes the `Namespace` object so Flux creates it.
There's no `kustomization.yaml` in `apps/webapp`: Flux builds a list of every YAML file in a folder that doesn't have one.

## Change Git and watch it sync

Edit `apps/webapp/deployment.yaml`, change the image to `nginx:1.26`, commit, and push:

```bash
flux reconcile kustomization webapp --with-source      # skip the wait
kubectl get deploy webapp -n webapp \
  -o jsonpath='{.spec.template.spec.containers[0].image}'; echo
```

Edit Git, Flux converges the cluster. The next guide covers how to control that behavior.

## What the Kustomization fields mean

| Field | Meaning |
|-------|---------|
| `sourceRef` | where the desired state comes from (the `flux-system` repo created by bootstrap) |
| `path` | the folder inside the source to apply |
| `interval` | how often Flux re-applies and corrects drift, even if Git hasn't changed |
| `prune: true` | objects removed from Git are removed from the cluster (off unless you set it) |
| `wait`, `timeout` | wait for applied resources to become ready before reporting success |

You can generate this YAML with the CLI instead of writing it by hand:

```bash
flux create kustomization webapp --source=GitRepository/flux-system --path=./apps/webapp \
  --prune=true --wait=true --timeout=2m --interval=10m --export
```

## Using a different repository

You don't have to keep manifests in the bootstrap repository. Create a `GitRepository` for another repo and point
`sourceRef` at it:

```bash
flux create source git webapp-config --url=https://github.com/your-org/webapp-config \
  --branch=main --interval=1m --export
```

For a private repository add credentials with `flux create secret git` and `--secret-ref`.

## Clean up

```bash
./scripts/deactivate.sh 03-first-application
```
