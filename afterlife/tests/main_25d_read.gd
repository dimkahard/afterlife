extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var id: String = str(save.data.meta.story_flags.get("test_25d_choice",""))
 assert(id != "" and save.data.run.upgrades.has(id) and save.data.run.cleared)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.continue_from_menu()
 await process_frame
 var exp = main.experiment_25d
 assert(exp.persistent_run and exp.resume_checkpoint and exp.game.room_index == 0 and exp.game.room_cleared)
 assert(root.get_node("GameState").run_upgrades.has(id) and not save.writes_suspended)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS persistent 2.5D checkpoint restored in a fresh process")
 quit()
