extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	root.get_node("SaveSys").reset_all()
	game.start_game()
	game.room_index = 1
	game.make_room()
	await process_frame
	assert(is_instance_valid(game.hearth) and not game.hearth.active)
	game.player.global_position = game.hearth.global_position
	assert(not game.rest_at_hearth())
	for enemy in get_nodes_in_group("enemies"):
		if enemy.kind == "wraith": enemy.age = 1.5
		enemy.take_damage(10000,game.player,{})
	await process_frame
	await process_frame
	assert(game.room_cleared and game.hearth.active)
	if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
	game.player.global_position = Vector2(900,500)
	assert(not game.rest_at_hearth())
	game.player.global_position = game.hearth.global_position
	game.player.hp = 13.0
	game.player.stamina = 8.0
	game.player.cooldowns["shadow_dash"] = 2.0
	var shards: int = root.get_node("GameState").shards()
	var input := InputEventAction.new()
	input.action = "interact"
	input.pressed = true
	game._unhandled_input(input)
	assert(game.hearth_used and game.player.hp == game.player.max_hp)
	assert(game.player.stamina == game.player.max_stamina and game.player.cooldowns.is_empty())
	assert(root.get_node("GameState").shards() == shards)
	assert(game.room_index == 1 and not game.rest_at_hearth())
	assert(game.recorder.events.back()[2]["object"] == "echo_hearth")
	assert(root.get_node("SaveSys").data["run"]["hearth_used"])
	game._unhandled_input(input)
	assert(game.room_index == 1) # used hearth doesn't unexpectedly advance
	print("PASS hearth requires clearance and proximity, heals once and records interaction")
	print("PASS saved checkpoint contains consumed hearth without repeat reward")
	game.queue_free()
	await process_frame
	quit()
