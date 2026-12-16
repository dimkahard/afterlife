#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-citadel10-live.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-citadel10-live-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-citadel10-live-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/citadel10_live_input_25d.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_LIVE_ATTACK "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xy=$(grep READY_LIVE_ATTACK "$log" | tail -1 | awk '{print $2 " " $3}')
read -r x y <<<"$xy"
xdotool windowfocus --sync "$window" mousemove --window "$window" "$x" "$y"
# Repeat real clicks until the simulation observes actual damage.
for i in $(seq 1 30); do grep -q READY_LIVE_DODGE "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool click 1; sleep .18; done
for i in $(seq 1 80); do grep -q READY_LIVE_DODGE "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool keydown a
for i in $(seq 1 30); do
 grep -q PASS_LIVE_CITADEL10 "$log" && break
 kill -0 "$pid" 2>/dev/null || break
 xdotool key space
 sleep .15
done
xdotool keyup a
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
