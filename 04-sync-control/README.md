# 04 · Control Sync Behavior: Intervals, Prune, Drift Correction, and Rollback

Flux applies on a schedule and corrects drift every time it runs. You control how often, what gets deleted, when to
wait for health, and when to pause. Needs guide 03 done (the `webapp` Kustomization). Each variant below
**replaces** `clusters/dev/webapp.yaml`:

```bash
./scripts/activate.sh 04-sync-control/variants/webapp-1-defaults.yaml --as webapp.yaml
```

| Variant | Behavior |
|---------|----------|
| `webapp-1-defaults.yaml` | intervals only; `prune: false` |
| `webapp-2-prune.yaml` | `prune: true` |
| `webapp-3-wait-dependson.yaml` | `wait`, `timeout`, and `dependsOn: infrastructure` (activate `variants/infrastructure.yaml` first) |

## Intervals

The `GitRepository` interval controls how often Git is polled; the Kustomization `interval` controls how often manifests
are re-applied. They're independent. Trigger by hand while testing (production should use a webhook, guide 12):

```bash
flux reconcile kustomization webapp --with-source
```

## Prune

With `webapp-1-defaults.yaml` active, rename the Deployment in `apps/webapp/deployment.yaml` from `webapp` to
`webapp-v2`, commit, push, reconcile: both Deployments exist (nothing is deleted). Then activate `webapp-2-prune.yaml`:
the old one is removed. To protect one object, annotate it with `kustomize.toolkit.fluxcd.io/prune: disabled`.

## Drift correction

There's no separate "self-heal" switch; reverting manual changes is the default:

```bash
kubectl scale deployment webapp-v2 -n webapp --replicas=5
flux reconcile kustomization webapp
kubectl get pods -n webapp               # back to the two replicas declared in Git
```

To leave one object alone, annotate it with `kustomize.toolkit.fluxcd.io/reconcile: disabled`. Recent Flux
releases also support server-side apply field ignore rules (for example a replica count owned by an autoscaler);
see the Kustomization reference for your version.

## Wait for health and order deployments

```bash
./scripts/activate.sh 04-sync-control/variants/infrastructure.yaml
./scripts/activate.sh 04-sync-control/variants/webapp-3-wait-dependson.yaml --as webapp.yaml
flux get kustomizations                  # webapp waits for infrastructure to be Ready
```

## Suspend and resume

```bash
flux suspend kustomization webapp
kubectl scale deployment webapp-v2 -n webapp --replicas=5     # the change now sticks
flux resume kustomization webapp                              # and is reverted: don't forget to resume
```

## Roll back safely

Flux has no `rollback` command for Kustomizations: Git is the history.

```bash
git revert <bad-commit> && git push
flux reconcile kustomization webapp --with-source
```

In an emergency, `flux suspend` first, fix, push the revert, then `flux resume`. (Helm releases can roll back
automatically; see guide 07.)

## Keeping production deliberate

Automation is on by default, so gate production in Git: protected branches with approvals, a production
`GitRepository` that tracks a tag or semver range (guide 06), or `flux suspend` during change freezes.

## Clean up

```bash
git pull --rebase
git rm clusters/dev/webapp.yaml clusters/dev/infrastructure.yaml
git commit -m "Remove webapp and infrastructure" && git push
```
