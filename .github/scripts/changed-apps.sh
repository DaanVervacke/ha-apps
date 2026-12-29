#!/usr/bin/env bash
set -euo pipefail

changed_apps=()
read -ra all_apps <<< "${APPS}"

if [[ "${EVENT}" == workflow_dispatch || -z "${CHANGED_FILES}" || "${CHANGED_FILES}" =~ \.github/(workflows/(builder|build-app)\.yaml|scripts/changed-apps\.sh) ]]; then
  changed_apps=("${all_apps[@]}")
else
  for app in "${all_apps[@]}"; do
    for file in ${MONITORED_FILES}; do
      if [[ "${CHANGED_FILES}" =~ (^|[[:space:]])${app}/${file}($|/|[[:space:]]) ]]; then
        changed_apps+=("${app}")
        break
      fi
    done
  done
fi

jq -nc '$ARGS.positional' --args "${changed_apps[@]}"
