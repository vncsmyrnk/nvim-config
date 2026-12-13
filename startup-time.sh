#!/usr/bin/env bash
set -euo pipefail

log_file="$(mktemp "${TMPDIR:-/tmp}/nvim-startup.XXX")"
trap 'rm -f "$log_file"' EXIT INT TERM

nvim --startuptime "$log_file" +qa >/dev/null
awk '/^[0-9.]+  [0-9.]+: --- NVIM STARTED ---/ { a++; if (a == 2) { print $1; exit } }' "$log_file"
