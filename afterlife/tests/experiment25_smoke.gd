extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var save = root.get_node("SaveSys")
	var state = root.get_node("GameState")
	save.reset_all()
	# Sentinel save and run state. Check disk as well as in-memory restoration.
	save.data.meta.shards = 123
	save.save_game()
	var save_before = save.data.duplicate(true)
	var disk_before = FileAccess.get_file_as_string("user://save.json")
	state.souls = 91
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.open_experimental_25d()
	await create_timer(0.2).timeout
	var exp = main.experiment_25d
	var game = exp.game
	assert(game.mode == "game" and save.writes_suspended)
	assert(game.room_id() == "fixed_room_00")
	assert(game.recorder.geometry_id == "arena_1280x720_v1")
	# Camera ground-plane mapping must recover simulation coordinates.
	for p in [Vector2(220,360),Vector2(640,360),Vector2(950,480)]:
		var screen: Vector2 = exp.camera.unproject_position(exp.to_3d(p))
		assert(exp.screen_to_arena(screen).distance_to(p) < 0.01)
	print("PASS 2.5D camera inverse projection")
	# Movement still uses the original collision world.
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	var player = game.player
	var start: Vector2 = player.global_position
	Input.action_press("move_right")
	await create_timer(0.25).timeout
	Input.action_release("move_right")
	assert(player.global_position.x > start.x + 10.0)
	print("PASS simulated movement")
	# Invoke the same input entry point with a projected aim at a target.
	var enemy = get_nodes_in_group("enemies")[0]
	enemy.global_position = player.global_position + Vector2(45,0)
	exp.set_process(false)
	player.external_aim_point = enemy.global_position
	player._read_aim()
	var hp: float = enemy.hp
	var attack := InputEventAction.new()
	attack.action = "attack"
	attack.pressed = true
	game.player._unhandled_input(attack)
	await create_timer(0.35).timeout
	assert(enemy.hp < hp)
	assert(game.recorder.events.any(func(e): return e[1] == "attack" and e[2].get("resolved",false)))
	print("PASS input action triggers recorded damaging hit")
	exp.set_process(true)
	# A death saves the attempt only in the sandbox, then retry spawns its Echo.
	var target_position: Vector2 = enemy.global_position
	game.player._die()
	await create_timer(1.8).timeout
	assert(game.mode == "death")
	assert(save.get_echoes("fixed_room_00").size() >= 1)
	exp._restart()
	await process_frame
	assert(state.active_echo_count >= 1)
	var retry_enemy = get_nodes_in_group("enemies").filter(func(n): return not n.is_queued_for_deletion())[0]
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	retry_enemy.global_position = target_position
	var retry_hp: float = retry_enemy.hp
	game.player.global_position = Vector2(150,550)
	await create_timer(1.0).timeout
	assert(exp.proxies.size() >= 4)
	assert(retry_enemy.hp < retry_hp)
	print("PASS death → sandboxed recording → retry Echo proxy and replay damage")
	main.close_experimental_25d()
	await process_frame
	assert(save.data == save_before and not save.writes_suspended)
	assert(state.souls == 91)
	assert(FileAccess.get_file_as_string("user://save.json") == disk_before)
	print("PASS memory state and disk save preserved")
	main.queue_free()
	await process_frame
	quit(0)
