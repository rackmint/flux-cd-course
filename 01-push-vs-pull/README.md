# 01 · Push vs Pull: How Flux Delivers to Kubernetes

Conceptual guide, so there's nothing to apply yet. Once Flux is installed (guide 02), look at the pieces
the guide describes:

```bash
kubectl get pods -n flux-system                 # one pod per controller
kubectl get crd | grep fluxcd.io                # the custom resources you configure Flux with
flux stats                                      # how many Flux resources exist and how many are ready
```

| Controller | Pod you'll see |
|------------|----------------|
| source-controller | `source-controller-...` |
| kustomize-controller | `kustomize-controller-...` |
| helm-controller | `helm-controller-...` |
| notification-controller | `notification-controller-...` |
| image-reflector / image-automation (optional, guide 08) | `image-reflector-controller-...`, `image-automation-controller-...` |

Three things from the guide you can see for yourself after guide 02:

1. **Credentials stay in the cluster.** `kubectl get secret -n flux-system` shows the deploy key Flux itself uses;
   CI never needs a kubeconfig.
2. **Drift correction.** Guide 04 has you scale a Deployment by hand and watch Flux revert it.
3. **Rollback is a Git operation.** Also guide 04: `git revert`, push, reconcile.
