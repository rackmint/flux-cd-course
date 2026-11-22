# 02 · Install Flux and Bootstrap a Cluster

This repository mirrors the `fleet-infra` repository from the guides. You bootstrap Flux against **your fork
of it**, so every example becomes something Flux can sync.

## 1. Fork this repository

On GitHub, fork this repository into your account (keep the name `flux-cd-course`), then clone your fork:

```bash
git clone https://github.com/<your-github-user>/flux-cd-course.git
cd flux-cd-course
./scripts/set-github-user.sh <your-github-user>      # fills in your username where manifests need it
git commit -am "Set GitHub user" && git push
```

## 2. Cluster and tools

```bash
./scripts/create-cluster.sh                          # kind cluster "flux-demo" (or use any cluster you can experiment on)
brew install fluxcd/tap/flux                         # or: curl -s https://fluxcd.io/install.sh | sudo bash
flux --version
flux check --pre                                     # is the cluster compatible?
```

## 3. Create a token and bootstrap

Create a GitHub personal access token with the `repo` scope (a classic token, or a fine-grained one with read/write
on **Contents** and **Administration** for your fork). It's only used by the CLI during bootstrap, so a short expiry is fine.

```bash
export GITHUB_USER=<your-github-user>
export GITHUB_TOKEN=<your-token>
./scripts/bootstrap.sh                               # syncs this cluster from clusters/dev in your fork
```

`bootstrap.sh` runs `flux bootstrap github --owner=... --repository=flux-cd-course --branch=main
--path=clusters/dev --personal`. It commits Flux's manifests into `clusters/dev/flux-system/`, installs the
controllers, and configures Flux to sync from that folder. It is safe to re-run.

## 4. Verify and look around

```bash
git pull --rebase                                    # fetch what bootstrap committed
flux check
kubectl get pods -n flux-system
tree clusters/dev
flux get sources git
flux get kustomizations
```

`gotk-components.yaml` holds the controllers and CRDs; `gotk-sync.yaml` holds the `flux-system` **GitRepository**
(where your repository is) and **Kustomization** (apply everything under `./clusters/dev`). Anything added under that
path is picked up automatically, which is how the next guide deploys an application.

## Clean up

```bash
flux uninstall                                       # removes Flux from the cluster; your repository is untouched
kind delete cluster --name flux-demo                 # or ./scripts/cleanup.sh
```
