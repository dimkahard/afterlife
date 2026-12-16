extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var saves = root.get_node("SaveSys")
	var state = root.get_node("GameState")
	saves.reset_all()
	game.selected_weapon = "reaper"
	game.start_game()
	await process_frame
	assert(game.has_checkpoint() and not saves.data["run"]["cleared"])
	game.show_pause()
	assert(paused and game.mode == "paused")
	game.resume_game()
	assert(not paused and game.mode == "game")
	game.show_menu()
	await process_frame
	saves.load_game()
	game.continue_game()
	await process_frame
	assert(state.weapon_id == "reaper" and game.room_index == 0)
	assert(get_nodes_in_group("enemies").size() == 2)
	print("PASS checkpoint restores uncleared room, equipment and pause/resume")
	game.recorder.record_event("attack", {"aim": 0.0, "combo": 0})
	for enemy in get_nodes_in_group("enemies"): enemy.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared and saves.data["run"]["cleared"])
	var shard_count: int = state.shards()
	var hp: float = game.player.hp
	assert(shard_count > 0)
	game.show_menu()
	await process_frame
	saves.load_game()
	game.continue_game()
	await process_frame
	assert(game.room_cleared and get_nodes_in_group("enemies").is_empty())
	assert(state.shards() == shard_count and abs(game.player.hp - hp) < 0.01)
	game.check_clear()
	assert(state.shards() == shard_count)
	if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
	game.next_room()
	await process_frame
	assert(game.room_index == 1 and not saves.data["run"]["cleared"])
	assert(game.finished_recordings[0]["e"].size() == 1)
	print("PASS cleared-room recording survives checkpoint and transition")
	print("PASS cleared checkpoint restores without double reward, then advances")
	game.player.invuln = 0
	game.player.take_damage(100000, null, {})
	assert(not game.has_checkpoint())
	print("PASS death immediately invalidates checkpoint")
	game.queue_free()
	await process_frame
	quit(0)
