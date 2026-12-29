# shellcheck shell=bash

readonly runner_dir=/opt/runner
readonly registration_backup_dir=/data/runner
readonly registration_files=(
  .runner
  .runner_migrated
  .credentials
  .credentials_migrated
  .credentials_rsaparams
  .env
)

registration::copy() {
  local from="${1}"
  local to="${2}"
  local file
  mkdir -p "${to}"
  for file in "${registration_files[@]}"; do
    if bashio::fs.file_exists "${from}/${file}"; then
      cp "${from}/${file}" "${to}/"
    fi
  done
}

registration::save() {
  registration::copy "${runner_dir}" "${registration_backup_dir}"
}

registration::restore() {
  registration::copy "${registration_backup_dir}" "${runner_dir}"
}

registration::register() {
  (
    cd "${runner_dir}" \
      && ./config.sh --unattended --replace \
        --url "$(bashio::config 'github_url')" \
        --token "$(bashio::config 'runner_token')" \
        --name "$(bashio::config 'runner_name')" \
        --labels "$(bashio::config 'runner_labels')" \
        --work /tmp/work
  )
}

registration::clear() {
  local file
  for file in "${registration_files[@]}"; do
    rm -f "${runner_dir}/${file}" "${registration_backup_dir}/${file}"
  done
}
