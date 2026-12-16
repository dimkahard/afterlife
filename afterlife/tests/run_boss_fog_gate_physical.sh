#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-fog-physical.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-fog-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-fog-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/boss_fog_gate_physical.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_WALK_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" keydown d
for i in $(seq 1 100); do grep -q READY_RELEASE_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool keyup d
for i in $(seq 1 100); do grep -q READY_ENTER_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool key f
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
