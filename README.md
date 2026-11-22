# Flux CD Course: Example Repository

Hands-on examples for the **Flux CD** course at **https://rackmint.com/learn/flux-cd/**.

The course covers Flux, the GitOps toolkit that keeps Kubernetes clusters in sync with Git: how pull-based delivery works,
bootstrapping Flux, deploying applications with `Kustomization` and `HelmRelease`, controlling sync behavior, image automation,
SOPS secrets, multi-cluster and multi-tenancy setups, notifications, and how Flux compares with Argo CD. This repository
mirrors the `fleet-infra` repository used in the guides, so you can run every example against a real cluster instead of copying
snippets from the page. Read the guide first; use this repo to follow along.

## What's inside

| Folder | Course guide | What you'll run |
|--------|--------------|-----------------|
| [`01-push-vs-pull`](01-push-vs-pull) | Push vs Pull: How Flux Delivers to Kubernetes | Commands to see the controllers (conceptual) |
| [`02-install-bootstrap`](02-install-bootstrap) | Install Flux and Bootstrap a Cluster | Fork, bootstrap, inspect what Flux committed |
| [`03-first-application`](03-first-application) | Deploy Your First Application | A Kustomization deploying `apps/webapp` |
| [`04-sync-control`](04-sync-control) | Control Sync Behavior | Prune, drift correction, `wait`/`dependsOn`, suspend, rollback |
| [`05-flux-cli`](05-flux-cli) | Manage Flux with the Flux CLI | A read-only CLI tour |
| [`06-kustomize-overlays`](06-kustomize-overlays) | Structure a Repository with Kustomize Overlays | Base + dev/staging/production overlays |
| [`07-helm`](07-helm) | Deploy Helm Charts with HelmRelease | `podinfo` via HelmRepository + HelmRelease |
| [`08-image-automation`](08-image-automation) | Automate Image Updates | ImageRepository, ImagePolicy, ImageUpdateAutomation |
| [`09-secrets-sops`](09-secrets-sops) | Manage Secrets in Git with SOPS and age | Key generation, encryption, decryption in-cluster |
| [`10-multi-cluster`](10-multi-cluster) | Configure Multi-Cluster with Flux | Two kind clusters, one repository |
| [`11-multi-tenancy`](11-multi-tenancy) | Set Up Multi-Tenancy with Flux | A tenant with RBAC isolation |
| [`12-notifications`](12-notifications) | Send Alerts and Receive Webhooks | Slack alerts and a webhook receiver |
| [`13-flux-vs-argo-cd`](13-flux-vs-argo-cd) | Flux CD vs Argo CD | Side-by-side mapping and command table |

Shared content lives where the guides put it: `clusters/`, `apps/`, `infrastructure/`, `tenants/`, and `scripts/`.

## Prerequisites

- A Kubernetes cluster you can freely experiment on. A local [kind](https://kind.sigs.k8s.io/) cluster is ideal
  (`./scripts/create-cluster.sh`). Guide 10 uses two.
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/), `git`, and the [`flux` CLI](https://fluxcd.io/flux/installation/)
  (`brew install fluxcd/tap/flux`)
- A GitHub account and a personal access token with the `repo` scope
- Guide 09 also needs [`age` and `sops`](https://github.com/getsops/sops)

## How this repository works

Flux pulls from Git, so you need a repository **you can push to**. Fork this one, then bootstrap Flux against your fork. Each
guide's examples are inert files until you turn them on with a Git commit:

```bash
./scripts/activate.sh 03-first-application      # copies the guide's flux/*.yaml into clusters/dev, commits, pushes
./scripts/deactivate.sh 03-first-application    # removes them again
```

`activate.sh` is nothing magical: it's a `cp` and a `git push`, exactly the workflow Flux exists for.

## Quick start

```bash
# 1. Fork this repository on GitHub (keep the name flux-cd-course), then:
git clone https://github.com/<you>/flux-cd-course.git && cd flux-cd-course
./scripts/set-github-user.sh <you> && git commit -am "Set GitHub user" && git push

# 2. Cluster + bootstrap
./scripts/create-cluster.sh
export GITHUB_USER=<you> GITHUB_TOKEN=<token>
./scripts/bootstrap.sh && git pull --rebase

# 3. Deploy your first application
./scripts/activate.sh 03-first-application
flux get kustomizations --watch
```

Then work through the guides in order using each folder's README.

## Good to know

- **Flux version.** The guides were written against Flux 2.9. API versions change between releases (notably the image
  automation and notification APIs); check the [Flux documentation](https://fluxcd.io/flux/) for your version, and
  `kubectl get crd <name> -o jsonpath='{.spec.versions[*].name}'` to see what your cluster supports.
- **Clean slate between guides.** Several guides reuse names such as `webapp`. Run `./scripts/deactivate.sh <guide>` when you're done.
- **Private keys.** `age.agekey` is git-ignored. Never commit private keys or tokens.
- **Image automation commits to your fork.** After guide 08, `git pull --rebase` before you push again.
- **Local-only choices.** `kind` clusters, a short-lived token, and the controller lockdown in guide 11 are for experiments.

## Cleaning up

```bash
./scripts/cleanup.sh        # delete the local kind clusters
flux uninstall              # or remove Flux from an existing cluster; your repository is untouched
```

## Repository layout

```text
.
├── clusters/{dev,staging,production}/   what each cluster syncs (flux-system/ is added by bootstrap)
├── apps/                                webapp, base + overlays, podinfo, podinfo-auto, secrets-demo, notifications
├── infrastructure/                      shared + per-environment infrastructure
├── tenants/                             tenant definitions (RBAC + sync)
├── 01-… to 13-…                         one folder per guide: README, flux/ (what activate.sh copies), examples/
└── scripts/                             bootstrap, activate/deactivate, set-github-user, cleanup, validate
```

## Feedback

Found a mistake or something that doesn't work? Open an issue or pull request, or send feedback
through the course at https://rackmint.com/learn/flux-cd/.

## License

[MIT](LICENSE)
