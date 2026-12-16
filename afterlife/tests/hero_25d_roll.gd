extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.open_experimental_25d()
 await process_frame
 var exp = game.experiment_25d
 exp.set_process(false)
 var p = exp.game.player
 p.set_physics_process(false)
 exp._sync_actors(0.0)
 var hero = exp.proxies[p.get_instance_id()].model
 var pos: Vector2 = p.global_position
 var stamina: float = p.stamina
 p.aim_angle = 0.0
 p._try_dodge()
 assert(p.dodging and is_equal_approx(p.dodge_timer,0.32) and is_equal_approx(p.invuln,0.26))
 assert(is_equal_approx(p.stamina,stamina-22.0))
 for dir in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
  p.dodge_dir = dir
  for t in [0.0,0.25,0.5,0.75,1.0]:
   p.dodge_timer = p.DODGE_DURATION*(1.0-t)
   var saved_timer: float = p.dodge_timer
   hero.sync(p,exp.to_3d(pos),0.5)
   var expected: float = TAU*smoothstep(0.0,1.0,t)
   assert(absf(hero.roll_pivot.rotation.x-expected) < 0.0001)
   assert(absf(wrapf(hero.rotation.y-atan2(dir.x,dir.y),-PI,PI)) < 0.0001)
   assert(p.dodge_timer == saved_timer and p.global_position == pos and is_equal_approx(p.invuln,0.26))
 p.dodging = false
 p.state = p.S.IDLE
 hero.sync(p,exp.to_3d(pos),0.01)
 assert(hero.roll_pivot.rotation.x == 0.0)
 p.dodging = true
 p.dodge_timer = p.DODGE_DURATION * 0.5
 p.dead = true
 p.state = p.S.DEAD
 hero.sync(p,exp.to_3d(pos),0.01)
 assert(hero.animation_state == "death" and hero.roll_pivot.rotation.x == 0.0)
 print("PASS 3D roll follows real dodge duration/direction; interruption resets; combat state unchanged")
 game.close_experimental_25d()
 await process_frame
 game.queue_free()
 await process_frame
 quit(0)
