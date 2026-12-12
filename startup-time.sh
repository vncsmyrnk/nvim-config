#!/usr/bin/env bash
set -euo pipefail

log_file="$(mktemp "${TMPDIR:-/tmp}/nvim-startup.XXX")"
cleanup() {
  rm -rf "$log_file"
}
trap cleanup EXIT

nvim --startuptime "$log_file" +qa >/dev/null
grep -oP '^[0-9.]+  [0-9.]+: --- NVIM STARTED ---' "$log_file" | awk 'NR==2{ print $1 }'
