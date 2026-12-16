extends SceneTree
## Diagnostic only: computes distance to actual projected blade triangles at
## the exact real hit frame. Does not test height or continuous 3D collision.
func _initialize(): call_deferred("run")
func projected_distance(mesh: MeshInstance3D, target: Vector2) -> float:
 var arrays: Array = mesh.mesh.surface_get_arrays(0)
 var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
 var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
 if indices.is_empty():
  for i in vertices.size(): indices.append(i)
 var projected := PackedVector2Array()
 for v in vertices:
  var w := mesh.to_global(v)
  projected.append(Vector2(w.x,w.z)*64.0)
 var best := INF
 for i in range(0,indices.size()-2,3):
  var a := projected[indices[i]]
  var b := projected[indices[i+1]]
  var c := projected[indices[i+2]]
  var c1 := (b-a).cross(target-a)
  var c2 := (c-b).cross(target-b)
  var c3 := (a-c).cross(target-c)
  var area := absf((b-a).cross(c-a))
  if area > 0.00001 and ((c1 >= 0 and c2 >= 0 and c3 >= 0) or (c1 <= 0 and c2 <= 0 and c3 <= 0)): return 0.0
  for edge in [[a,b],[b,c],[c,a]]:
   var start: Vector2 = edge[0]
   var segment: Vector2 = edge[1]-start
   var t := clampf((target-start).dot(segment)/maxf(segment.length_squared(),0.000001),0.0,1.0)
   best = minf(best,(start+segment*t).distance_to(target))
 return best
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 for spec in [["lost","Jagged sword",46.0],["hunter","Right hooked blade",44.0],["brute","Hammer head",62.0]]:
  var enemy = load("res://scripts/enemies/fighter.gd").new()
  enemy.kind = spec[0]
  game.world.add_child(enemy)
  enemy.set_physics_process(false)
  enemy.global_position = Vector2(640,360)
  exp._sync_actors(0)
  var model = exp.proxies[enemy.get_instance_id()].enemy_model
  var blade: MeshInstance3D = model.model.find_child(spec[1],true,false)
  var worst := 0.0
  var max_jump := 0.0
  var min_height := INF
  var max_height := -INF
  for distance in [25.0,40.0,float(spec[2])]:
   for dir in 8:
    var direction := Vector2.from_angle(TAU*float(dir)/8.0)
    p.global_position = enemy.global_position+direction*distance
    p.hp = p.max_hp
    p.invuln = 0.0
    p.hit_invuln = 0.0
    p.state = p.S.IDLE
    enemy.target = p
    enemy._start_windup("melee")
    enemy.timer = 0.000001
    model.sync(enemy,exp.to_3d(enemy.global_position),0,exp.camera)
    var before: Transform3D = blade.global_transform
    var error := projected_distance(blade,direction*float(distance))
    worst = maxf(worst,error)
    for v in blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
     var height: float = blade.to_global(v).y
     min_height = minf(min_height,height)
     max_height = maxf(max_height,height)
    enemy._resolve_windup([p])
    assert(p.hp < p.max_hp)
    model.sync(enemy,exp.to_3d(enemy.global_position),0,exp.camera)
    max_jump = maxf(max_jump,before.origin.distance_to(blade.global_position)*64)
  print("AUDIT_ENEMY ",spec[0]," max blade distance=",worst," px transition jump=",max_jump," px height=",min_height,"..",max_height)
  if spec[0] in ["lost","hunter","brute"]:
   assert(worst < 8.0 and max_jump < 0.01 and min_height > 0.3 and max_height < 1.35)
   var grip = model.model.find_child("WeaponPivot",true,false)
   var hand_name: String = {"lost":"Gripping hand","hunter":"Right gripping hand","brute":"Right fist"}[spec[0]]
   var fist = model.model.find_child(hand_name,true,false)
   assert(grip.global_position.distance_to(fist.global_position) < 0.05)
   p.global_position = enemy.global_position+Vector2(40,0)
   p.hp = p.max_hp
   p.invuln = 0
   p.hit_invuln = 0
   p.state = p.S.IDLE
   enemy.target = p
   enemy._start_windup("melee")
   enemy.timer = 0.000001
   model.sync(enemy,exp.to_3d(enemy.global_position),0,exp.camera)
   var locked: Vector3 = blade.global_position
   p.global_position = enemy.global_position+Vector2(0,150)
   model.sync(enemy,exp.to_3d(enemy.global_position),0,exp.camera)
   assert(blade.global_position.distance_to(locked) < 0.001)
   enemy._resolve_windup([p])
   assert(p.hp == p.max_hp)
   print("PASS ",spec[0]," real weapon surface, grip, damage, continuous recovery and locked warning")
  enemy.queue_free()
  await process_frame
  exp._sync_actors(0)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
