extends SceneTree
## Use after staging a persistent pending choice in the same XDG_DATA_HOME.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 if main.mode != "finale_25d":
  print("FAIL_CONTROLLER_RECOVERY mode=",main.mode)
  quit(1); return
 print("READY_CONTROLLER_CHOICE")
 var deadline := Time.get_ticks_msec()+10000
 while main.mode == "finale_25d" and main.finale_controller.screen.chosen == "" and Time.get_ticks_msec() < deadline:
  await process_frame
 if main.mode != "finale_25d" or main.finale_controller.screen.chosen != "release":
  print("FAIL_CONTROLLER_CHOICE")
  quit(1); return
 print("READY_CONTROLLER_RETURN")
 deadline = Time.get_ticks_msec()+10000
 while main.mode == "finale_25d" and Time.get_ticks_msec() < deadline: await process_frame
 var save = root.get_node("SaveSys")
 if main.mode != "menu" or save.data.meta.stats.wins != 1 or save.data.meta.endings != ["release"] or save.data.has("finale"):
  print("FAIL_CONTROLLER_RETURN mode=",main.mode)
  quit(1); return
 print("PASS_CONTROLLER_INPUT real keyboard through restored finale, saved choice and menu return")
 main.queue_free()
 await process_frame
 quit()
