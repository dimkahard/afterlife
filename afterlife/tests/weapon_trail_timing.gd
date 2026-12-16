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
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	game.player.set_physics_process(false)
	game.player._try_light()
	assert(get_nodes_in_group("weapon_trail").size() == 0)
	game.player._physics_process(0.11)
	assert(get_nodes_in_group("weapon_trail").size() == 1)
	var trail = get_nodes_in_group("weapon_trail")[0]
	assert(trail.allegiance == "player" and trail.weapon_id == "broken_blade")
	trail.queue_free()
	await process_frame
	var r = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":5.0,"s":[[0,250,360,0,"idle"],[5,250,360,0,"idle"]],"e":[]})
	for hostile in [false,true]:
		var path = "res://scripts/bosses/mirror_echo.gd" if hostile else "res://scripts/echo/echo_ghost.gd"
		var ghost = load(path).new()
		ghost.setup(r,0,Vector2.ZERO,root.get_node("GameState").stats)
		game.world.add_child(ghost)
		ghost.set_physics_process(false)
		ghost._fire_event(0,[0,"attack",{"aim":0.0,"weapon":"abyssal_staff","windup":0.2,"resolved":true}])
		ghost._physics_process(0.1)
		assert(get_nodes_in_group("weapon_trail").is_empty())
		ghost._physics_process(0.11)
		var trails = get_nodes_in_group("weapon_trail")
		assert(trails.size() == 1 and trails[0].weapon_id == "abyssal_staff")
		assert(trails[0].allegiance == ("hostile" if hostile else "echo"))
		trails[0].queue_free()
		await process_frame
		ghost._fire_event(1,[0,"attack",{"weapon":"reaper","windup":0.1,"resolved":false}])
		ghost._physics_process(0.2)
		assert(get_nodes_in_group("weapon_trail").is_empty())
		ghost.queue_free()
		await process_frame
	print("PASS weapon trails respect resolved attack timing and allegiance")
	game.queue_free()
	await process_frame
	quit(0)
