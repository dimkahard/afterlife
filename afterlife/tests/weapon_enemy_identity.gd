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
	hero.stats["crit"] = 0.0
	hero.global_position = Vector2(450,360)
	hero.aim_angle = 0.0
	var foes = get_nodes_in_group("enemies")
	for f in foes:
		f.set_physics_process(false)
		f.global_position = Vector2(1100,600)
	var foe = foes[0]
	foe.global_position = hero.global_position + Vector2.from_angle(1.4) * 55
	var hp: float = foe.hp
	hero.weapon_id = "broken_blade"
	hero.combo_index = 0
	hero._hit_done = false
	hero.heavy_pending = false
	hero._do_hit()
	assert(foe.hp == hp)
	hero.weapon_id = "reaper"
	hero._hit_done = false
	hero._do_hit()
	assert(foe.hp < hp)
	print("PASS scythe hits a wide angle that the sword cannot")
	foe.global_position = hero.global_position + Vector2(35,0)
	foe.hp = foe.max_hp
	hero.weapon_id = "twin_daggers"
	hero.combo_index = 0
	hero._hit_done = false
	hero._do_hit()
	var normal: float = foe.max_hp - foe.hp
	foe.hp = foe.max_hp
	hero.combo_index = 3
	hero._hit_done = false
	hero._do_hit()
	assert(absf((foe.max_hp-foe.hp) - normal * 1.6) < 0.01)
	print("PASS fourth dagger hit has the promised finisher multiplier")
	foe.hp = foe.max_hp
	hero.weapon_id = "broken_blade"
	hero.combo_index = 0
	hero._hit_done = false
	hero._do_hit()
	var sword_normal: float = foe.max_hp - foe.hp
	foe.hp = foe.max_hp
	hero.combo_index = 2
	hero._hit_done = false
	hero._do_hit()
	assert(absf((foe.max_hp-foe.hp) - sword_normal * 1.35) < 0.01)
	print("PASS sword third hit has a distinct finisher")
	hero.weapon_id = "abyssal_staff"
	hero.heavy_pending = true
	hero._hit_done = false
	hero._do_hit()
	var staff_bolt
	for node in game.world.get_children():
		if "pierce" in node and node.pierce: staff_bolt = node
	assert(staff_bolt != null and staff_bolt.from_player)
	staff_bolt.set_physics_process(false)
	var another = foes[1]
	foe.hp = foe.max_hp
	another.hp = another.max_hp
	foe.global_position = Vector2(500,360)
	another.global_position = Vector2(540,360)
	staff_bolt.global_position = foe.global_position
	staff_bolt._physics_process(0)
	assert(foe.hp < foe.max_hp and not staff_bolt.is_queued_for_deletion())
	staff_bolt.global_position = another.global_position
	staff_bolt._physics_process(0)
	assert(another.hp < another.max_hp)
	print("PASS staff heavy bolt pierces multiple targets")
	var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"v":1,"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,450,360,0,"idle"],[10,450,360,0,"idle"]],"e":[]})
	var ghost = load("res://scripts/echo/echo_ghost.gd").new()
	ghost.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
	game.world.add_child(ghost)
	ghost.global_position = hero.global_position
	ghost.set_physics_process(false)
	foe.hp = foe.max_hp
	foe.global_position = hero.global_position + Vector2.from_angle(1.4) * 55
	ghost._fire_event(0,[0,"attack",{"weapon":"reaper","aim":0.0,"windup":0.0,"resolved":true,"resolved_damage":5.0,"actual_reach":84.0,"arc":1.75}])
	ghost._swing_timer = 0.01
	ghost._update_swing_hit()
	assert(foe.hp < foe.max_hp)
	ghost._fire_event(1,[0,"attack",{"weapon":"abyssal_staff","aim":0.0,"windup":0.0,"resolved":true,"resolved_damage":5.0,"actual_reach":420.0,"pierce":true}])
	ghost._swing_timer = 0.01
	ghost._update_swing_hit()
	var piercing_echo := false
	for node in game.world.get_children():
		if "from_echo" in node and node.from_echo and node.pierce: piercing_echo = true
	assert(piercing_echo)
	print("PASS Echo replays recorded weapon arc and staff piercing")
	var fighter_script = load("res://scripts/enemies/fighter.gd")
	var wraith = fighter_script.new()
	wraith.kind = "wraith"
	game.world.add_child(wraith)
	wraith.set_physics_process(false)
	wraith.state = "chase"
	wraith.age = 0.5
	var whp: float = wraith.hp
	wraith.take_damage(8,hero,{})
	assert(wraith.hp == whp)
	wraith.state = "windup"
	wraith.take_damage(8,hero,{})
	assert(wraith.hp == whp-8)
	var hunter = fighter_script.new()
	hunter.kind = "hunter"
	game.world.add_child(hunter)
	hunter.set_physics_process(false)
	hunter.attack_count = 1
	assert(hunter._choose_pattern(160.0) == "charge")
	print("PASS wraith phases defensively and hunter selects a lunge")
	game.queue_free()
	await process_frame
	quit()
