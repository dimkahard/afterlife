extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var saves = root.get_node("SaveSys")
	saves.reset_all()
	game.start_game()
	game.room_index = 2
	game.make_room()
	await process_frame
	var hero = game.player
	var boss = get_nodes_in_group("bosses")[0]
	boss.set_physics_process(false)
	hero.set_physics_process(false)
	boss.global_position = Vector2(700,360)
	hero.global_position = Vector2(870,360)
	boss.phase = 2
	boss.attack_count = 1
	boss._physics_process(0.016)
	assert(boss.state == "windup" and boss.chosen_pattern == "charge")
	var original_hp: float = hero.hp
	boss._resolve_windup([hero])
	assert(boss.state == "dash")
	for i in 20: boss._physics_process(1.0 / 60.0)
	assert(boss.global_position.x > 750.0 and hero.hp < original_hp)
	print("PASS Executioner warns before a directional charge that moves and damages")
	boss.state = "chase"
	boss.target = hero
	boss.phase = 3
	boss._start_windup("impact")
	var zones := []
	for node in game.world.get_children():
		if node.get_script() == load("res://scripts/enemies/danger_zone.gd"): zones.append(node)
	assert(not zones.is_empty())
	var zone = zones.back()
	boss.take_damage(100000, hero, {})
	zone._physics_process(0.01)
	assert(zone.is_queued_for_deletion())
	print("PASS pending boss impact is cancelled if the attacker dies")
	game.room_index = 5
	game.make_room()
	await process_frame
	boss = get_nodes_in_group("bosses")[0]
	boss.set_physics_process(false)
	boss.phase = 3
	for i in 3: boss._observe_player_attack(0,0.0,false)
	assert(boss.counter_ready and boss._choose_pattern(90.0) == "counter")
	print("PASS Hollow Knight prepares a telegraphed counter after repeated attacks")
	game.room_index = 8
	game.make_room()
	await process_frame
	boss = get_nodes_in_group("bosses")[0]
	boss.set_physics_process(false)
	hero = game.player
	hero.global_position = Vector2(760,320)
	boss.target = hero
	boss._start_windup("leap")
	boss._resolve_windup([])
	assert(boss.global_position.distance_to(hero.global_position) < 1.0)
	print("PASS Abyssal Beast follows a telegraphed leap target")
	game.room_index = 11
	game.make_room()
	await process_frame
	boss = get_nodes_in_group("bosses")[0]
	boss.set_physics_process(false)
	var maximum: float = boss.max_hp
	boss.take_damage(maximum * 0.31, game.player, {})
	assert(boss.phase == 2)
	assert(boss.sprite.animation == "idle_p2")
	boss.take_damage(maximum * 0.28, game.player, {})
	assert(boss.phase == 3)
	assert(boss.sprite.animation == "idle_p3")
	boss.take_damage(maximum * 0.24, game.player, {})
	assert(boss.phase == 4)
	assert(boss.sprite.animation == "idle_p3")
	assert(boss.sprite.sprite_frames.get_frame_texture("idle_p3", 0) != boss.sprite.sprite_frames.get_frame_texture("idle", 0))
	assert(boss.summons == 2)
	print("PASS Hollow King reaches four distinct health phases and summons guards")
	game.queue_free()
	await process_frame
	quit(0)
