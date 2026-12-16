extends SceneTree
## Isolated final-boss model/real Fighter audit; not a complete fight or balance test.
func _initialize(): call_deferred("run")
func segment_hits_mesh(mesh: MeshInstance3D, start: Vector3, end: Vector3) -> bool:
 var faces: PackedVector3Array = mesh.mesh.get_faces()
 var a := mesh.to_local(start)
 var b := mesh.to_local(end)
 for i in range(0,faces.size(),3):
  if Geometry3D.segment_intersects_triangle(a,b,faces[i],faces[i+1],faces[i+2]) != null: return true
 return false
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var record := {"v":1,"room":"fixed_room_11","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,300,360,0,"idle"],[10,300,360,0,"idle"]],"e":[[0.1,"attack",{"weapon":"broken_blade","aim":0.0,"windup":0.1,"resolved":true,"resolved_damage":20.0}]]}
 save.add_echo("fixed_room_11",record)
 var snapshot := JSON.stringify(save.data)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var player = game.player
 player.set_physics_process(false)
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 var echoes = get_nodes_in_group("echoes")
 assert(game.room_id() == "fixed_room_11" and boss.kind == "hollow_king" and echoes.size() == 1)
 echoes[0].set_physics_process(false)
 boss.global_position = Vector2(640,360)
 seed(19392)
 var expected := randi()
 seed(19392)
 exp._sync_actors(0.01)
 assert(randi() == expected)
 var projection: Dictionary = exp.proxies[boss.get_instance_id()]
 assert(projection.has("enemy_model") and not projection.has("body"))
 var model = projection.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/hollow_king_25d.gd"))
 assert(model.model.scale.x > 1.5 and model.model.find_child("Broken crown circlet",true,false))
 assert(model.visible_phase == 1 and not model.phase_two_marks[0].visible and not model.phase_four_marks[0].visible)
 var blade = model.model.find_child("Regal greatblade",true,false)
 var grip = model.model.find_child("WeaponPivot",true,false)
 var hand = model.model.find_child("Right gauntlet",true,false)
 var hero = exp.proxies[player.get_instance_id()].model
 var chest = hero.model.find_child("Breastplate",true,false)
 assert(chest is MeshInstance3D and chest.mesh.get_faces().size() > 0)
 assert(blade.get_parent() == grip and hand.get_parent() == grip.get_parent())
 var worst := 0.0
 var lowest := INF
 var highest := -INF
 var min_contact := INF
 var max_contact := -INF
 var distances := [25.0,30.0,35.0,40.0,45.0,50.0,55.0,60.0,65.0,70.0,75.0,80.0,85.0,90.0,95.0]
 for step in distances.size()*8:
  var direction := Vector2.from_angle(TAU*float(step%8)/8.0)
  var distance: float = distances[step/8]
  player.global_position = boss.global_position+direction*distance
  player.hp = player.max_hp
  player.state = player.S.IDLE
  player.attacking = false
  player.dodging = false
  player.invuln = 0.0
  player.hit_invuln = 0.0
  boss.target = player
  boss._start_windup("melee")
  boss.timer = 0.000001
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  assert(grip.global_position.distance_to(hand.global_position) < .001)
  var start: Vector3 = blade.to_global(Vector3(0,0,0))
  var tip: Vector3 = blade.to_global(Vector3(0,1.23,0))
  var shoulder: Vector3 = model.right_arm.global_position
  var hand_delta: Vector3 = hand.global_position-shoulder
  assert(Vector2(hand_delta.x,hand_delta.z).dot(direction) > .005)
  var blade_direction := Vector2(tip.x-start.x,tip.z-start.z).normalized()
  assert(blade_direction.dot(direction) > .95)
  lowest = minf(lowest,minf(start.y,tip.y))
  highest = maxf(highest,maxf(start.y,tip.y))
  # The real centre line lies within the blade mesh. Check intersections with
  # triangles of the idle Blender breastplate, at four hero facing angles.
  for facing in 4:
   player.aim_angle = (-direction).angle()+float(facing)*PI/2.0
   hero.sync(player,exp.to_3d(player.global_position),0.0)
   assert(segment_hits_mesh(chest,start,tip))
  var target: Vector3 = exp.to_3d(player.global_position)
  var base2: Vector2 = Vector2(start.x,start.z)*exp.UNIT
  var tip2: Vector2 = Vector2(tip.x,tip.z)*exp.UNIT
  var target2: Vector2 = Vector2(target.x,target.z)*exp.UNIT
  var segment: Vector2 = tip2-base2
  var t := clampf((target2-base2).dot(segment)/segment.length_squared(),0,1)
  var contact_y := lerpf(start.y,tip.y,t)
  min_contact = minf(min_contact,contact_y)
  max_contact = maxf(max_contact,contact_y)
  worst = maxf(worst,(base2+segment*t).distance_to(target2))
  assert(t >= 0.0 and t < 1.0)
  var previous_tip: Vector3 = tip
  var hp: float = player.hp
  boss._resolve_windup([player])
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  assert(player.hp < hp and blade.to_global(Vector3(0,1.23,0)).distance_to(previous_tip) < 0.01)
 print("King projected blade worst distance px=",worst," height=",lowest,"..",highest," contact=",min_contact,"..",max_contact)
 assert(worst < 8.0 and min_contact >= .8 and max_contact <= 1.25)
 # A target that leaves the marked sector is not tracked or hit.
 player.global_position = boss.global_position+Vector2(80,0)
 boss.target = player
 boss._start_windup("melee")
 boss.timer = 0.000001
 model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
 var committed: Vector3 = blade.to_global(Vector3(0,1.23,0))
 player.global_position = boss.global_position+Vector2(0,150)
 player.invuln = 0.0
 player.hit_invuln = 0.0
 var safe_hp: float = player.hp
 model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
 assert(committed.distance_to(blade.to_global(Vector3(0,1.23,0))) < .001)
 boss._resolve_windup([player])
 assert(player.hp == safe_hp)
 # Three real damage thresholds, summons and an actual recorded reflection.
 boss.take_damage(300,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 2 and model.visible_phase == 2 and model.phase_two_marks[0].visible and boss.summons == 1)
 boss.take_damage(260,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 3 and model.visible_phase == 3 and model.phase_three_marks[0].visible and boss.summons == 2)
 boss.take_damage(230,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 4 and model.visible_phase == 4 and model.phase_four_marks[0].visible)
 var mirrors = get_nodes_in_group("hostile_echoes")
 assert(mirrors.size() == 1 and mirrors[0].recording.room_id == "fixed_room_11")
 for guard in get_nodes_in_group("enemies"): guard.set_physics_process(false)
 var mirror = mirrors[0]
 mirror.set_physics_process(false)
 player.global_position = Vector2(345,360)
 player.hp = player.max_hp
 player.invuln = 0.0
 player.hit_invuln = 0.0
 var before_mirror_hp: float = player.hp
 mirror._physics_process(.16)
 assert(player.hp < before_mirror_hp)
 exp._sync_actors(.01)
 assert(exp.proxies[mirror.get_instance_id()].has("echo_model"))
 # Area patterns use real warning zones; verify the visual gesture, not damage balance.
 for pattern in ["crown","impact","requiem"]:
  boss.target = player
  boss._start_windup(pattern)
  boss.timer = boss.windup_total*0.05
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  assert(model.left_arm.rotation.x < -1.5)
  boss.timer = .000001
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  var arm_before: float = model.left_arm.rotation.x
  boss._resolve_windup([player])
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  assert(absf(model.left_arm.rotation.x-arm_before) < .01)
  var zones := 0
  for child in game.world.get_children():
   if child.get_script() == load("res://scripts/enemies/danger_zone.gd") and not child.is_queued_for_deletion():
    zones += 1
    child.queue_free()
  assert(zones == (4 if pattern == "crown" else (5 if pattern == "requiem" else 1)))
  await process_frame
 main.close_experimental_25d()
 await process_frame
 assert(JSON.stringify(save.data) == snapshot and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS isolated King model, grip, 120 real melee and 480 3D breastplate intersections, four real phases, damaging recorded reflection and warning gestures")
 quit()
