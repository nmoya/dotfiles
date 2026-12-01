#!/usr/bin/env bash
state="${XDG_RUNTIME_DIR:-/tmp}/waybar-perf-hidden"
[[ -e "$state" ]] && rm -f "$state" || touch "$state"
pkill -SIGRTMIN+8 waybar 2>/dev/null || true
