extends SceneTree
## Tests blade-surface orientation relative to actual visual swing movement.
## It is not a full 3D contact or combat balance test.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var p = exp.game.player
 p.set_physics_process(false)
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 boss.global_position = Vector2(640,360)
 exp._sync_actors(0)
 var model = exp.proxies[boss.get_instance_id()].enemy_model
 var blade: MeshInstance3D = model.model.find_child("Regal greatblade",true,false)
 var maximum_face := 0.0
 var minimum_edge := 1.0
 var count := 0
 for dir in 8:
  var direction := Vector2.from_angle(dir*TAU/8.0)
  for distance in [25.0,30.0,35.0,40.0,45.0,50.0,55.0,60.0,65.0,70.0,75.0,80.0,85.0,90.0,95.0]:
   p.global_position = boss.global_position+direction*distance
   boss.target = p
   boss._start_windup("melee")
   # Locate the closest point to the target on the blade centre line at impact.
   boss.timer = boss.windup_total*.0001
   model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
   var start: Vector3 = blade.to_global(Vector3.ZERO)
   var end: Vector3 = blade.to_global(Vector3(0,1.23,0))
   var target: Vector3 = exp.to_3d(p.global_position)
   var a := Vector2(start.x,start.z)
   var b := Vector2(end.x,end.z)
   var q := Vector2(target.x,target.z)
   var segment := b-a
   var u := clampf((q-a).dot(segment)/segment.length_squared(),0,1)
   var point: Vector3 = blade.to_global(Vector3(0,1.23*u,0))
   var impact_basis := blade.global_basis.orthonormalized()
   # Sample its motion from late windup into impact; y is along the blade,
   # x points across to its sharpened edges, z is normal to its broad face.
   boss.timer = boss.windup_total*.06
   model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
   var previous: Vector3 = blade.to_global(Vector3(0,1.23*u,0))
   var displacement := point-previous
   assert(displacement.length() > .01)
   var travel := displacement.normalized()
   var face_component := absf(travel.dot(impact_basis.z))
   var edge_component := absf(travel.dot(impact_basis.x))
   maximum_face = maxf(maximum_face,face_component)
   minimum_edge = minf(minimum_edge,edge_component)
   assert(face_component < .10 and edge_component > .75)
   count += 1
 assert(count == 120)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS King 120 edge-leading sword contacts; max face component=",maximum_face," min edge component=",minimum_edge)
 quit()
