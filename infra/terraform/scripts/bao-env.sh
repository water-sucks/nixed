bao_should_load() {
  if [[ ${SKIP_BAO:-0} == "1" ]]; then
    echo "direnv: skipping OpenBao load (SKIP_BAO=1)" >&2
    return 1
  fi

  if ! bao token lookup >/dev/null 2>&1; then
    echo "direnv: not authenticated to OpenBao; run 'bao login' or set SKIP_BAO=1" >&2
    return 1
  fi

  return 0
}

bao_load_env_vars() {
  local path="$1"
  shift

  echo "Loading applier secrets from $path..."

  bao_should_load || return 0

  local secrets
  secrets="$(bao kv get -format=json "$path" 2>/dev/null)" || {
    echo "direnv: failed to read '$path'" >&2
    return 0
  }

  local key val
  while IFS=$'\t' read -r key val; do
    if [[ $key =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] && [[ -n $val ]]; then
      export "$key=$val"
    fi
  done < <(printf '%s' "$secrets" | jq -r '.data.data // {} | to_entries[] | [.key, (.value | tostring)] | @tsv')
}
