extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 state.run_seed = 87342
 for e in get_nodes_in_group("enemies"): e.take_damage(10000,game.player,{})
 await process_frame
 await process_frame
 assert(game.pending_rewards.size() == 3)
 assert(save.data.run.pending_rewards == game.pending_rewards)
 print("PASS reward writer saved pending options: ",game.pending_rewards)
 game.queue_free()
 await process_frame
 quit(0)
