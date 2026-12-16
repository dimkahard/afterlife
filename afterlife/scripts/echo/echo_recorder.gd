extends RefCounted
## EchoRecorder: compact event-based recording of player actions within one room.
## Sampled keyframes (10 Hz) for position + discrete events with timestamps.
## All coordinates are relative to room origin for replay portability.

const SAMPLE_INTERVAL := 0.1

var room_id: String = ""
var geometry_id: String = ""
var time: float = 0.0
var samples: Array = []   # [t, x, y, dir, anim_state] compact
var events: Array = []    # [t, type, data_dict]
var _last_sample: float = -1.0
var _last_pos := Vector2.ZERO
var _active: bool = false

func start(room: String, geometry: String = "") -> void:
	room_id = room
	geometry_id = geometry
	time = 0.0
	samples.clear()
	events.clear()
	_last_sample = -1.0
	_active = true

func stop() -> void:
	_active = false

# Capture a terminal position even if the room ended between sample ticks.
func finish(pos: Vector2, dir: float, anim_state: String, origin: Vector2) -> void:
	if not _active: return
	var relative := pos - origin
	var last_time: float = float(samples.back()[0]) if not samples.is_empty() else -0.01
	var final_time := maxf(snappedf(time, 0.01), last_time + 0.01)
	time = maxf(time, final_time)
	samples.append([final_time, roundf(relative.x * 10.0) / 10.0, roundf(relative.y * 10.0) / 10.0, roundf(dir * 100.0) / 100.0, anim_state])
	_active = false

func is_active() -> bool:
	return _active

func record_event(type: String, data: Dictionary = {}) -> int:
	if not _active:
		return -1
	events.append([snappedf(time, 0.001), type, data])
	return events.size() - 1

## Called every physics tick with player state.
func tick(delta: float, pos: Vector2, dir: float, anim_state: String, origin: Vector2) -> void:
	if not _active:
		return
	time += delta
	if time - _last_sample >= SAMPLE_INTERVAL:
		_last_sample = time
		var rel := pos - origin
		samples.append([
			snappedf(time, 0.01),
			roundf(rel.x * 10.0) / 10.0,
			roundf(rel.y * 10.0) / 10.0,
			roundf(dir * 100.0) / 100.0,
			anim_state,
		])
		_last_pos = pos

## Serialize for save (compact).
func to_dict() -> Dictionary:
	return {
		"v": 1,
		"room": room_id,
		"geometry": geometry_id,
		"t": snappedf(time, 0.01),
		"s": samples,
		"e": events,
	}

static func from_dict(d: Dictionary) -> RefCounted:
	var r = load("res://scripts/echo/echo_recorder.gd").new()
	r.room_id = d.get("room", "")
	r.geometry_id = d.get("geometry", "")
	r.time = d.get("t", 0.0)
	r.samples = d.get("s", [])
	r.events = d.get("e", [])
	r._active = false
	return r

## Estimated memory footprint for debugging.
func size_info() -> String:
	return "room=%s samples=%d events=%d t=%.1fs" % [room_id, samples.size(), events.size(), time]
