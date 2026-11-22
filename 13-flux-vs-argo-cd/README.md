# 13 · Flux CD vs Argo CD: Choosing a GitOps Tool

Both are graduated CNCF projects implementing the same four GitOps principles. This is a decision guide, so there's no
install here, but you can compare the models using what you've already built.

## The same deployment, two ways

| Idea | Flux (guide 03) | Argo CD |
|------|-----------------|---------|
| Where the config lives | `GitRepository` | `Application.spec.source` |
| What to apply and where | `Kustomization` (`path`, `sourceRef`) | `Application` (`path`, `destination`) |
| Automatic sync | default | opt-in: `syncPolicy.automated` |
| Delete removed objects | `prune: true` | `automated.prune: true` |
| Revert manual changes | built in | `automated.selfHeal: true` |
| Wait for health | `wait: true` | health status in the UI |
| Create namespace | include a `Namespace` manifest | `CreateNamespace=true` |

See [`equivalent-argocd-application.yaml`](equivalent-argocd-application.yaml) next to [`03-first-application/flux/webapp.yaml`](../03-first-application/flux/webapp.yaml).

## Common commands

| Task | Flux | Argo CD |
|------|------|---------|
| List apps | `flux get kustomizations` | `argocd app list` |
| Sync now | `flux reconcile kustomization webapp --with-source` | `argocd app sync webapp` |
| Preview changes | `flux diff kustomization webapp --path ./apps/webapp` | `argocd app diff webapp` |
| Pause | `flux suspend kustomization webapp` | `argocd app set webapp --sync-policy none` |
| Roll back | `git revert` + reconcile | `argocd app rollback webapp <ID>` (auto-sync off) |
| Logs | `flux logs` | `argocd app logs webapp` |

## Choosing

1. Do developers need a UI on day one? Start with **Argo CD**.
2. Do you need built-in image automation, built-in SOPS decryption, real Helm lifecycle with rollback, or strict per-cluster
   autonomy? Start with **Flux**.
3. Still unsure? Try each on a throwaway kind cluster for an afternoon. (The Argo CD course is at https://rackmint.com/learn/argo-cd/.)

You can also run both: Argo CD for application delivery, Flux for cluster add-ons, infrastructure, and secrets. **Never let two
tools manage the same resources**; they'll fight over them.

Both scale to large estates; published figures vary by workload, so benchmark your own setup. Migrating between them is possible
(both read plain YAML, Helm, and Kustomize from Git) but plan it deliberately.
