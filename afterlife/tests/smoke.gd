extends SceneTree
var game
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.mode == "menu")
	game.start_game()
	await process_frame
	assert(game.mode == "game" and game.player != null)
	print("PASS menu -> new run and player spawn")
	for i in range(30):
		game.recorder.tick(1.0 / 60.0, Vector2(220+i,360), 0.0, "run", Vector2.ZERO)
	game.recorder.record_event("attack", {"aim": 0.0, "combo": 0})
	var enemies = get_nodes_in_group("enemies")
	assert(enemies.size() > 0)
	var victim = enemies[0]
	var old_hp: float = victim.hp
	victim.take_damage(5, game.player, {})
	assert(victim.hp < old_hp)
	print("PASS enemy damage")
	game.on_player_died()
	assert(game.mode == "death")
	assert(root.get_node("SaveSys").get_echoes("fixed_room_00").size() == 1)
	game.start_game()
	await process_frame
	assert(get_nodes_in_group("echoes").size() == 1)
	var echo = get_nodes_in_group("echoes")[0]
	assert(echo.recording.events.size() == 1)
	await create_timer(0.2).timeout
	assert(echo.global_position.x > 220.0)
	print("PASS death -> save -> new run -> echo replay movement")
	for e in get_nodes_in_group("enemies"):
		e.take_damage(10000, game.player, {})
	await process_frame
	await process_frame
	assert(game.room_cleared)
	if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
	game.next_room()
	await process_frame
	assert(game.room_index == 1)
	assert(get_nodes_in_group("echoes").size() == 0)
	print("PASS combat clear -> room transition -> no incompatible echo")
	quit(0)
