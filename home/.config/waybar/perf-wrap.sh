#!/usr/bin/env bash
set -euo pipefail
state="${XDG_RUNTIME_DIR:-/tmp}/waybar-perf-hidden"
json=0
[[ "${1:-}" == "--json" ]] && { json=1; shift; }
if [[ -e "$state" ]]; then
    (( json )) && printf '{"text":""}\n'
    exit 0
fi
exec "$@"
