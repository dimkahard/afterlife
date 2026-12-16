#!/bin/bash
set -u
log="${TMPDIR:-/tmp}/afterlife-inventory-drag.log"
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-godot}"
data="${TMPDIR:-/tmp}/afterlife-inventory-drag-data"
rm -rf "$data"
XDG_CONFIG_HOME="${TMPDIR:-/tmp}/afterlife-live-config" XDG_DATA_HOME="$data" "$godot" --path "$project" --audio-driver Dummy --resolution 1280x720 --script res://tests/inventory_drag_live_input.gd >"$log" 2>&1 &
pid=$!
for i in $(seq 1 150); do grep -q READY_DRAG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
window=$(xdotool search --pid "$pid" --onlyvisible | head -1)
if [ -z "$window" ]; then cat "$log"; kill "$pid" 2>/dev/null; exit 1; fi
xdotool windowfocus --sync "$window"
# Armor dropped on a weapon slot must not equip.
xdotool mousemove --window "$window" 149 470 mousedown 1
for xy in '150 435' '155 400' '160 350' '165 275'; do
 set -- $xy; xdotool mousemove --window "$window" "$1" "$2"; sleep .15
done
xdotool mouseup 1
for i in $(seq 1 50); do grep -q READY_VALID_DRAG "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep .1; done
xdotool mousemove --window "$window" 149 470 mousedown 1
for xy in '180 450' '230 420' '290 390' '360 350' '430 320' '500 290' '600 260'; do
 set -- $xy; xdotool mousemove --window "$window" "$1" "$2"; sleep .15
done
if [ -n "${DRAG_SCREENSHOT:-}" ]; then import -window "$window" "$DRAG_SCREENSHOT"; fi
xdotool mouseup 1
wait "$pid"; rc=$?
grep -A3 -E 'READY|PASS|FAIL|SCRIPT ERROR' "$log"
exit "$rc"
