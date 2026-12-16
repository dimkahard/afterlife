extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var saves = root.get_node("SaveSys")
	saves.reset_all()
	var record = {"v":1,"room":"fixed_room_05","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,300,360,0,"idle"],[10,300,360,0,"idle"]],"e":[[0.1,"attack",{"weapon":"broken_blade","aim":0.0,"windup":0.1,"resolved":true,"resolved_damage":20.0}]]}
	saves.add_echo("fixed_room_05", record)
	game.start_game()
	game.room_index = 5
	game.make_room()
	await process_frame
	var echoes = get_nodes_in_group("echoes")
	assert(echoes.size() == 1)
	echoes[0].set_physics_process(false)
	var boss = get_nodes_in_group("bosses")[0]
	boss.set_physics_process(false)
	boss.take_damage(boss.max_hp * 0.4, game.player, {})
	var mirrors = get_nodes_in_group("hostile_echoes")
	assert(mirrors.size() == 1)
	var mirror = mirrors[0]
	mirror.set_physics_process(false)
	assert(mirror.recording == echoes[0].recording)
	assert(mirror.recording.room_id == "fixed_room_05")
	assert(get_nodes_in_group("echoes").size() == 1)
	print("PASS Hollow Knight reflects an actual compatible room recording")
	game.player.global_position = Vector2(345,360)
	game.player.invuln = 0
	var hp: float = game.player.hp
	mirror._physics_process(0.16)
	assert(game.player.hp < hp)
	var count: int = root.get_node("GameState").active_echo_count
	mirror._invuln = 0
	mirror.take_damage(100, game.player, {})
	assert(mirror.dead and get_nodes_in_group("hostile_echoes").is_empty())
	assert(root.get_node("GameState").active_echo_count == count)
	print("PASS reflected recorded attack hurts player; reflection can be destroyed without consuming allied Echo")
	game.queue_free()
	await process_frame
	quit(0)
