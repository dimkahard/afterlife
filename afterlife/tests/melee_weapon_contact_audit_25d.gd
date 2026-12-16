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
 p.global_position = Vector2(640,360)
 p.stats.crit = 0.0
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "brute"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 exp._sync_actors(0)
 var hero = exp.proxies[p.get_instance_id()].model
 var specs := [
  ["broken_blade","blade","Chipped longsword blade",[25.0,45.0,60.0],3],
  ["grave_sabre","grave_sabre","Blade",[25.0,50.0,70.0],2],
  ["hunter_fang","hunter_fang","Blade",[20.0,35.0,50.0],3],
  ["reaper","scythe","Reaper crescent",[30.0,55.0,80.0],2],
  ["twin_daggers","daggers","Right fang tapered blade",[20.0,35.0,45.0],4],
 ]
 for spec in specs:
  p.weapon_id = spec[0]
  var worst := 0.0
  var max_info := ""
  var count := 0
  var combo_count: int = spec[4]
  for attack in combo_count+1: # all light combos followed by heavy
   var is_left: bool = spec[0] == "twin_daggers" and attack < combo_count and attack % 2 == 1
   var mesh: MeshInstance3D
   if is_left: mesh = hero.offhand.find_child("Left fang tapered blade",true,false)
   else: mesh = hero.weapons[spec[1]].find_child(spec[2],true,false)
   for distance in spec[3]:
    for dir in 8:
     var direction := Vector2.from_angle(TAU*float(dir)/8.0)
     enemy.global_position = p.global_position+direction*float(distance)
     enemy.hp = enemy.max_hp
     enemy.stagger = 0
     p.state = p.S.IDLE
     p.attacking = false
     p.stamina = p.max_stamina
     p.combo_window = 1.0 if attack > 0 and attack < combo_count else 0.0
     p.combo_index = attack-1 if attack > 0 and attack < combo_count else 0
     p.aim_angle = direction.angle()
     if attack == combo_count: p._try_heavy()
     else: p._try_light()
     assert(p.combo_index == attack if attack < combo_count else p.heavy_pending)
     p.attack_timer = 0.00001
     p._update_timers(0.0001)
     assert(p.attack_phase == "active" and enemy.hp < enemy.max_hp)
     hero.sync(p,exp.to_3d(p.global_position),0)
     var error := projected_distance(mesh,direction*float(distance))
     if spec[0] == "reaper":
      for v in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
       var height: float = mesh.to_global(v).y
       assert(height > 0.85 and height < 1.45)
     if error > worst:
      worst = error
      max_info = "attack %d, distance %s, direction %d" % [attack,distance,dir]
     count += 1
  print("AUDIT ",spec[0]," samples=",count," max projected blade-to-centre distance=",worst," px (",max_info,")")
  assert(worst < 12.0)
  if spec[0] == "reaper":
   # No visible snap when the warning becomes the real hit.
   p.attack_phase = "windup"
   p.attack_timer = 0.000001
   hero.sync(p,exp.to_3d(p.global_position),0)
   var windup_basis: Basis = hero.weapon_pivot.global_basis.orthonormalized()
   p.attack_phase = "active"
   p.attack_timer = float(p._wpn().active)
   hero.sync(p,exp.to_3d(p.global_position),0)
   var hit_basis: Basis = hero.weapon_pivot.global_basis.orthonormalized()
   assert(windup_basis.get_rotation_quaternion().angle_to(hit_basis.get_rotation_quaternion()) < 0.01)
 # Replay genuine resolved events for the corrected weapons, including both
 # dagger hands. These events come from the real player attacks above.
 for replay_spec in [["grave_sabre",0],["hunter_fang",0],["reaper",0],["twin_daggers",0],["twin_daggers",1]]:
  var recorded: Array = []
  for event in game.recorder.events:
   if event[1] == "attack" and event[2].get("resolved",false) and event[2].get("weapon","") == replay_spec[0] and int(event[2].get("combo",-1)) == replay_spec[1] and not event[2].get("heavy",false): recorded = event.duplicate(true)
  assert(not recorded.is_empty())
  var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":2.0,"s":[[0,640,360,0,"idle"]],"e":[recorded]})
  var echo = load("res://scripts/echo/echo_ghost.gd").new()
  echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
  game.world.add_child(echo)
  echo.set_physics_process(false)
  echo.global_position = p.global_position
  exp._sync_actors(0)
  var echo_model = exp.proxies[echo.get_instance_id()].echo_model
  var weapon_key: String = {"grave_sabre":"grave_sabre","hunter_fang":"hunter_fang","reaper":"scythe","twin_daggers":"daggers"}[replay_spec[0]]
  var echo_mesh: MeshInstance3D
  if weapon_key == "daggers" and replay_spec[1] == 1: echo_mesh = echo_model.offhand.find_child("Left fang tapered blade",true,false)
  elif weapon_key == "daggers": echo_mesh = echo_model.weapons.daggers.find_child("Right fang tapered blade",true,false)
  elif weapon_key == "scythe": echo_mesh = echo_model.weapons.scythe.find_child("Reaper crescent",true,false)
  else: echo_mesh = echo_model.weapons[weapon_key].find_child("Blade",true,false)
  var worst := 0.0
  for dir in 8:
   var direction := Vector2.from_angle(TAU*float(dir)/8.0)
   enemy.global_position = echo.global_position+direction*40
   enemy.hp = enemy.max_hp
   var event: Array = recorded.duplicate(true)
   event[2]["aim"] = direction.angle()
   echo.recording.events[0] = event
   echo._fire_event(0,event)
   if weapon_key == "scythe":
    echo._swing_timer = 0.050001
    echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0)
    var before_basis: Basis = echo_model.weapon_pivot.global_basis.orthonormalized()
    echo._swing_timer = 0.05
    echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0)
    var at_hit: Basis = echo_model.weapon_pivot.global_basis.orthonormalized()
    assert(before_basis.get_rotation_quaternion().angle_to(at_hit.get_rotation_quaternion()) < 0.01)
   echo._swing_timer = 0.05
   echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0)
   worst = maxf(worst,projected_distance(echo_mesh,direction*40))
   echo._update_swing_hit()
   assert(enemy.hp < enemy.max_hp)
  assert(worst < 12.0)
  print("PASS Echo ",replay_spec," actual replayed hits, 8 directions, max projection ",worst)
  echo.queue_free()
  await process_frame
  exp._sync_actors(0)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
