#!/usr/bin/env bash
set -euo pipefail

script="$(dirname "${BASH_SOURCE[0]}")/changed-apps.sh"
failures=0

check() {
  local name="${1}" event="${2}" changed="${3}" expected="${4}" actual
  actual=$(APPS="foo foo_bar" MONITORED_FILES="config.yaml Dockerfile rootfs" \
    EVENT="${event}" CHANGED_FILES="${changed}" "${script}")
  if [[ "${actual}" == "${expected}" ]]; then
    echo "ok: ${name}"
  else
    echo "FAIL: ${name}: expected ${expected}, got ${actual}"
    failures=$((failures + 1))
  fi
}

check "first push builds all" push "" '["foo","foo_bar"]'
check "manual run builds all" workflow_dispatch "README.md" '["foo","foo_bar"]'
check "workflow change builds all" push ".github/workflows/builder.yaml" '["foo","foo_bar"]'
check "build-app change builds all" push ".github/workflows/build-app.yaml" '["foo","foo_bar"]'
check "similar file name does not match" push "foo/rootfsx" '[]'
check "script change builds all" push ".github/scripts/changed-apps.sh" '["foo","foo_bar"]'
check "one app" push "foo/config.yaml README.md" '["foo"]'
check "prefix does not match" push "foo_bar/Dockerfile" '["foo_bar"]'
check "rootfs file" push "README.md foo/rootfs/etc/x" '["foo"]'
check "docs only" push "foo/DOCS.md" '[]'

exit "${failures}"
