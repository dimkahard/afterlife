#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-chest-live.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
data="${TMPDIR:-/tmp}/afterlife-chest-live-data"
rm -rf "$data"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-live-config" XDG_DATA_HOME="$data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/treasure_chest_live_input_25d.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_CHEST_OPEN "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window"
for i in $(seq 1 30); do grep -q READY_CHEST_PICKUP "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool key f; sleep .2; done
for i in $(seq 1 30); do grep -q PASS_LIVE_CHEST "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool key f; sleep .2; done
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
