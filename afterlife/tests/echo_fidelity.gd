extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	root.get_node("SaveSys").reset_all()
	game.start_game()
	await process_frame
	var player = game.player
	player.stats["crit"] = 0.0
	root.get_node("GameState").abilities["e"] = "blood_pact"
	var before: float = player.hp
	player._try_ability("e")
	assert(absf(player.hp - (before - player.max_hp * 0.12)) < 0.01)
	print("PASS blood pact pays its health cost once")
	player.state = player.S.IDLE
	player.cast_timer = 0
	player._try_light()
	var attack = game.recorder.events.back()[2]
	assert(attack["resolved"] == false)
	player._do_hit()
	assert(attack["resolved"] == true)
	assert(absf(attack["resolved_damage"] - player.stats["damage"] * 2.0) < 0.01)
	print("PASS active swing records actual boosted damage; windup starts unresolved")
	var enemy = get_nodes_in_group("enemies")[0]
	enemy.set_physics_process(false)
	enemy.global_position = Vector2(350, 360)
	var record = {"v":1,"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,300,360,0,"idle"],[10,300,360,0,"idle"]],"e":[]}
	var rec = load("res://scripts/echo/echo_recorder.gd").from_dict(record)
	var ghost = load("res://scripts/echo/echo_ghost.gd").new()
	ghost.setup(rec, 0, Vector2.ZERO, root.get_node("GameState").stats)
	game.world.add_child(ghost)
	ghost.global_position = Vector2(300,360)
	ghost.set_physics_process(false)
	var enemy_hp: float = enemy.hp
	ghost._fire_event(0,[0,"attack",{"weapon":"reaper","aim":0.0,"windup":0.05,"resolved":false}])
	ghost._physics_process(0.1)
	assert(enemy.hp == enemy_hp)
	print("PASS interrupted recorded windup cannot damage enemy")
	var ghp: float = ghost.hp
	ghost._fire_event(1,[0,"dodge",{}])
	ghost.take_damage(10,null,{})
	ghost.disperse(2)
	assert(ghost.hp == ghp and not ghost.dispersed)
	ghost._invuln = 0
	ghost.take_damage(10,null,{})
	assert(ghost.hp < ghp)
	print("PASS recorded dodge grants real invulnerability including dispersal")
	var projectile_count := 0
	ghost._ghost_ability("soul_strike",0.0,14.0)
	for child in game.world.get_children():
		if "from_echo" in child and child.from_echo: projectile_count += 1
	assert(projectile_count == 3)
	print("PASS echo Soul Strike launches three echo-owned bolts")
	game.queue_free()
	await process_frame
	quit(0)
