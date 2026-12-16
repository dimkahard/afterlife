extends SceneTree
func _initialize(): call_deferred("run")
func wait_mode(game, mode_: String) -> bool:
 var end := Time.get_ticks_msec() + 12000
 while game.mode != mode_ and Time.get_ticks_msec() < end:
  await process_frame
 return game.mode == mode_
func run():
 root.get_node("SaveSys").reset_all()
 var settings = root.get_node("Settings")
 settings.reset_bindings()
 settings.language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var game = main.experiment_25d.game
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 print("READY_PAUSE_INPUT")
 if not await wait_mode(game,"paused"): fail("pause key"); return
 for i in 3: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://pause_25d_preview.png")
 print("READY_PAUSE_SETTINGS")
 if not await wait_mode(game,"settings_paused"): fail("settings click"); return
 print("READY_PAUSE_RETURN")
 if not await wait_mode(game,"paused"): fail("settings escape"); return
 print("READY_PAUSE_RESUME")
 if not await wait_mode(game,"game"): fail("resume click"); return
 if paused: fail("tree still paused"); return
 print("PASS_PAUSE_PHYSICAL Escape, settings click, Escape back and resume click")
 main.close_experimental_25d()
 await process_frame
 quit()
func fail(s: String):
 print("FAIL_PAUSE_PHYSICAL ",s)
 paused = false
 quit(1)
