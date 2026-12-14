#!/usr/bin/env bash

set -euo pipefail

: "${EXTRA_FILES_JSON:?EXTRA_FILES_JSON is required}"

command -v jq >/dev/null || {
  echo "jq is required" >&2
  exit 1
}

while IFS= read -r entry; do
  src="$(jq -r '.src' <<<"$entry")"
  dest="$(jq -r '.dest' <<<"$entry")"
  mode="$(jq -r '.mode' <<<"$entry")"

  if [[ ! -f $src ]]; then
    echo "Extra file does not exist: $src" >&2
    exit 1
  fi

  if [[ $dest != /* || $dest == *"/../"* ]]; then
    echo "Invalid destination: $dest" >&2
    exit 1
  fi

  if [[ ! $mode =~ ^0?[0-7]{3,4}$ ]]; then
    echo "Invalid file mode: $mode" >&2
    exit 1
  fi

  relative_dest="${dest#/}"

  install -D -m "$mode" "$src" "$relative_dest"

done < <(jq -c '.[]' <<<"$EXTRA_FILES_JSON")
