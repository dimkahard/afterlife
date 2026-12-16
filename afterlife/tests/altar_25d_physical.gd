extends SceneTree
# Run under Xvfb with actual X keyboard and pointer events, not emitted signals.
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
 # Only set up the scene; real input opens and chooses the altar.
 game.room_cleared = true
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 exp._advance_room()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 game.room_cleared = true
 game.player.set_physics_process(false)
 game.player.global_position = game.altar_sprite.global_position
 print("READY_ALTAR_PHYSICAL")
 var deadline = Time.get_ticks_msec() + 12000
 while game.mode != "altar" and Time.get_ticks_msec() < deadline: await process_frame
 if game.mode != "altar" or not paused:
  print("FAIL_ALTAR_OPEN")
  quit(1)
  return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://altar_25d_gui_preview.png")
 print("READY_CANCEL_PHYSICAL")
 deadline = Time.get_ticks_msec() + 12000
 while game.mode == "altar" and Time.get_ticks_msec() < deadline: await process_frame
 if game.mode != "game" or paused or not game.altar_used or not root.get_node("GameState").curses.is_empty():
  print("FAIL_ALTAR_CANCEL")
  quit(1)
  return
 # Reset only the altar state to repeat the test in the same isolated scene.
 game.altar_used = false
 print("READY_REOPEN_PHYSICAL")
 deadline = Time.get_ticks_msec() + 12000
 while game.mode != "altar" and Time.get_ticks_msec() < deadline: await process_frame
 if game.mode != "altar" or not paused:
  print("FAIL_ALTAR_REOPEN")
  quit(1)
  return
 print("READY_CHOICE_PHYSICAL")
 deadline = Time.get_ticks_msec() + 12000
 while game.mode == "altar" and Time.get_ticks_msec() < deadline: await process_frame
 if game.mode != "game" or paused or not game.altar_used or root.get_node("GameState").curses.is_empty():
  print("FAIL_ALTAR_CHOICE curses=",root.get_node("GameState").curses," paused=",paused," mode=",game.mode)
  quit(1)
  return
 print("PASS_ALTAR_PHYSICAL choice=",root.get_node("GameState").curses)
 main.close_experimental_25d()
 await process_frame
 quit(0)
