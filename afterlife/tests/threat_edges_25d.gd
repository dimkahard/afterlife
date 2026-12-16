extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "hunter"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 game.player.set_physics_process(false)
 var overlay = exp.threat_edges
 # A visible central enemy is not replaced by a marker.
 enemy.global_position = Vector2(640,360)
 overlay.update_threats(exp.camera,exp,[enemy])
 assert(overlay.indicators.is_empty())
 # A threat beyond the screen has a marker at the near edge.
 enemy.global_position = Vector2(1200,360)
 enemy.state = "windup"
 overlay.update_threats(exp.camera,exp,[enemy])
 assert(overlay.indicators.size() == 1 and overlay.indicators[0].urgent)
 assert(overlay.indicators[0].direction.x > 0.9 and overlay.indicators[0].position.x > 1200.0)
 enemy.state = "chase"
 overlay.update_threats(exp.camera,exp,[enemy])
 assert(not overlay.indicators[0].urgent)
 # After the camera follows, the same threat is back on screen.
 game.player.global_position = Vector2(1190,360)
 exp._update_camera(2.0)
 overlay.update_threats(exp.camera,exp,[enemy])
 assert(overlay.indicators.is_empty())
 enemy.dead = true
 enemy.global_position = Vector2(50,360)
 overlay.update_threats(exp.camera,exp,[enemy])
 assert(overlay.indicators.is_empty())
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":4.0,"s":[[0,50,360,0,"idle"],[4,50,360,0,"idle"]],"e":[]})
 var mirror = load("res://scripts/bosses/mirror_echo.gd").new()
 mirror.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(mirror)
 mirror.set_physics_process(false)
 mirror.global_position = Vector2(50,360)
 mirror._swing_active = true
 overlay.update_threats(exp.camera,exp,[mirror])
 assert(overlay.indicators.size() == 1 and overlay.indicators[0].urgent and overlay.indicators[0].direction.x < 0.0)
 print("PASS edge guidance: visible, offscreen, HUD-safe, urgent, camera follow and hostile Echo")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
