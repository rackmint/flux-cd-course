# clusters/dev

The folder the `dev` cluster syncs from. `flux bootstrap` adds `flux-system/` here.

Each guide's Flux resources are added to this folder with `./scripts/activate.sh <guide-folder>`
(it copies the guide's `flux/*.yaml` here, commits, and pushes) and removed again with
`./scripts/deactivate.sh <guide-folder>`. Nothing else in the repository is applied until a Flux
Kustomization in this folder points at it.
