extends SceneTree
## Staged room and forced victory; physical keys drive the actual transition.
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").reset_bindings()
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 game.room_index = 11
 game.make_room()
 game.player.set_physics_process(false)
 var king = get_nodes_in_group("bosses")[0]
 king.set_physics_process(false)
 king.take_damage(king.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.room_cleared or game.pending_rewards.is_empty():
  print("FAIL_BRIDGE_SETUP")
  quit(1); return
 game.choose_room_reward(game.pending_rewards[0])
 game.player.global_position = Vector2(300,100)
 print("READY_BRIDGE_FINAL")
 var deadline := Time.get_ticks_msec()+12000
 while main.mode == "main_25d" and Time.get_ticks_msec() < deadline: await process_frame
 if main.mode != "finale_25d":
  print("FAIL_BRIDGE_ENTER mode=",main.mode," error=",arena.finale_error)
  quit(1); return
 print("READY_BRIDGE_CHOICE")
 deadline = Time.get_ticks_msec()+12000
 while main.mode == "finale_25d" and main.finale_controller.screen.chosen == "" and Time.get_ticks_msec() < deadline: await process_frame
 if main.mode != "finale_25d" or main.finale_controller.screen.chosen != "release":
  print("FAIL_BRIDGE_CHOICE")
  quit(1); return
 print("READY_BRIDGE_RETURN")
 deadline = Time.get_ticks_msec()+12000
 while main.mode == "finale_25d" and Time.get_ticks_msec() < deadline: await process_frame
 if main.mode != "menu" or save.data.meta.stats.wins != 1 or save.data.meta.endings != ["release"]:
  print("FAIL_BRIDGE_RETURN mode=",main.mode)
  quit(1); return
 print("PASS_BRIDGE_INPUT physical interact, final choice, epilogue and menu; staged victory")
 main.queue_free()
 await process_frame
 quit()
