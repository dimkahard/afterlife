#!/bin/bash
set -u
project="$(cd "$(dirname "$0")/.." && pwd)"
: "${XDG_DATA_HOME:?set isolated data directory}"
log="${TMPDIR:-/tmp}/afterlife-skinned-proxy-live.log"
"${GODOT_BIN:-godot}" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/skinned_hero_proxy_live.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 120); do grep -q READY_PROXY_RUN "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then echo FAIL_PROXY_WINDOW; cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window" keydown d
for i in $(seq 1 100); do grep -q READY_PROXY_STOP "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool keyup d
for i in $(seq 1 100); do grep -q READY_PROXY_ATTACK "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xy=$(grep READY_PROXY_ATTACK "$log" | tail -1 | awk '{print $2 " " $3}')
read -r x y <<<"$xy"
xdotool mousemove --window "$window" "${x:-640}" "${y:-360}"
for i in $(seq 1 25); do grep -q PASS_PROXY_LIVE "$log" && break; kill -0 "$pid" 2>/dev/null || break; xdotool click 1; sleep .18; done
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
