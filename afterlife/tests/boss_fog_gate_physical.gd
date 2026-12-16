extends SceneTree
## Run with Xvfb/xdotool: actual walking and keyboard interaction.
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
 game.room_cleared = true
 for enemy in get_nodes_in_group("enemies"): enemy.queue_free()
 await process_frame
 exp._advance_room()
 await process_frame
 for enemy in get_nodes_in_group("enemies"): enemy.queue_free()
 await process_frame
 game.room_cleared = true
 game.player.global_position = exp.BOSS_GATE_POSITION - Vector2(140,0)
 print("READY_WALK_FOG")
 var deadline := Time.get_ticks_msec()+12000
 while not exp._near_boss_fog() and Time.get_ticks_msec() < deadline: await process_frame
 if not exp._near_boss_fog() or game.room_index != 1:
  print("FAIL_FOG_WALK pos=",game.player.global_position)
  quit(1)
  return
 print("READY_RELEASE_FOG")
 # Script waits for runner to release movement before allowing the interaction.
 deadline = Time.get_ticks_msec()+12000
 while Input.is_action_pressed("move_right") and Time.get_ticks_msec() < deadline: await process_frame
 if Input.is_action_pressed("move_right"):
  print("FAIL_FOG_RELEASE")
  quit(1)
  return
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://boss_fog_gate_preview.png")
 print("READY_ENTER_FOG")
 deadline = Time.get_ticks_msec()+12000
 while game.room_index == 1 and Time.get_ticks_msec() < deadline: await process_frame
 if game.room_id() != "fixed_room_02":
  print("FAIL_FOG_ENTRY room=",game.room_index," pos=",game.player.global_position)
  quit(1)
  return
 print("PASS_FOG_PHYSICAL real walk and F into fixed boss room")
 main.close_experimental_25d()
 await process_frame
 quit()
