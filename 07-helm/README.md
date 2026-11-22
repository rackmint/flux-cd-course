# 07 · Deploy Helm Charts with HelmRelease

Flux's helm-controller runs the real Helm install/upgrade lifecycle for you. The manifests are in
[`apps/podinfo`](../apps/podinfo): a `Namespace`, a `HelmRepository` (where charts live), and a `HelmRelease`
(which chart, which version, which values).

```bash
./scripts/activate.sh 07-helm
flux get helmreleases -A
kubectl get all -n podinfo
helm list -n podinfo                        # the release is visible to Helm too; treat Git as the place you change it
```

## What the HelmRelease fields mean

| Field | Meaning |
|-------|---------|
| `chart.spec` | chart name, a version or semver range (`6.x`), and its source |
| `interval` | how often Flux checks the release for changes and drift |
| `values` | inline `values.yaml`; use `valuesFrom` for ConfigMaps/Secrets |
| `install/upgrade.remediation` | retries; a failed upgrade rolls back to the last good release |

## Try it

1. Change `replicaCount` to `3` in `apps/podinfo/helmrelease.yaml`, push, and `flux reconcile helmrelease podinfo -n podinfo --with-source`.
2. Break an upgrade on purpose (for example set `image.tag: does-not-exist`), push, and watch the remediation and rollback:
   `kubectl describe helmrelease podinfo -n podinfo`. Fix it with a revert commit.
3. Enable `driftDetection` (commented in the file), then `kubectl scale deploy/podinfo -n podinfo --replicas=1` and watch it get corrected.

## More examples (not applied automatically)

- [`examples/helmrepository-oci.yaml`](examples/helmrepository-oci.yaml): charts from an OCI registry.
- [`examples/valuesfrom.yaml`](examples/valuesfrom.yaml): per-environment values with `valuesFrom`.

Config baked into a chart's own ConfigMap needs a checksum annotation in the Pod template so Pods restart on change
(see the guide), the Helm analogue of Kustomize's hashed ConfigMap names in guide 06.

## Troubleshoot

```bash
kubectl describe helmrelease podinfo -n podinfo      # shows the failing Helm action and its error
flux reconcile helmrelease podinfo -n podinfo
```

The durable fix is always a commit, for example reverting a chart version bump.

## Clean up

```bash
./scripts/deactivate.sh 07-helm
```
