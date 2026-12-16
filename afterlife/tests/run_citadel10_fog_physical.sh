#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-citadel10-fog.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-citadel10-fog-config" XDG_DATA_HOME="${TMPDIR:-/tmp}/afterlife-citadel10-fog-data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/citadel10_fog_physical.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_WALK_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" keydown d
for i in $(seq 1 120); do grep -q READY_RELEASE_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool keyup d
for i in $(seq 1 120); do grep -q READY_ENTER_FOG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool keydown f
sleep .4
xdotool keyup f
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
