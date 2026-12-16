extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var save = root.get_node("SaveSys")
	save.reset_all()
	game.start_game()
	await process_frame
	var target = get_nodes_in_group("enemies")[0]
	target.set_physics_process(false)
	target.global_position = Vector2(350, 360)
	var record = {"v":1, "room":"fixed_room_00", "geometry":"arena_1280x720_v1", "t":2.0, "s":[[0.0,300.0,360.0,0.0,"idle"],[2.0,300.0,360.0,0.0,"idle"]], "e":[[0.2,"attack",{"weapon":"reaper","damage":26,"aim":0.0}],[1.5,"attack",{"weapon":"reaper","damage":26,"aim":0.0}]]}
	var r = load("res://scripts/echo/echo_recorder.gd").from_dict(record)
	var echo = load("res://scripts/echo/echo_ghost.gd").new()
	echo.setup(r, 0, Vector2.ZERO, root.get_node("GameState").stats)
	game.world.add_child(echo)
	echo.global_position = Vector2(300,360)
	echo.set_physics_process(false)
	echo.disperse(0.8)
	var hp: float = target.hp
	echo._physics_process(0.8)
	echo._physics_process(0.05)
	assert(echo._event_idx == 1 and target.hp == hp)
	print("PASS dispersed echo skips missed actions instead of firing backlog")
	echo._physics_process(0.7)
	echo._physics_process(0.1)
	assert(target.hp < hp and echo._swing_reach == 84.0)
	print("PASS recorded reaper uses its recorded damage and reach")
	game.queue_free()
	await process_frame
	quit(0)
