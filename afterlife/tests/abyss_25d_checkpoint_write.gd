extends SceneTree
## Stage a legitimate room-07 checkpoint to verify persistence between processes.
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.room_index = 7
 game.make_room()
 exp._sync_area_visuals()
 assert(root.get_node("SaveSys").data.run.room_index == 7)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Abyss room-07 checkpoint written")
 quit()
