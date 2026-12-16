#!/bin/bash
set -u
project="$(cd "$(dirname "$0")/.." && pwd)"
log="${TMPDIR:-/tmp}/afterlife-finale-bridge-live.log"
: "${XDG_DATA_HOME:?set isolated data directory}"
"${GODOT_BIN:-godot}" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/finale_bridge_live_input.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 140); do grep -q READY_BRIDGE_FINAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then echo FAIL_BRIDGE_NO_WINDOW; cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" key f
for i in $(seq 1 100); do grep -q READY_BRIDGE_CHOICE "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key Down key Return
for i in $(seq 1 100); do grep -q READY_BRIDGE_RETURN "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key Return
wait "$pid"; rc=$?
grep -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
