extends SceneTree
## Staged slowed visual audit; real Fighter timers, no forced damage, no RNG.
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var king = get_nodes_in_group("bosses")[0]
 var player = game.player
 exp.set_process(false)
 king.set_physics_process(false)
 player.set_physics_process(false)
 king.global_position = Vector2(640,360)
 player.global_position = Vector2(585,360)
 player.aim_angle = 0
 king.target = player
 king._start_windup("melee")
 exp.camera.position = exp.CAMERA_OFFSET+Vector3(-.43,0,0)
 exp.camera.size = 5.2
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/king_swing_frames"))
 for frame in 36:
  if frame <= 22:
   king.state = "windup"
   king.timer = king.windup_total * (1.0-float(frame)/22.0)
  else:
   king.state = "recover"
   king.timer = king.recover*(1.0-float(frame-22)/13.0)
  exp._sync_actors(0)
  exp._draw_telegraphs()
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://tests/king_swing_frames/frame_%02d.png" % frame)
 print("PASS staged King swing frames")
 main.close_experimental_25d()
 await process_frame
 quit()
