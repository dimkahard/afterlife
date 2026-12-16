extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var settings = root.get_node("Settings")
	var audio = root.get_node("AudioMgr")
	assert(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0)
	assert(audio.music_players[0].bus == "Music" and audio.sfx_pool[0].bus == "SFX")
	settings.set_music_volume(0.0)
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	settings.set_music_volume(0.37)
	settings.set_sfx_volume(0.61)
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	assert(absf(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) - 0.37) < 0.01)
	settings.resolution_index = 1
	settings.vsync = false
	settings.gamepad_deadzone = 0.33
	settings.invert_aim_y = true
	settings.apply_control_settings()
	assert(absf(InputMap.action_get_deadzone("aim_up") - 0.33) < 0.001)
	assert(settings.rebind_key("move_up", KEY_S) != "")
	assert(settings.rebind_key("move_up", KEY_C) != "")
	assert(settings.rebind_key("move_up", KEY_T) == "")
	var found_t := false
	var found_pad := false
	for event in InputMap.action_get_events("move_up"):
		if event is InputEventKey and event.physical_keycode == KEY_T: found_t = true
		if event is InputEventJoypadMotion: found_pad = true
	assert(found_t and found_pad)
	settings.save_settings()
	print("PASS audio buses and mute, deadzone, duplicate/reserved key rejection, rebind preserves gamepad")
	print("PASS settings saved for separate-process reload")
	quit(0)
