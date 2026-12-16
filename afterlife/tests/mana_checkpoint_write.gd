extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 save.data.meta.shards = 100
 assert(state.buy_upgrade("mind"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.selected_weapon = "abyssal_staff"
 main.confirm_new_game()
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 p._try_ability("e")
 assert(p.mana == 62)
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,p,{})
 await process_frame
 await process_frame
 assert(not game.pending_rewards.is_empty())
 game.choose_room_reward(game.pending_rewards[0])
 assert(save.data.run.mana == 62)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS actual spell mana written at cleared checkpoint")
 quit()
