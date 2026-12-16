#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-mana-live.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-mana-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-mana-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/mana_live_input_25d.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_MANA_CAST "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window"
for i in $(seq 1 20); do grep -q PASS_MANA_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool key e; sleep .15; done
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
