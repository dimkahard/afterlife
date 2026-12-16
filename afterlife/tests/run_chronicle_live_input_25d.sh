#!/bin/bash
set -u
project="$(cd "$(dirname "$0")/.." && pwd)"
: "${XDG_DATA_HOME:?set isolated data directory}"
log="${TMPDIR:-/tmp}/afterlife-chronicle-live.log"
"${GODOT_BIN:-godot}" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/chronicle_live_input_25d.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 140); do grep -q READY_CHRONICLE_PAUSE "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then echo FAIL_CHRONICLE_WINDOW; cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" key Escape
for i in $(seq 1 100); do grep -q READY_CHRONICLE_CLICK "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool mousemove --window "$window" 790 524 click 1
for i in $(seq 1 100); do grep -q READY_CHRONICLE_BACK "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key Escape
for i in $(seq 1 100); do grep -q READY_CHRONICLE_RESUME "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
sleep .4
xdotool key Escape
wait "$pid"; rc=$?
grep -A2 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
