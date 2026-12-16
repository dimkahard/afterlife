extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.has_checkpoint())
	game.continue_game()
	await process_frame
	assert(game.room_index == 1 and game.room_cleared and game.hearth_used)
	assert(game.hearth.active and game.hearth.used and get_nodes_in_group("enemies").is_empty())
	assert(game.player.hp == game.player.max_hp)
	game.player.global_position = game.hearth.global_position
	game.player.hp = 10
	assert(not game.rest_at_hearth() and game.player.hp == 10)
	assert(game.recorder.events.back()[2]["object"] == "echo_hearth")
	print("PASS consumed hearth and recording survive a separate process without respawning rewards")
	game.queue_free()
	await process_frame
	quit()
