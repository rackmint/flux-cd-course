# 08 · Automate Image Updates with Flux Image Automation

Flux's two optional image controllers watch a registry, pick the newest tag matching a rule, and **commit the change to
Git**. The cluster still only changes because of a Git commit. This guide uses the public `podinfo` image.

| Resource | File | Job |
|----------|------|-----|
| `ImageRepository` | [`apps/podinfo-auto/image-repository.yaml`](../apps/podinfo-auto/image-repository.yaml) | scan the registry for tags |
| `ImagePolicy` | [`apps/podinfo-auto/image-policy.yaml`](../apps/podinfo-auto/image-policy.yaml) | choose one tag (semver `6.x`) |
| marker | [`apps/podinfo-auto/deployment.yaml`](../apps/podinfo-auto/deployment.yaml) | the line Flux edits (`# {"$imagepolicy": ...}`) |
| `ImageUpdateAutomation` | [`flux/image-update-automation.yaml`](flux/image-update-automation.yaml) | commit and push the change |

All use the `image.toolkit.fluxcd.io/v1` API (`v1beta2` was removed from the CRDs in Flux 2.9; migrate old manifests before upgrading).

## 1. Install the extra controllers

They aren't part of a default install. Re-run bootstrap with the extras and a writable deploy key:

```bash
export GITHUB_USER=<you> GITHUB_TOKEN=<token>
IMAGE_AUTOMATION=true ./scripts/bootstrap.sh
git pull --rebase
kubectl get pods -n flux-system         # image-reflector-controller and image-automation-controller
```

## 2. Deploy the app, policy, and automation

```bash
./scripts/activate.sh 08-image-automation
```

## 3. Watch each stage

```bash
flux get image repository
flux get image policy
flux get image update
git pull --rebase && git log --oneline -3     # the "Automated image update" commit from fluxcdbot
```

The repository shows how many tags were scanned, the policy the tag it selected, and the automation the last commit it
pushed. The deployment starts at `6.5.0`; once the policy selects a newer 6.x, Flux commits it and then applies it like any change.

## Marker details

The marker is `namespace:policy-name`. By default it replaces the whole image reference; use
`{"$imagepolicy": "flux-system:podinfo:tag"}` to update only a tag (for Helm values or Kustomize `images` entries).
Lines without a marker are left alone.

## Safer: push to a branch

[`examples/image-update-automation-pr-branch.yaml`](examples/image-update-automation-pr-branch.yaml) pushes to
`flux-image-updates` instead of `main`, so you merge a pull request first.

## Troubleshooting

`kubectl describe` each object. The usual culprits: a wrong marker, a policy range that matches nothing, or a read-only deploy key.

## Which approach?

CI-driven commits when one pipeline owns promotion; Flux image automation when the config repo should follow a registry on
its own (for example a dev environment on the latest patch release). They can coexist.

## Clean up

```bash
./scripts/deactivate.sh 08-image-automation
```
