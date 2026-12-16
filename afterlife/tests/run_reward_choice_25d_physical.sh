#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-reward-physical.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-reward-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-reward-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/reward_choice_25d_physical.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_REWARD_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" mousemove --window "$window" 640 330 click 1
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
