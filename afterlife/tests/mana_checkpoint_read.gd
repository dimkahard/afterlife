extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 assert(save.data.run.mana == 62 and save.data.run.cleared)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.continue_from_menu()
 var exp = main.experiment_25d
 exp.set_process(false)
 exp.game.player.set_physics_process(false)
 await process_frame
 var p = exp.game.player
 assert(p.uses_mana() and p.mana == 62 and p.max_mana == 87 and exp.game.room_cleared)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS staff mana and Mind upgrade restored in fresh process")
 quit()
