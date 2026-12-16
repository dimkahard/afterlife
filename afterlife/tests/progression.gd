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
	game.room_index = 2
	state.run_seed = 8 # (8 + 2 * 71) % 15 = 0 -> Echo Shard
	game.make_room()
	await process_frame
	var boss = get_nodes_in_group("bosses")[0]
	boss.take_damage(100000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared and state.artifacts.has("echo_shard"))
	assert(state.stats["echo_dmg"] >= 0.30)
	assert(save.meta()["artifacts_found"].has("echo_shard"))
	assert(save.meta()["achievements"].has("executioner"))
	assert(int(save.stats()["bosses_killed"]) == 1)
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(state.artifacts.has("echo_shard") and state.stats["echo_dmg"] >= 0.30)
	print("PASS boss reward artifact effect, achievement, stats and checkpoint persistence")
	game.queue_free()
	await process_frame
	quit(0)
