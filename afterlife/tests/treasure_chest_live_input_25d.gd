extends SceneTree
## Real keyboard input; room victory is deliberately staged.
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").reset_bindings()
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var arena = main.experiment_25d
 var game = arena.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 game.player.set_physics_process(false)
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 print("READY_CHEST_OPEN")
 var deadline := Time.get_ticks_msec()+10000
 while not game.chest_opened and Time.get_ticks_msec() < deadline: await process_frame
 if not game.chest_opened: print("FAIL_CHEST_OPEN"); quit(1); return
 print("READY_CHEST_PICKUP")
 deadline = Time.get_ticks_msec()+10000
 while root.get_node("GameState").loot_bag.is_empty() and Time.get_ticks_msec() < deadline: await process_frame
 if root.get_node("GameState").loot_bag.is_empty(): print("FAIL_CHEST_PICKUP"); quit(1); return
 print("PASS_LIVE_CHEST physical F opened chest then picked up actual item")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
