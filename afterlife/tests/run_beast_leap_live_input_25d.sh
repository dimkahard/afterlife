#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-beast-leap-live.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-beast-leap-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-beast-leap-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/beast_leap_live_input_25d.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 160); do grep -q READY_LIVE_LEAP "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .05; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" keydown w
for i in $(seq 1 8); do
 grep -q PASS_LIVE_LEAP "$log" && break
 kill -0 "$pid" 2>/dev/null || break
 xdotool key space
 sleep .08
done
xdotool keyup w
wait "$pid"; rc=$?
grep -A2 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
