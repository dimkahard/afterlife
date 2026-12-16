extends SceneTree
## Physical F, repeated Space, then an intentional Return after release.
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").reset_bindings()
 var save = root.get_node("SaveSys")
 save.reset_all()
 var before: Dictionary = save.data.duplicate(true)
 var disk: String = FileAccess.get_file_as_string(save.SAVE_PATH)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 print("READY_GUARD_EXIT")
 var deadline := Time.get_ticks_msec()+12000
 while not Input.is_action_pressed("interact") and Time.get_ticks_msec() < deadline: await process_frame
 if not Input.is_action_pressed("interact"):
  print("FAIL_GUARD_TRIGGER")
  quit(1)
  return
 main.close_experimental_25d()
 print("READY_GUARD_SPAM")
 deadline = Time.get_ticks_msec()+1100
 while Time.get_ticks_msec() < deadline:
  if main.mode != "menu" or save.data != before or FileAccess.get_file_as_string(save.SAVE_PATH) != disk:
   print("FAIL_GUARD_LEAK mode=",main.mode)
   quit(1)
   return
  await process_frame
 if is_instance_valid(main.get_node_or_null("MenuReturnGuard")):
  print("FAIL_GUARD_STUCK")
  quit(1)
  return
 print("READY_GUARD_INTENTIONAL")
 deadline = Time.get_ticks_msec()+10000
 while main.mode == "menu" and Time.get_ticks_msec() < deadline: await process_frame
 if main.mode != "main_25d" or save.data.run == null:
  print("FAIL_GUARD_INTENTIONAL mode=",main.mode)
  quit(1)
  return
 print("PASS_MENU_GUARD physical repeated Space/click cannot start a run; deliberate Return works after quiet period")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
