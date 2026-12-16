#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-altar-physical.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-altar-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-altar-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/altar_25d_physical.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_ALTAR_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" key c
for i in $(seq 1 100); do grep -q READY_CANCEL_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key Escape
for i in $(seq 1 100); do grep -q READY_REOPEN_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key c
for i in $(seq 1 100); do grep -q READY_CHOICE_PHYSICAL "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool mousemove --window "$window" 400 220 click 1
wait "$pid"; rc=$?
cat "$log" | grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR'
exit "$rc"
