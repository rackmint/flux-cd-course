#!/usr/bin/env bash
# Maintainer check: YAML syntax, shell syntax, and (if kubectl is available) that the Kustomize overlays build.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    sys.exit("PyYAML not installed (pip install pyyaml)")
n = 0
for f in glob.glob("**/*.yaml", recursive=True):
    list(yaml.safe_load_all(open(f)))
    n += 1
print(f"{n} YAML files OK")
PY
for f in scripts/*.sh 0*/*.sh 1*/*.sh; do [[ -f "$f" ]] && bash -n "$f"; done
echo "shell syntax OK"
if command -v kubectl >/dev/null; then
  for d in apps/dev apps/staging apps/production infrastructure/staging infrastructure/production \
           tenants/dev tenants/production apps/base/webapp; do
    kubectl kustomize "$d" >/dev/null && echo "builds: $d"
  done
fi
