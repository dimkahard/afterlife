extends SceneTree
## Staged sequential samples of the actual boss windup/recovery code.
## Not a recording of a full fight; time is stepped to make details visible.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 root.get_node("Settings").language = "ru"
 root.get_node("Settings").camera_25d_close = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 exp.set_process(false)
 var player = game.player
 var boss = get_nodes_in_group("bosses")[0]
 player.set_physics_process(false)
 boss.set_physics_process(false)
 player.global_position = Vector2(585,360)
 boss.global_position = Vector2(690,360)
 boss.target = player
 boss.take_damage(340,player,{})
 boss._start_windup("impact")
 var zone = null
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/enemies/danger_zone.gd"):
   zone = child
   zone.set_physics_process(false)
 DirAccess.make_dir_recursive_absolute("/home/user/.cache/executioner_pose_frames")
 for i in 36:
  if i < 24:
   var t := float(i)/23.0
   boss.timer = boss.windup_total*(1.0-t)
   zone.elapsed = zone.delay*t
  else:
   if i == 24:
    boss._resolve_windup([player])
    zone._physics_process(zone.delay+0.001)
   var t := float(i-24)/11.0
   boss.timer = boss.recover*(1.0-t)
  exp._process(0.03)
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/home/user/.cache/executioner_pose_frames/%03d.png" % i)
 main.close_experimental_25d()
 await process_frame
 quit()
