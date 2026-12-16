extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.has_checkpoint())
	game.continue_game()
	await process_frame
	assert(game.room_index == 1 and root.get_node("GameState").weapon_id == "reaper")
	assert(game.finished_recordings.size() == 1)
	print("PASS checkpoint, equipment and completed-room recording restored in process B")
	game.queue_free()
	await process_frame
	quit(0)
