extends SceneTree
## Measures the actual projected blade segment at the real damage frame.
## It does not establish 3D collision or rule out clipping.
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
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 p.global_position = Vector2(640,360)
 p.weapon_id = "broken_blade"
 p.stats.crit = 0.0
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "brute"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 exp._sync_actors(0)
 var hero = exp.proxies[p.get_instance_id()].model
 var blade = hero.weapons.blade.find_child("Chipped longsword blade",true,false)
 var vertices: PackedVector3Array = blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 # Determine the center of the blade's proximal and distal cross-sections
 # in grip coordinates, not a line starting at the hand/handle.
 var local_points: Array[Vector3] = []
 for v in vertices: local_points.append(hero.weapon_pivot.to_local(blade.to_global(v)))
 var low := INF
 var high := -INF
 for v in local_points:
  low = minf(low,v.y)
  high = maxf(high,v.y)
 var base_sum := Vector3.ZERO
 var tip_sum := Vector3.ZERO
 var base_count := 0
 var tip_count := 0
 for v in local_points:
  if absf(v.y-low) < 0.001: base_sum += v; base_count += 1
  if absf(v.y-high) < 0.001: tip_sum += v; tip_count += 1
 assert(base_count > 0 and tip_count > 0)
 var base_local := base_sum/float(base_count)
 var tip_local := tip_sum/float(tip_count)
 var worst := 0.0
 var maximum_blade_hand := 0.0
 for distance in [25.0,45.0,60.0]:
  for attack_kind in [0,1,2,3]: # all light combos, then heavy
   for dir in 8:
    var direction := Vector2.from_angle(TAU*float(dir)/8.0)
    enemy.global_position = p.global_position+direction*distance
    enemy.hp = enemy.max_hp
    enemy.stagger = 0.0
    p.state = p.S.IDLE
    p.attacking = false
    p.stamina = p.max_stamina
    p.combo_index = (attack_kind-1+3)%3
    p.combo_window = 1.0 if attack_kind in [1,2] else 0.0
    p.aim_angle = direction.angle()
    if attack_kind == 3: p._try_heavy()
    else: p._try_light()
    assert(p.combo_index == attack_kind if attack_kind < 3 else p.heavy_pending)
    p.attack_timer = 0.00001
    p._update_timers(0.0001)
    assert(p.attack_phase == "active" and enemy.hp < enemy.max_hp)
    hero.sync(p,exp.to_3d(p.global_position),0)
    var base3: Vector3 = hero.weapon_pivot.to_global(base_local)
    var tip3: Vector3 = hero.weapon_pivot.to_global(tip_local)
    var base2 := Vector2(base3.x,base3.z)*64.0
    var tip2 := Vector2(tip3.x,tip3.z)*64.0
    var target: Vector2 = direction*distance
    var line := tip2-base2
    var t := clampf((target-base2).dot(line)/maxf(line.length_squared(),0.001),0.0,1.0)
    var error := (base2+line*t).distance_to(target)
    worst = maxf(worst,error)
    var grip3: Vector3 = hero.weapon_pivot.global_position
    var grip_error := Vector2(grip3.x-target.x/64.0,grip3.z-target.y/64.0).length()*64.0
    maximum_blade_hand = maxf(maximum_blade_hand,error-grip_error)
    assert(error < 15.0 and error < grip_error)
    assert(hero.weapon_pivot.global_position.distance_to(hero.model.find_child("Right hand",true,false).global_position) < 0.0001)
 # The correction must not pop at windup -> real active hit.
 p.state = p.S.ATTACK
 p.attacking = true
 p.heavy_pending = false
 p.combo_index = 0
 p.aim_angle = 0.3
 p.attack_phase = "windup"
 p.attack_timer = 0.000001
 hero.sync(p,exp.to_3d(p.global_position),0)
 var before_basis: Basis = hero.weapon_pivot.global_basis.orthonormalized()
 p.attack_phase = "active"
 p.attack_timer = float(p._wpn().active)
 hero.sync(p,exp.to_3d(p.global_position),0)
 var after_basis: Basis = hero.weapon_pivot.global_basis.orthonormalized()
 assert(before_basis.get_rotation_quaternion().angle_to(after_basis.get_rotation_quaternion()) < 0.01)
 # Replay a resolved real attack event through the actual EchoGhost path.
 var resolved: Array = []
 for event in game.recorder.events:
  if event[1] == "attack" and event[2].get("resolved",false): resolved = event.duplicate(true)
 assert(not resolved.is_empty())
 var recording = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":2.0,"s":[[0,640,360,0,"idle"]],"e":[resolved]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(recording,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = p.global_position
 exp._sync_actors(0)
 var echo_visual = exp.proxies[echo.get_instance_id()].echo_model
 var echo_worst := 0.0
 for dir in 8:
  var direction := Vector2.from_angle(TAU*float(dir)/8.0)
  enemy.global_position = echo.global_position+direction*45.0
  enemy.hp = enemy.max_hp
  var event: Array = resolved.duplicate(true)
  event[2]["aim"] = direction.angle()
  event[2]["heavy"] = false
  event[2]["combo"] = 0
  echo.recording.events[0] = event
  echo._fire_event(0,event)
  echo._swing_timer = 0.05
  echo_visual.sync_echo(echo,exp.to_3d(echo.global_position),0)
  var base3: Vector3 = echo_visual.weapon_pivot.to_global(base_local)
  var tip3: Vector3 = echo_visual.weapon_pivot.to_global(tip_local)
  var base2 := Vector2(base3.x,base3.z)*64.0
  var tip2 := Vector2(tip3.x,tip3.z)*64.0
  var target := direction*45.0
  var line := tip2-base2
  var t := clampf((target-base2).dot(line)/maxf(line.length_squared(),0.001),0.0,1.0)
  var error := (base2+line*t).distance_to(target)
  echo_worst = maxf(echo_worst,error)
  assert(error < 15.0)
  echo._update_swing_hit()
  assert(enemy.hp < enemy.max_hp)
 print("PASS real Echo replay hit in 8 directions; worst projected blade error ",echo_worst," px")
 print("PASS real broken-blade hits: 3 distances, 8 directions, 3 light combos + heavy; worst blade-to-centre projection ",worst," px")
 print("NOTE: projection only; targets have area and 3D clipping is not tested.")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
