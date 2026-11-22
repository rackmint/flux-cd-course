# 05 · Manage Flux with the Flux CLI

Flux has no built-in web UI: you work through the `flux` CLI and `kubectl`. This guide assumes Flux is bootstrapped and
the `webapp` Kustomization from guide 03 exists.

```bash
./05-flux-cli/tour.sh            # read-only tour of the commands below
```

## Install and check

```bash
brew install fluxcd/tap/flux     # or: curl -s https://fluxcd.io/install.sh | sudo bash
flux --version
flux check --pre                 # before installing: is the cluster compatible?
flux check                       # after installing: are the controllers healthy?
```

Most commands read `flux-system` by default; add `-A` for all namespaces or `-n <namespace>`.

## Inspect

```bash
flux get all -A                              # a good first command when something looks wrong
flux get sources git
flux get kustomizations
flux get helmreleases -A
flux tree kustomization flux-system          # everything a Kustomization manages
flux trace deployment webapp -n webapp       # a live object -> its Kustomization, source, and revision
```

## Reconcile on demand

```bash
flux reconcile source git flux-system
flux reconcile kustomization webapp --with-source
flux reconcile helmrelease podinfo -n podinfo
```

## Preview before you push

Run from your clone. Nothing changes in the cluster:

```bash
flux build kustomization webapp --path ./apps/webapp --dry-run
flux diff kustomization webapp --path ./apps/webapp
```

Try it: edit the image in `apps/webapp/deployment.yaml` **without committing** and run `flux diff`.

## Troubleshoot

```bash
flux logs --all-namespaces --level=error --follow
flux events --for Kustomization/webapp
kubectl describe kustomization webapp -n flux-system
```

Common causes of a failing Kustomization: a wrong `path`, a missing dependency (`dependsOn`), invalid YAML, or a
failed health check with `wait: true`. For a stuck `GitRepository`, `describe` usually shows an authentication error.
Try it: set `path: ./apps/nope` in `clusters/dev/webapp.yaml`, push, and read the error.

## Create resources without writing YAML

`--export` prints YAML instead of applying it, so you can commit the result:

```bash
flux create source git webapp-config --url=https://github.com/your-org/webapp-config \
  --branch=main --interval=1m --export > webapp-source.yaml
flux create kustomization webapp --source=GitRepository/webapp-config \
  --path=./apps/webapp --prune=true --interval=10m --export > webapp.yaml
flux export kustomization --all           # dump existing objects as YAML
```

Without `--export` the object is applied directly, which leaves the cluster out of step with Git.

## Pause, resume, clean up

```bash
flux suspend kustomization webapp
flux resume kustomization webapp
flux delete kustomization webapp          # with prune: true this also removes what it manages
flux uninstall                            # removes Flux itself
```

Also handy: `flux stats`, and in Flux 2.9 the plugin system (`flux plugin --help`).
