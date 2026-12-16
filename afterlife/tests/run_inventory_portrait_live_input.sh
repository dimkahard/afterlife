#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-inventory-live.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
data="${TMPDIR:-/tmp}/afterlife-inventory-live-data"
rm -rf "$data"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-live-config" XDG_DATA_HOME="$data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/inventory_portrait_live_input.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_SELECT "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window"
for i in $(seq 1 30); do grep -q READY_EQUIP "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool mousemove --window "$window" 149 472 click 1; sleep .2; done
for i in $(seq 1 30); do grep -q PASS_LIVE_INVENTORY "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool mousemove --window "$window" 886 514 click 1; sleep .2; done
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
