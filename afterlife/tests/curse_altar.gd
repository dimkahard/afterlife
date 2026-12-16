extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var save = root.get_node("SaveSys")
	var state = root.get_node("GameState")
	save.reset_all()
	game.start_game()
	game.room_index = 1
	game.make_room()
	await process_frame
	game.show_curse_altar()
	assert(game.mode == "game")
	for enemy in get_nodes_in_group("enemies"):
		if enemy.kind == "wraith": enemy.age = 1.5 # forced-damage setup
		enemy.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared)
	game.show_curse_altar()
	assert(game.mode == "game")
	game.player.global_position = game.altar_sprite.global_position
	var damage: float = state.stats["damage"]
	var max_hp: float = game.player.max_hp
	game.show_curse_altar()
	assert(game.mode == "altar" and paused)
	game.choose_curse("wrath")
	assert(not paused and game.mode == "game" and game.altar_used)
	assert(state.curses.has("wrath") and state.stats["damage"] > damage)
	assert(game.player.max_hp < max_hp and game.player.hp <= game.player.max_hp)
	assert(save.data["run"]["altar_used"])
	assert(game.recorder.events.back()[1] == "interact")
	print("PASS altar requires clearance and proximity; curse applies bonus, penalty and event")
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(game.altar_used and state.curses.has("wrath"))
	game.player.global_position = game.altar_sprite.global_position
	game.show_curse_altar()
	assert(game.mode == "game" and state.curses.size() == 1)
	print("PASS altar cannot be reused after checkpoint reload")
	game.queue_free()
	await process_frame
	quit(0)
