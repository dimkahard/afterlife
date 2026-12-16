#!/bin/bash
set -u
project="$(cd "$(dirname "$0")/.." && pwd)"
: "${XDG_DATA_HOME:?set isolated data directory}"
log="${TMPDIR:-/tmp}/afterlife-menu-guard-live.log"
"${GODOT_BIN:-godot}" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/menu_return_guard_live.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 140); do grep -q READY_GUARD_EXIT "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then echo FAIL_GUARD_WINDOW; cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" keydown f
for i in $(seq 1 100); do grep -q READY_GUARD_SPAM "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .02; done
xdotool keyup f
for i in $(seq 1 5); do xdotool key space; sleep .06; done
xdotool mousemove --window "$window" 230 345 click 1
for i in $(seq 1 120); do grep -q READY_GUARD_INTENTIONAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key Return
wait "$pid"; rc=$?
grep -A2 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
