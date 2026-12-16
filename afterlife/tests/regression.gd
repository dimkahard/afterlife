extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var saves = root.get_node("SaveSys")
	saves.reset_all()
	game.selected_weapon = "reaper"
	game.choice_e = 2
	game.start_game()
	await process_frame
	var state = root.get_node("GameState")
	assert(state.weapon_id == "reaper")
	assert(state.abilities["e"] == "blood_pact")
	assert(game.player.weapon_id == "reaper")
	game.show_settings()
	assert(game.mode == "settings")
	game.mode = "game"
	game.make_room()
	print("PASS loadout selection and settings screen")
	game.player.hp = 57
	for e in get_nodes_in_group("enemies"): e.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	var hp: float = game.player.hp
	if not game.pending_rewards.is_empty():
		# This test verifies death, not the separate one-time survival upgrade.
		var choices: Array = game.pending_rewards.filter(func(id): return id != "soul_shield")
		game.choose_room_reward(choices[0])
	game.next_room()
	await process_frame
	assert(abs(game.player.hp - hp) < 0.01)
	print("PASS health preserved across room transition")
	var p = game.player
	var zone = load("res://scripts/enemies/danger_zone.gd").new()
	zone.position = p.global_position
	zone.delay = 0.05
	zone.damage = 10
	zone.source = zone
	game.world.add_child(zone)
	var before: float = p.hp
	await create_timer(0.12).timeout
	assert(p.hp < before)
	print("PASS telegraphed zone damages player at detonation")
	p.invuln = 0
	await create_timer(0.25).timeout # let the hit-recovery window expire
	p.take_damage(100000, zone, {})
	assert(p.dead)
	await create_timer(1.75).timeout
	assert(game.mode == "death")
	assert(saves.get_echoes("fixed_room_01").size() == 1)
	print("PASS actual player death triggers persistent room recording")
	game.queue_free()
	await process_frame
	quit(0)
