extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var settings = root.get_node("Settings")
	settings.language = "en"
	settings.blood_enabled = true
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game.show_settings()
	await process_frame
	var screen = game.ui.get_node("SettingsScreen")
	var lang: Button
	for child in screen.get_children():
		if child is Button and child.text.begins_with("LANGUAGE"): lang = child
	assert(lang != null)
	lang.pressed.emit()
	await process_frame
	assert(settings.language == "ru")
	var cf := ConfigFile.new()
	assert(cf.load("user://settings.cfg") == OK)
	assert(cf.get_value("interface", "language") == "ru")
	game.show_menu()
	await process_frame
	var found := false
	for child in game.ui.get_children():
		if child is Button and "НАСТРОЙКИ" in child.text: found = true
	assert(found)
	print("PASS language button saves Russian and rebuilds main menu")
	game.start_game()
	await process_frame
	var enemy = get_nodes_in_group("enemies")[0]
	enemy.set_physics_process(false)
	var before := get_nodes_in_group("blood_fx").size()
	enemy.take_damage(1,game.player,{})
	assert(get_nodes_in_group("blood_fx").size() == before + 1)
	settings.blood_enabled = false
	enemy.take_damage(1,game.player,{})
	assert(get_nodes_in_group("blood_fx").size() == before + 1)
	settings.save_settings()
	var loaded := ConfigFile.new()
	assert(loaded.load("user://settings.cfg") == OK and not loaded.get_value("video", "blood_enabled"))
	settings.blood_enabled = true
	for i in 40: enemy.take_damage(0,game.player,{})
	var active_fx := get_nodes_in_group("blood_fx").filter(func(node): return not node.is_queued_for_deletion())
	assert(active_fx.size() <= 32)
	print("PASS hit blood is visual, toggleable, persisted and bounded")
	var arena = game.world.get_child(0)
	assert(arena.floor_textures.size() == 6 and arena.floor_textures[0].get_width() == 32)
	assert(game.GEOMETRY == "arena_1280x720_v1")
	var atmosphere = null
	for node in game.world.get_children():
		if node.get_script() == load("res://scripts/world/atmosphere.gd"): atmosphere = node
	assert(atmosphere != null and atmosphere.motes.size() == 32 and atmosphere.glow != null)
	print("PASS new floors preserve original Echo geometry identifier")
	game.queue_free()
	await process_frame
	quit()
