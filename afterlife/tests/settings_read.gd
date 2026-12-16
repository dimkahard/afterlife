extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var s = root.get_node("Settings")
	assert(absf(s.music_volume - 0.37) < 0.001 and absf(s.sfx_volume - 0.61) < 0.001)
	assert(s.resolution_index == 1 and not s.vsync and s.invert_aim_y)
	assert(absf(s.gamepad_deadzone - 0.33) < 0.001)
	assert(s.key_bindings["move_up"] == KEY_T)
	var found_t := false
	var pad := false
	for event in InputMap.action_get_events("move_up"):
		if event is InputEventKey and event.physical_keycode == KEY_T: found_t = true
		if event is InputEventJoypadMotion: pad = true
	assert(found_t and pad)
	print("PASS settings and keyboard binding restored in a separate process")
	quit(0)
