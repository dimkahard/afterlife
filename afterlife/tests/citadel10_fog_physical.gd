extends SceneTree
## Stage a cleared checkpoint; then physically walk to and interact with the unlocked gate.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.reset_bindings()
 settings.language = "ru"
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.room_index = 10
 game.make_room()
 exp._sync_area_visuals()
 for enemy in get_nodes_in_group("enemies"): enemy.queue_free()
 await process_frame
 game.room_cleared = true
 game.pending_rewards.clear()
 game.player.global_position = exp.BOSS_GATE_POSITION - Vector2(140,0)
 print("READY_WALK_FOG")
 var deadline := Time.get_ticks_msec()+12000
 while not exp._near_boss_fog() and Time.get_ticks_msec() < deadline: await process_frame
 if not exp._near_boss_fog() or game.room_index != 10:
  print("FAIL_FOG_WALK")
  quit(1)
  return
 print("READY_RELEASE_FOG")
 deadline = Time.get_ticks_msec()+12000
 while Input.is_action_pressed("move_right") and Time.get_ticks_msec() < deadline: await process_frame
 for i in 30: await process_frame
 exp.boss_fog_gate.sync(exp,0.1)
 if not exp.boss_fog_gate.visible or not exp.boss_fog_gate.available or not exp.instructions.text.contains("ВОЙТИ В ТУМАН"):
  print("FAIL_GATE_STATE ",exp.instructions.text)
  quit(1)
  return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://citadel10_final_fog_preview.png")
 print("READY_ENTER_FOG")
 deadline = Time.get_ticks_msec()+12000
 while not Input.is_action_pressed("interact") and Time.get_ticks_msec() < deadline: await process_frame
 if not Input.is_action_pressed("interact"):
  print("FAIL_FOG_INPUT")
  quit(1)
  return
 for i in 12: await process_frame
 if game.room_index != 11 or game.mode != "game" or get_nodes_in_group("bosses").is_empty() or get_nodes_in_group("bosses")[0].kind != "hollow_king":
  print("FAIL_FOG_ENTRY")
  quit(1)
  return
 print("PASS_FINAL_FOG real walking and interaction enter the King arena")
 main.close_experimental_25d()
 await process_frame
 quit()
