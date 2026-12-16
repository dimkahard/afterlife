extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	root.get_node("SaveSys").reset_all()
	game.selected_weapon = "abyssal_staff"
	game.start_game()
	await process_frame
	var enemies = get_nodes_in_group("enemies")
	for e in enemies: e.set_physics_process(false)
	var target = enemies[0]
	game.player.global_position = Vector2(250,360)
	target.global_position = Vector2(550,360)
	game.player.aim_angle = 0
	game.player.stats["crit"] = 0.0
	var hp: float = target.hp
	game.player._try_light()
	game.player._do_hit()
	assert(target.hp == hp)
	await create_timer(0.65).timeout
	assert(target.hp < hp)
	print("PASS staff damage arrives as a projectile rather than instant long-range melee")
	var r = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":5.0,"s":[[0,250,360,0,"idle"],[5,250,360,0,"idle"]],"e":[]})
	var ghost = load("res://scripts/echo/echo_ghost.gd").new()
	ghost.setup(r,0,Vector2.ZERO,root.get_node("GameState").stats)
	game.world.add_child(ghost)
	ghost.set_physics_process(false)
	ghost._fire_event(0,[0,"attack",{"aim":0.0,"weapon":"abyssal_staff","windup":0.2,"resolved":true,"damage":12.0}])
	var count := 0
	for c in game.world.get_children():
		if "from_echo" in c and c.from_echo: count += 1
	assert(count == 0)
	ghost._physics_process(0.21)
	for c in game.world.get_children():
		if "from_echo" in c and c.from_echo: count += 1
	assert(count == 1)
	print("PASS echo staff bolt waits for recorded windup")
	game.queue_free()
	await process_frame
	quit(0)
