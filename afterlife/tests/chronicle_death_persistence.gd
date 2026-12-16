extends SceneTree
## A staged visit plus real death transaction, not a combat balance test.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 game.room_index = 6
 game.make_room()
 game.player.set_physics_process(false)
 assert(save.data.meta.story_flags.chronicle_abyss)
 game._commit_death()
 assert(save.data.run == null and save.data.meta.story_flags.chronicle_abyss)
 assert(save._read_json(save.SAVE_PATH).meta.story_flags.chronicle_abyss)
 main.close_experimental_25d()
 await process_frame
 main.confirm_new_game()
 await process_frame
 assert(main.experiment_25d.game.room_index == 0)
 assert(save.data.meta.story_flags.chronicle_abyss)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS region chronicle survives death transaction and a fresh run")
 quit()
