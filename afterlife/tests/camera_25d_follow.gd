extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.camera_25d_close = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var p = exp.game.player
 p.set_physics_process(false)
 var rec = exp.game.recorder.to_dict()
 assert(is_equal_approx(exp.camera.size,8.8))
 seed(1234)
 var rng_expected := randi()
 seed(1234)
 for target in [Vector2(90,100),Vector2(1190,100),Vector2(1190,620),Vector2(90,620),Vector2(640,360)]:
  p.global_position = target
  exp._update_camera(2.0)
  var player_screen: Vector2 = exp.camera.unproject_position(exp.to_3d(target))
  assert(player_screen.x >= 60 and player_screen.x <= 1220 and player_screen.y >= 60 and player_screen.y <= 660)
  for world_point in [target, Vector2(150,150),Vector2(1050,550),Vector2(640,360)]:
   var screen_point: Vector2 = exp.camera.unproject_position(exp.to_3d(world_point))
   assert(exp.screen_to_arena(screen_point).distance_to(world_point) < 0.02)
 assert(randi() == rng_expected)
 assert(JSON.stringify(exp.game.recorder.to_dict()) == JSON.stringify(rec))
 p.global_position = Vector2(1190,360)
 exp._update_camera(2.0)
 assert(exp.camera_focus.x > 1.0)
 settings.camera_25d_close = false
 exp._update_camera(2.0)
 assert(is_equal_approx(exp.camera.size,13.8) and exp.camera_focus.length() < 0.01)
 for world_point in [Vector2(100,100),Vector2(1180,620),Vector2(640,360)]:
  assert(exp.screen_to_arena(exp.camera.unproject_position(exp.to_3d(world_point))).distance_to(world_point) < 0.02)
 settings.camera_25d_close = true
 exp._update_camera(2.0)
 exp._restart()
 assert(exp.camera_focus == Vector2.ZERO and exp.camera.position == exp.CAMERA_OFFSET)
 print("PASS close/wide camera: follow bounds, moved-camera aim mapping, unchanged RNG/recording and restart")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
