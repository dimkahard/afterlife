extends SceneTree
## Deterministic stationary dummy drill: real timers, stamina, strikes and bolts.
## Not a simulated victory in a real encounter; enemy AI and crits are disabled.
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	root.get_node("SaveSys").reset_all()
	root.get_node("Settings").blood_enabled = false
	game.start_game()
	await process_frame
	for e in get_nodes_in_group("enemies"):
		e.set_physics_process(false)
		e.global_position = Vector2(1150,600)
	var hero = game.player
	hero.set_physics_process(false)
	hero.recorder = null
	hero.global_position = Vector2(400,360)
	hero.aim_angle = 0.0
	var state = root.get_node("GameState")
	var bolt_script = load("res://scripts/player/soul_bolt.gd")
	for weapon in ["broken_blade", "reaper", "twin_daggers", "abyssal_staff"]:
		state.weapon_id = weapon
		state.recompute_stats()
		hero._refresh_stats()
		hero.stats["crit"] = 0.0
		hero.stamina = hero.max_stamina
		hero.stam_regen_delay = 0.0
		hero.combo_window = 0.0
		hero.combo_index = 0
		hero.attacking = false
		hero.state = hero.S.IDLE
		var dummy = load("res://scripts/enemies/fighter.gd").new()
		dummy.kind = "brute"
		game.world.add_child(dummy)
		dummy.set_physics_process(false)
		dummy.global_position = Vector2(440,360)
		var elapsed := 0.0
		var attacks := 0
		var dt := 1.0 / 60.0
		while elapsed < 60.0 and not dummy.dead:
			if not hero.attacking and hero.stamina >= float(DB.WEAPONS[weapon]["stam"]):
				hero._try_light()
				attacks += 1
			hero._update_timers(dt)
			for node in game.world.get_children():
				if node.get_script() == bolt_script and not node.is_queued_for_deletion():
					node.set_physics_process(false)
					node._physics_process(dt)
			elapsed += dt
		assert(dummy.dead and elapsed > 0.0 and elapsed < 60.0)
		print("DRILL weapon=%s dummy_hp=130 time=%.2fs attacks=%d remaining_stamina=%.1f" % [weapon,elapsed,attacks,hero.stamina])
		dummy.queue_free()
		for node in game.world.get_children():
			if node.get_script() == bolt_script and not node.is_queued_for_deletion(): node.queue_free()
		await process_frame
	print("PASS stationary timing drill: stamina and all four weapon damage paths work")
	game.queue_free()
	await process_frame
	quit()
