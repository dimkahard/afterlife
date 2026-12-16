extends SceneTree
const Recorder = preload("res://scripts/echo/echo_recorder.gd")
func _initialize() -> void:
	var r = Recorder.new()
	r.start("arena_01", "geometry_v1")
	for i in range(120):
		r.tick(1.0 / 60.0, Vector2(i, i * 0.5), 0.0, "run", Vector2(10, 20))
		if i == 60:
			r.record_event("attack", {"aim": 0.0, "heavy": false})
	r.stop()
	var text = JSON.stringify(r.to_dict())
	var loaded = Recorder.from_dict(JSON.parse_string(text))
	assert(loaded.room_id == "arena_01")
	assert(loaded.geometry_id == "geometry_v1")
	assert(loaded.samples.size() >= 18 and loaded.samples.size() <= 21)
	assert(loaded.events.size() == 1 and loaded.events[0][1] == "attack")
	assert(abs(loaded.time - 2.0) < 0.01)
	print("PASS recorder: JSON roundtrip, room and geometry IDs, sample cadence, attack timestamp, duration")
	quit()
