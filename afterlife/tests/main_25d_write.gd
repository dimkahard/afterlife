extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 exp.set_process(false)
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 var id: String = game.pending_rewards[1]
 game.reward_prompt.get_node("Reward_"+id).pressed.emit()
 assert(not save.writes_suspended and save.data.run.upgrades.has(id))
 # Known key is valid and written with real normal checkpoint serialization.
 save.data.meta.story_flags["test_25d_choice"] = id
 save.save_game()
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS persistent 2.5D checkpoint written across processes")
 quit()
