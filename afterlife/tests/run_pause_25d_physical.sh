#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-pause-physical.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-pause-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-pause-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/pause_25d_physical.gd >"$log" 2>&1 &
pid=$!
wait_marker() { for i in $(seq 1 130); do grep -q "$1" "$log" && return 0; kill -0 "$pid" 2>/dev/null || break; sleep .1; done; return 1; }
if ! wait_marker READY_PAUSE_INPUT; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
xdotool windowfocus --sync "$window" key Escape
if wait_marker READY_PAUSE_SETTINGS; then xdotool mousemove --window "$window" 500 523 click 1; fi
if wait_marker READY_PAUSE_RETURN; then xdotool key Escape; fi
if wait_marker READY_PAUSE_RESUME; then xdotool mousemove --window "$window" 200 523 click 1; fi
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
