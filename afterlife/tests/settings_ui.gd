extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var settings = root.get_node("Settings")
	game.show_settings()
	await process_frame
	var screen = game.ui.get_node("SettingsScreen")
	assert(screen.page == "settings")
	screen.show_bindings()
	await process_frame
	assert(screen.page == "bindings")
	screen.pending_action = "move_up"
	var event := InputEventKey.new()
	event.physical_keycode = KEY_T
	event.keycode = KEY_T
	event.pressed = true
	screen._input(event)
	assert(settings.key_bindings["move_up"] == KEY_T)
	var new_key := InputEventKey.new()
	new_key.physical_keycode = KEY_T
	new_key.pressed = true
	var old_key := InputEventKey.new()
	old_key.physical_keycode = KEY_W
	old_key.pressed = true
	assert(new_key.is_action_pressed("move_up"))
	assert(not old_key.is_action_pressed("move_up"))
	print("PASS settings UI rebinding changes the actual input mapping")
	game.show_menu()
	await process_frame
	game.start_game()
	await process_frame
	settings.invert_aim_y = false
	Input.action_press("aim_up",1.0)
	game.player._read_aim()
	assert(game.player.aim_angle < 0)
	settings.invert_aim_y = true
	game.player._read_aim()
	assert(game.player.aim_angle > 0)
	Input.action_release("aim_up")
	print("PASS invert aim Y changes gamepad aim direction")
	game.show_pause()
	assert(paused and game.mode == "paused")
	game.show_paused_settings()
	await process_frame
	assert(paused and game.mode == "settings_paused")
	game.back_to_pause()
	assert(paused and game.mode == "paused")
	game.resume_game()
	assert(not paused and game.mode == "game")
	print("PASS settings can be opened and closed during a paused run")
	game.queue_free()
	await process_frame
	quit(0)
