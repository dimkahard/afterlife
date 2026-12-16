extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var save = root.get_node("SaveSys")
	var state = root.get_node("GameState")
	save.reset_all()
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.start_game()
	state.run_seed = 48271
	var a = game.roll_room_rewards()
	assert(a.size() == 3 and a == game.roll_room_rewards())
	assert(a[0] != a[1] and a[0] != a[2] and a[1] != a[2])
	state.run_seed += 1
	assert(a != game.roll_room_rewards())
	state.run_seed = 48271
	for e in get_nodes_in_group("enemies"): e.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared and game.pending_rewards == a)
	assert(state.run_upgrades.is_empty())
	assert(save.data.run.pending_rewards == a)
	assert(is_instance_valid(game.reward_prompt))
	assert(game.world.process_mode == Node.PROCESS_MODE_DISABLED)
	var frozen_position: Vector2 = game.player.global_position
	var frozen_time: float = game.recorder.time
	Input.action_press("move_right")
	await create_timer(0.15).timeout
	Input.action_release("move_right")
	assert(game.player.global_position == frozen_position and game.recorder.time == frozen_time)
	game.show_pause()
	assert(paused)
	game.resume_game()
	assert(not paused and game.world.process_mode == Node.PROCESS_MODE_DISABLED)
	game.next_room()
	assert(game.room_index == 0)
	game.choose_room_reward("not_a_reward")
	assert(game.pending_rewards == a)
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(game.pending_rewards == a and is_instance_valid(game.reward_prompt))
	assert(state.run_upgrades.is_empty())
	var selected: String = game.pending_rewards[1]
	var button = game.reward_prompt.get_node("Reward_" + selected)
	button.pressed.emit()
	assert(game.pending_rewards.is_empty())
	assert(game.world.process_mode == Node.PROCESS_MODE_PAUSABLE)
	assert(state.run_upgrades == [selected])
	assert(save.data.run.pending_rewards.is_empty() and save.data.run.upgrades == [selected])
	game.choose_room_reward(selected)
	game.check_clear()
	assert(state.run_upgrades == [selected])
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(game.pending_rewards.is_empty() and state.run_upgrades == [selected])
	assert(not selected in game.roll_room_rewards())
	game.next_room()
	assert(game.room_index == 1)
	print("PASS seeded choices, modal, invalid choice, no reroll, one-time award, checkpoint and continuation")
	game.queue_free()
	await process_frame
	quit(0)
