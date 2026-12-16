extends SceneTree
## Xvfb physical Escape/mouse/Escape: no synthetic UI signals.
func _initialize(): call_deferred("run")
func wait_until(condition: Callable, seconds: float) -> bool:
 var end := Time.get_ticks_msec() + int(seconds*1000.0)
 while Time.get_ticks_msec() < end:
  if condition.call(): return true
  await process_frame
 return false
func run():
 root.get_node("Settings").reset_bindings()
 root.get_node("Settings").language = "ru"
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var arena = main.experiment_25d
 var game = arena.game
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 game.player.set_physics_process(false)
 print("READY_CHRONICLE_PAUSE")
 if not await wait_until(func(): return game.mode == "paused", 12):
  print("FAIL_CHRONICLE_PAUSE")
  quit(1)
  return
 print("READY_CHRONICLE_CLICK")
 if not await wait_until(func(): return game.chronicle_is_open(), 12):
  print("FAIL_CHRONICLE_OPEN")
  quit(1)
  return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://chronicle_25d_ru_preview.png")
 if not paused or game.pause_ui.get_node("ChronicleScreen/Entry0").disabled:
  print("FAIL_CHRONICLE_CONTENT")
  quit(1)
  return
 print("READY_CHRONICLE_BACK")
 if not await wait_until(func(): return not game.chronicle_is_open(), 12):
  print("FAIL_CHRONICLE_BACK")
  quit(1)
  return
 if not paused or game.mode != "paused":
  print("FAIL_CHRONICLE_UNPAUSED")
  quit(1)
  return
 print("READY_CHRONICLE_RESUME")
 if not await wait_until(func(): return game.mode == "game" and not paused, 12):
  print("FAIL_CHRONICLE_RESUME")
  quit(1)
  return
 print("PASS_CHRONICLE_LIVE physical pause, mouse open, escape closes, escape resumes")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
