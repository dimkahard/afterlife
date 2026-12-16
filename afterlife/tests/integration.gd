extends SceneTree
var game
func _initialize(): call_deferred("run")
func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var saves = root.get_node("SaveSys")
	saves.reset_all()
	var record = {"v": 1, "room": "fixed_room_00", "geometry": "arena_1280x720_v1", "t": 1.0, "s": [[0.0, 700.0, 230.0, 0.0, "idle"], [1.0, 700.0, 230.0, 0.0, "idle"]], "e": [[0.1, "attack", {"aim": 0.0, "combo": 0}]]}
	for i in 5: saves.add_echo("fixed_room_00", record)
	saves.load_game()
	assert(saves.get_echoes("fixed_room_00").size() == 5)
	game.start_game()
	await process_frame
	var echoes = get_nodes_in_group("echoes")
	assert(echoes.size() == 5)
	var victim = get_nodes_in_group("enemies")[0]
	victim.global_position = Vector2(745,230)
	victim.set_physics_process(false)
	var initial: float = victim.hp
	await create_timer(0.32).timeout
	assert(victim.hp < initial)
	print("PASS five saved echoes, replay attack deals damage: %.1f -> %.1f" % [initial, victim.hp])
	for room in range(12):
		for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
			if not e.dead:
				# Forced progression test: make ethereal wraiths vulnerable before injecting damage.
				if e.kind == "wraith": e.age = 1.5
				if e.boss:
					e.take_damage(e.max_hp * 0.7, game.player, {})
					assert(e.phase >= 2)
				e.take_damage(100000, game.player, {})
		await process_frame
		# Hollow King phase changes can summon guards; defeat them too.
		for guard in get_nodes_in_group("enemies"):
			if not guard.dead: guard.take_damage(100000, game.player, {})
		await process_frame
		await process_frame
		assert(game.room_cleared)
		if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
		game.next_room()
		await process_frame
		if room < 11: assert(game.room_index == room + 1)
	assert(game.mode == "ending")
	print("PASS twelve room transitions, four boss phase transitions, ending trigger (forced damage)")
	game.queue_free()
	await process_frame
	quit(0)
