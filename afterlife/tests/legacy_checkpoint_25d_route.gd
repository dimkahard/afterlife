extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 # Existing older checkpoint in a room not yet ported must not be clobbered.
 main.start_game()
 main.room_index = 11
 main.make_room()
 main.show_menu()
 await process_frame
 var before: Dictionary = save.data.run.duplicate(true)
 main.continue_from_menu()
 await process_frame
 assert(main.mode == "game" and not is_instance_valid(main.experiment_25d))
 assert(main.room_index == 11 and save.data.run.room_index == before.room_index)
 main.show_menu()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS unsupported old checkpoint opens original 2D path without loss")
 quit()
