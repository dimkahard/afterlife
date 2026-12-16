extends SceneTree
func _initialize(): call_deferred("run")
func zones(world):
	return world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and not n.is_queued_for_deletion())
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game.start_game()
	await process_frame
	game.player.set_physics_process(false)
	game.player.global_position = Vector2(1000,500)
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	var echo = load("res://tests/support/fake_echo.gd").new()
	echo.position = Vector2(360,340)
	game.world.add_child(echo)
	var echo2 = load("res://tests/support/fake_echo.gd").new()
	echo2.position = Vector2(365,340) # co-located recordings must not stack zones
	game.world.add_child(echo2)
	var script = load("res://scripts/enemies/fighter.gd")
	var exec = script.new()
	exec.boss = true
	exec.kind = "executioner"
	game.world.add_child(exec)
	exec.set_physics_process(false)
	exec.target = game.player
	exec.phase = 2
	exec.attack_count = 2
	assert(exec._choose_pattern(250.0) == "sentence")
	exec._start_windup("sentence")
	var zs = zones(game.world)
	assert(zs.size() == 2) # 2 coincident echoes + distant hero
	for z in zs: z.set_physics_process(false)
	var zone = zs[0]
	var initial_delay: float = zone.delay
	zone._physics_process(initial_delay * 0.5)
	var elapsed: float = zone.elapsed
	exec.stagger = 1.0
	zone._physics_process(1.0)
	assert(zone.elapsed == elapsed and not zone.exploded)
	exec.stagger = 0.0
	zone._physics_process(initial_delay * 0.51)
	assert(zone.exploded and echo.hp < 100 and echo.last_dispersal == 3.0)
	for z in zs: z.queue_free()
	print("PASS Executioner marks Echo positions without stacking; telegraph pauses under stagger")
	echo.hp = 100.0
	echo.dispersed = false
	echo2.dispersed = true
	var beast = script.new()
	beast.boss = true
	beast.kind = "abyssal_beast"
	game.world.add_child(beast)
	beast.set_physics_process(false)
	beast.phase = 2
	beast.target = game.player
	assert(beast._choose_pattern(200.0) == "rift")
	beast._start_windup("rift")
	zs = zones(game.world)
	assert(zs.size() == 1 and zs[0].global_position == echo.global_position)
	zone = zs[0]
	zone.set_physics_process(false)
	zone._physics_process(zone.delay + 0.01)
	assert(echo.last_dispersal == 5.0)
	assert(absf(echo.hp - (100.0 - beast.damage * 0.8 * 1.35)) < 0.01)
	zone.queue_free()
	print("PASS Beast rift focuses an actual Echo and increases damage and dispersal")
	var king = script.new()
	king.boss = true
	king.kind = "hollow_king"
	game.world.add_child(king)
	king.set_physics_process(false)
	king.phase = 2
	king.target = game.player
	assert(king._choose_pattern(250.0) == "crown")
	king._start_windup("crown")
	zs = zones(game.world)
	assert(zs.size() == 4)
	for z in zs:
		z.set_physics_process(false)
		assert(z.global_position.distance_to(game.player.global_position) > z.radius)
	king.dead = true
	for z in zs:
		z._physics_process(0.01)
		assert(z.is_queued_for_deletion())
	print("PASS King crown leaves the marked centre safe and cancels when he dies")
	var abomination = script.new()
	abomination.kind = "abomination"
	game.world.add_child(abomination)
	abomination.set_physics_process(false)
	abomination.global_position = Vector2(850,500)
	abomination.target = game.player
	abomination.attack_count = 2
	assert(abomination._choose_pattern(150.0) == "rupture")
	abomination._start_windup("rupture")
	zs = zones(game.world)
	assert(zs.size() == 2)
	assert(absf(zs[1].delay-zs[0].delay-0.28) < 0.001)
	assert(zs[0].global_position.distance_to(zs[1].global_position) >= 95.0)
	print("PASS Abomination warns two sequential spatially distinct ruptures")
	game.queue_free()
	await process_frame
	quit()
