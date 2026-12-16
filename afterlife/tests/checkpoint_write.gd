extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	root.get_node("SaveSys").reset_all()
	game.selected_weapon = "reaper"
	game.start_game()
	await process_frame
	for enemy in get_nodes_in_group("enemies"): enemy.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared)
	if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
	game.next_room()
	await process_frame
	assert(game.room_index == 1)
	print("PASS checkpoint written in process A")
	game.queue_free()
	await process_frame
	quit(0)
