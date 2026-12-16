extends SceneTree
## These checks measure the actual projected cutting edge, not just the arm
## angle. Visual geometry is approximate and never defines the hitbox.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var b = get_nodes_in_group("bosses")[0]
 var p = game.player
 b.set_physics_process(false)
 p.set_physics_process(false)
 b.global_position = Vector2(640,360)
 exp._sync_actors(0.01)
 var model = exp.proxies[b.get_instance_id()].enemy_model
 var grip = model.model.find_child("WeaponPivot",true,false)
 var head = model.model.find_child("AxeHeadPivot",true,false)
 var blade = model.model.find_child("Executioner's axe blade",true,false)
 var butt = model.model.find_child("Axe bottom cap",true,false)
 assert(head.get_parent() == grip and blade.get_parent() == head and butt.get_parent() == grip)
 assert(is_equal_approx(head.rotation.y,-PI/2.0))
 var weapon_start = grip.position
 for step in 32:
  var i := step % 8
  var distance: float = [40.0,60.0,80.0,95.0][step / 8]
  var direction := Vector2.from_angle(TAU*float(i)/8.0)
  p.global_position = b.global_position + direction*distance
  p.hp = p.max_hp
  p.hit_invuln = 0
  p.invuln = 0
  b.target = p
  b._start_windup("melee")
  b.timer = 0.000001
  seed(911)
  var expected := randi()
  seed(911)
  model.sync(b,exp.to_3d(b.global_position),0.0,exp.camera)
  assert(randi() == expected and grip.position == weapon_start)
  var target: Vector3 = exp.to_3d(p.global_position)
  var edge: Vector3 = blade.to_global(Vector3(0.45,0.0,0.0))
  var hand: Vector3 = grip.global_position
  var pommel: Vector3 = butt.global_position
  var edge_distance := Vector2(edge.x-target.x,edge.z-target.z).length()
  var butt_distance := Vector2(pommel.x-target.x,pommel.z-target.z).length()
  # Geometry remains cosmetic; at sampled distances the edge must land
  # close to the target and substantially closer than the end of the haft.
  assert(edge_distance * exp.UNIT < 10.0)
  assert(edge_distance < butt_distance*0.15)
  assert(Vector2(edge.x-hand.x,edge.z-hand.z).dot(direction) > 1.0)
  var hp: float = p.hp
  b._resolve_windup([p])
  model.sync(b,exp.to_3d(b.global_position),0.0,exp.camera)
  var edge_after: Vector3 = blade.to_global(Vector3(0.45,0,0))
  assert(p.hp < hp and edge.distance_to(edge_after) < 0.01)
 # Target movement after windup must not rotate the blade toward a new point
 # or produce a hit outside the simulation's locked warning sector.
 p.global_position = b.global_position + Vector2(80,0)
 b.target = p
 b._start_windup("melee")
 b.timer = 0.000001
 model.sync(b,exp.to_3d(b.global_position),0.0,exp.camera)
 var committed_edge: Vector3 = blade.to_global(Vector3(0.45,0,0))
 p.global_position = b.global_position + Vector2(0,150)
 model.sync(b,exp.to_3d(b.global_position),0.0,exp.camera)
 assert(committed_edge.distance_to(blade.to_global(Vector3(0.45,0,0))) < 0.001)
 p.hp = p.max_hp
 p.hit_invuln = 0
 p.invuln = 0
 b._resolve_windup([p])
 assert(p.hp == p.max_hp)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS real cutting edge across four distances and eight directions, anchored grip, actual hit and RNG isolation")
 quit()
