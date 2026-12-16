extends SceneTree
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
	var hero = game.player
	hero.set_physics_process(false)
	var enemies = get_nodes_in_group("enemies")
	for foe in enemies: foe.set_physics_process(false)
	var start_hp: float = hero.hp
	hero.take_damage(10, enemies[0], {})
	hero.take_damage(10, enemies[1], {})
	assert(absf(hero.hp - (start_hp - 10.0)) < 0.01)
	hero._update_timers(0.23)
	hero.take_damage(10, enemies[1], {})
	assert(absf(hero.hp - (start_hp - 20.0)) < 0.01)
	print("PASS simultaneous attacks do not stack during 0.22s hit recovery; later attacks can hit")
	hero.hit_invuln = 0
	hero.hp = hero.max_hp
	hero.state = hero.S.IDLE
	hero.stats["perfect_stam"] = 12.0
	hero.stamina = 72.0
	hero._try_dodge()
	var after_cost: float = hero.stamina
	hero.take_damage(10,enemies[0],{})
	hero.take_damage(10,enemies[1],{})
	assert(absf(hero.stamina - (after_cost + 12.0)) < 0.01 and hero.hp == hero.max_hp)
	print("PASS perfect dodge reward can trigger only once per dodge")
	hero.dodging = false
	hero.invuln = 0
	hero.state = hero.S.IDLE
	hero.stamina = 50.0
	hero._execute_ability("shadow_dash")
	var dash_stamina: float = hero.stamina
	hero.take_damage(10,enemies[0],{})
	assert(hero.stamina == dash_stamina)
	print("PASS Shadow Dash invulnerability does not grant a perfect-dodge reward")
	var far = enemies[0]
	var near = enemies[1]
	far.global_position = Vector2(380,360)
	near.global_position = Vector2(340,360)
	var far_hp: float = far.hp
	var near_hp: float = near.hp
	var bolt = load("res://scripts/player/soul_bolt.gd").new()
	bolt.speed = 500.0
	bolt.dmg = 3.0
	game.world.add_child(bolt)
	bolt.set_physics_process(false)
	bolt.global_position = Vector2(300,360)
	bolt._physics_process(0.2)
	assert(near.hp == near_hp - 3 and far.hp == far_hp and bolt.is_queued_for_deletion())
	var piercing = load("res://scripts/player/soul_bolt.gd").new()
	piercing.speed = 500
	piercing.dmg = 3
	piercing.pierce = true
	game.world.add_child(piercing)
	piercing.set_physics_process(false)
	piercing.global_position = Vector2(300,360)
	piercing._physics_process(0.2)
	assert(near.hp == near_hp - 6 and far.hp == far_hp - 3)
	print("PASS projectile sweeps long frames, hits nearest first and pierces only when intended")
	game.queue_free()
	await process_frame
	quit()
