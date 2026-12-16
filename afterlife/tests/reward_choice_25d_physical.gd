extends SceneTree
## Real GUI mouse click under Xvfb; enemies are defeated only to stage the UI.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.reset_bindings()
 settings.language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.player.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  enemy.take_damage(enemy.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if game.pending_rewards.size() != 3 or not is_instance_valid(game.reward_prompt):
  print("FAIL_REWARD_SETUP")
  quit(1)
  return
 var id: String = game.pending_rewards[1]
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://reward_choice_25d_preview.png")
 print("READY_REWARD_PHYSICAL expected=",id)
 var deadline := Time.get_ticks_msec()+12000
 while not game.pending_rewards.is_empty() and Time.get_ticks_msec() < deadline: await process_frame
 if not game.pending_rewards.is_empty() or not root.get_node("GameState").run_upgrades.has(id) or game.world.process_mode != Node.PROCESS_MODE_PAUSABLE:
  print("FAIL_REWARD_CLICK chosen=",root.get_node("GameState").run_upgrades)
  quit(1)
  return
 print("PASS_REWARD_PHYSICAL actual mouse click selected ",id)
 main.close_experimental_25d()
 await process_frame
 quit()
