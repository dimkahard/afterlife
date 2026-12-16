extends SceneTree
## Fixed-step real Fighter movement, not an interpolated visual-only fake.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_beast()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 var b = get_nodes_in_group("bosses")[0]
 b.set_physics_process(false)
 exp._sync_actors(0)
 var model = exp.proxies[b.get_instance_id()].enemy_model
 for index in 8:
  var direction := Vector2.from_angle(index*TAU/8.0)
  var start := Vector2(640,360)
  var dest := start+direction*250.0
  b.global_position = start
  b.dead = false
  b.stagger = 0.0
  b.state = "chase"
  p.global_position = dest
  p.hp = p.max_hp
  p.invuln = 0.0
  p.hit_invuln = 0.0
  b.target = p
  b._start_windup("leap")
  var zone = game.world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == b and not n.is_queued_for_deletion()).back()
  zone.set_physics_process(false)
  assert(zone.global_position.distance_to(dest) < 0.01)
  # Move after the snapshot: landing and warning never follow a new target.
  p.global_position = dest+direction.orthogonal()*130.0
  var previous: Vector2 = b.global_position
  var peak := 0.0
  var moving_steps := 0
  var elapsed := 0.0
  while b.state == "windup" and elapsed < 2.0:
   b._physics_process(1.0/60.0)
   zone._physics_process(1.0/60.0)
   elapsed += 1.0/60.0
   var distance: float = previous.distance_to(b.global_position)
   if distance > 0.01: moving_steps += 1
   assert(distance < 20.0)
   previous = b.global_position
   model.sync(b,exp.to_3d(b.global_position),0,exp.camera)
   peak = maxf(peak,model.model.position.y)
   assert(model.position.distance_to(exp.to_3d(b.global_position)) < 0.001)
   assert(zone.global_position.distance_to(dest) < 0.01)
  assert(b.state == "recover" and b.global_position.distance_to(dest) < 0.01)
  assert(moving_steps >= 15 and peak > 0.8 and absf(model.model.position.y) < 0.001)
  assert(zone.exploded and p.hp == p.max_hp)
  zone.free()
 # Stagger freezes BOTH the flight and its real warning clock.
 b.global_position = Vector2(550,360)
 p.global_position = Vector2(850,360)
 b.target = p
 b._start_windup("leap")
 var zone = game.world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == b and not n.is_queued_for_deletion()).back()
 zone.set_physics_process(false)
 b._physics_process(b.windup_total*0.60)
 zone._physics_process(b.windup_total*0.60)
 var pos: Vector2 = b.global_position
 var remaining: float = b.timer
 var zone_time: float = zone.elapsed
 b.stagger = 1.0
 b._physics_process(0.20)
 zone._physics_process(0.20)
 assert(b.global_position == pos and b.timer == remaining and zone.elapsed == zone_time)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Beast leap actual smooth movement, 8 directions, fixed warning, jump height, evasion and stagger")
 quit()
