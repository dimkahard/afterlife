extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 exp.set_process(false)
 var state = root.get_node("GameState")
 var recorder = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":6.0,"s":[[0,300,300,0,"idle"],[2,400,300,PI/2,"run"],[6,400,300,PI/2,"idle"]],"e":[[0,"attack",{"weapon":"reaper","aim":0.6,"windup":0.2,"resolved":true}]]})
 var ghosts: Array = []
 for i in 5:
  var ghost = load("res://scripts/echo/echo_ghost.gd").new()
  ghost.setup(recorder,i,Vector2.ZERO,state.stats)
  game.world.add_child(ghost)
  ghost.set_physics_process(false)
  ghost.global_position = Vector2(300+i*80,300)
  ghost._time = 1.0
  ghost._sample_idx = 0
  ghost._current_state = "run"
  ghosts.append(ghost)
 exp._sync_actors(0.1)
 var materials := []
 for i in 5:
  var ghost = ghosts[i]
  var proxy: Dictionary = exp.proxies[ghost.get_instance_id()]
  assert(proxy.has("echo_model") and not proxy.has("body"))
  var model = proxy.echo_model
  assert(model.animation_state == "run" and model.spectral_materials.size() > 0)
  assert(model.position.distance_to(exp.to_3d(ghost.global_position)) < 0.001)
  assert(absf(model.visual_aim - PI/4) < 0.001)
  assert(model.spectral_tint == ghost.tint_color)
  materials.append(model.spectral_materials[0])
 assert(materials[0] != materials[1])
 var ghost = ghosts[0]
 var model = exp.proxies[ghost.get_instance_id()].echo_model
 var old_pos: Vector2 = ghost.global_position
 var old_time: float = ghost._time
 ghost._fire_event(0,recorder.events[0])
 model.sync_echo(ghost,exp.to_3d(ghost.global_position),0.01)
 assert(model.animation_state == "attack_windup" and model.weapons.scythe.visible)
 assert(is_equal_approx(model.visual_aim,ghost._swing_aim))
 ghost._swing_timer = 0.04
 model.sync_echo(ghost,exp.to_3d(ghost.global_position),0.01)
 assert(model.animation_state == "attack_active")
 assert(ghost.global_position == old_pos and is_equal_approx(ghost._time,old_time))
 ghost._swing_active = false
 ghost._current_state = "dodge"
 ghost.anim.play("dodge")
 ghost.anim.set_frame_and_progress(2,0.0)
 model.sync_echo(ghost,exp.to_3d(ghost.global_position),0.01)
 assert(model.animation_state == "dodge" and absf(model.roll_pivot.rotation.x-PI) < 0.01)
 ghost.dispersed = true
 model.sync_echo(ghost,exp.to_3d(ghost.global_position),0.01)
 assert(model.animation_state == "dispersed" and model.spectral_materials[0].albedo_color.a < 0.2)
 var hostile = load("res://scripts/bosses/mirror_echo.gd").new()
 hostile.setup(recorder,0,Vector2.ZERO,state.stats)
 game.world.add_child(hostile)
 hostile.set_physics_process(false)
 exp._sync_actors(0.01)
 var hostile_model = exp.proxies[hostile.get_instance_id()].echo_model
 assert(hostile_model.spectral_tint.r > 0.95 and hostile_model.spectral_tint.g < 0.3)
 var id: int = hostile.get_instance_id()
 hostile.free()
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id))
 print("PASS five 3D Echo proxies, real recorded aim/attack/dodge, dispersal, hostile tint and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
